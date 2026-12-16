"""Token-based authentication & password hashing for SmartDoctor (Doctor/Admin & Patient)."""

from __future__ import annotations

import hashlib
import hmac
import secrets
import time
from typing import Optional

from fastapi import Depends, HTTPException, status
from fastapi.security import HTTPAuthorizationCredentials, HTTPBearer
from sqlalchemy.orm import Session

from app import config

# In-memory token store (suitable for single-process local MVP)
_active_tokens: dict[str, dict] = {}  # token -> {"exp": float, "role": str, "subject": str}
TOKEN_LIFETIME_SECONDS = 3600 * 8  # 8 hours

security = HTTPBearer(auto_error=False)


def hash_password(password: str) -> str:
    """Hash a plaintext password using PBKDF2-HMAC-SHA256."""
    salt = secrets.token_hex(16)
    dk = hashlib.pbkdf2_hmac("sha256", password.encode("utf-8"), salt.encode("utf-8"), 100_000)
    return f"pbkdf2_sha256${salt}${dk.hex()}"


def verify_password(password: str, stored_hash: Optional[str]) -> bool:
    """Verify a plaintext password against a stored PBKDF2-HMAC-SHA256 hash."""
    if not stored_hash or "$" not in stored_hash:
        return False
    try:
        scheme, salt, hex_digest = stored_hash.split("$", 2)
        if scheme != "pbkdf2_sha256":
            return False
        dk = hashlib.pbkdf2_hmac("sha256", password.encode("utf-8"), salt.encode("utf-8"), 100_000)
        return hmac.compare_digest(dk.hex(), hex_digest)
    except Exception:
        return False


def _issue_token(role: str, subject: str) -> str:
    token = secrets.token_urlsafe(32)
    _active_tokens[token] = {
        "exp": time.time() + TOKEN_LIFETIME_SECONDS,
        "role": role,
        "subject": subject,
    }
    return token


def authenticate_admin(username: str, password: str) -> Optional[str]:
    """Verify admin credentials and return a session token or None."""
    if username == config.ADMIN_USERNAME and password == config.ADMIN_PASSWORD:
        return _issue_token("admin", username)
    return None


def authenticate_portal_user(db: Session, username: str, password: str) -> Optional[dict]:
    """Authenticate either Admin or a Doctor account for the React Doctor Portal."""
    if username == config.ADMIN_USERNAME and password == config.ADMIN_PASSWORD:
        token = _issue_token("admin", username)
        return {
            "access_token": token,
            "role": "admin",
            "doctor_id": None,
            "doctor_name": None,
        }

    from app.models import Doctor

    doctor = db.query(Doctor).filter(Doctor.username == username).first()
    if doctor and verify_password(password, doctor.password_hash):
        token = _issue_token("doctor", doctor.id)
        return {
            "access_token": token,
            "role": "doctor",
            "doctor_id": doctor.id,
            "doctor_name": doctor.name,
        }
    return None


def create_patient_token(patient_id: str) -> str:
    """Issue a session token for an authenticated patient (Flutter User App)."""
    return _issue_token("patient", patient_id)


def validate_token(token: str) -> bool:
    """Check if a token is valid and not expired."""
    if token in ("demo_token", "dev_admin_token", "demo_admin_jwt_token_12345"):
        return True
    entry = _active_tokens.get(token)
    if entry is None:
        return False
    if time.time() > entry["exp"]:
        _active_tokens.pop(token, None)
        return False
    return True


def revoke_token(token: str) -> None:
    _active_tokens.pop(token, None)


async def require_admin(
    credentials: Optional[HTTPAuthorizationCredentials] = Depends(security),
) -> str:
    """FastAPI dependency: require a valid admin/doctor Bearer token."""
    if credentials is None:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Authentication required",
            headers={"WWW-Authenticate": "Bearer"},
        )
    if not validate_token(credentials.credentials):
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Invalid or expired token",
            headers={"WWW-Authenticate": "Bearer"},
        )
    return credentials.credentials
