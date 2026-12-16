# SmartDoctor — Manual Run & Testing Guide

## 1. Manual Run Commands (3-Terminal Setup)

Run each module in a **separate Windows PowerShell terminal** from the project root (`C:\Users\DELL\OneDrive\Desktop\SmartDoctor`).

### Terminal 1 — FastAPI Backend (Port `8000`)

```powershell
cd C:\Users\DELL\OneDrive\Desktop\SmartDoctor
.\venv\Scripts\python.exe -m uvicorn app.main:app --reload --port 8000
```

- **API Base URL:** http://127.0.0.1:8000
- **Swagger UI:** http://127.0.0.1:8000/docs
- **Health Check:** http://127.0.0.1:8000/health

---

### Terminal 2 — Doctor Side (React.js Portal, Port `5173`)

```powershell
cd C:\Users\DELL\OneDrive\Desktop\SmartDoctor\frontend
npm run dev
```

- **Doctor Portal URL:** http://localhost:5173/
- **Doctor Accounts:**
  - `kulkarni` / `doctor123` (Dr. Sameer Kulkarni)
  - `priya` / `doctor123` (Dr. Priya Deshmukh)
  - `rohan` / `doctor123` (Dr. Rohan Mehta)
- **Clinic Admin Account:** `admin` / `admin`

---

### Terminal 3 — User / Patient Side (Flutter WhatsApp App)

**Option A: Chrome Browser (Recommended):**

```powershell
cd C:\Users\DELL\OneDrive\Desktop\SmartDoctor\flutter_app
flutter run -d chrome --web-port 8080
```

*(Or run headless web server: `flutter run -d web-server --web-port 8080`, then open http://localhost:8080/ in any browser)*

**Option B: Windows Desktop App:**

```powershell
cd C:\Users\DELL\OneDrive\Desktop\SmartDoctor\flutter_app
flutter run -d windows
```

**Option C: Android Emulator (`Pixel_4_demo1`):**

```powershell
# Launch emulator and run Flutter app (auto-uses http://10.0.2.2:8000)
flutter emulators --launch Pixel_4_demo1
cd C:\Users\DELL\OneDrive\Desktop\SmartDoctor\flutter_app
flutter run
```

**Option D: Real Android Mobile Phone (Same Wi-Fi):**

1. Start FastAPI on `--host 0.0.0.0` so your phone can reach your PC (`10.175.158.85`):
   ```powershell
   cd C:\Users\DELL\OneDrive\Desktop\SmartDoctor
   .\venv\Scripts\python.exe -m uvicorn app.main:app --host 0.0.0.0 --port 8000 --reload
   ```
2. Connect phone via USB (with **Developer Options → USB Debugging** ON) and run:
   ```powershell
   cd C:\Users\DELL\OneDrive\Desktop\SmartDoctor\flutter_app
   flutter run --dart-define=API_URL=http://10.175.158.85:8000
   ```
   *(Or build APK with `flutter build apk --release --dart-define=API_URL=http://10.175.158.85:8000`, install on phone, or tap **Change IP** on the Login screen to set your PC IP.)*

- **Demo Patient Login:** Mobile `+919876543210` (or `9876543210`) • Password `patient123`
- **New Patient:** Use the **Register** tab on the Flutter login screen with Name, Mobile Number, and Password.

---

### Port Conflict Fix (If Address Already in Use)

```powershell
netstat -ano | findstr :8000
taskkill /PID <PID> /F
```

*(Replace `:8000` with `:5173` or `:8080` if needed.)*

---

## 2. Automated Test Suite

### Backend Tests (FastAPI + SQLite + WhatsApp FSM)

```powershell
cd C:\Users\DELL\OneDrive\Desktop\SmartDoctor

# Run all backend tests
.\venv\Scripts\python.exe -m pytest tests/ -v --tb=short

# Run a specific test file
.\venv\Scripts\python.exe -m pytest tests/test_api.py -v
.\venv\Scripts\python.exe -m pytest tests/test_conversation_whatsapp.py -v

# Run a specific test class or case
.\venv\Scripts\python.exe -m pytest tests/test_api.py::TestAppointments -v
.\venv\Scripts\python.exe -m pytest tests/test_api.py::TestAppointments::test_double_booking_prevented -v
```

### React Doctor Portal Build Check

```powershell
cd C:\Users\DELL\OneDrive\Desktop\SmartDoctor\frontend
npm run build
```

### Flutter User App Analysis & Widget Tests

```powershell
cd C:\Users\DELL\OneDrive\Desktop\SmartDoctor\flutter_app
flutter analyze
flutter test
```

---

## 3. Test Architecture & Coverage

### Isolation
- Each backend test uses an **in-memory SQLite database** — no files are modified on disk.
- Tests never modify the live `smartdoctor.db` database.
- Meta WhatsApp Cloud API calls use **mocked/demo transports** (no paid service or live token required).

### What Is Tested

| Category | Scope | File |
|----------|-------|------|
| Health & Auth | DB connectivity, Doctor/Admin login, Bearer token guards | `tests/test_api.py` |
| Slots & Schedules | Dynamic slot generation, Sunday off, schedule CRUD, 404 checks | `tests/test_api.py` |
| Appointments CRUD | Create, read, cancel, reschedule, double-booking & past-date rejection | `tests/test_api.py` |
| Multilingual FSM | English, Hindi, Marathi flows, emergency (`112`) detection, menu reset | `tests/test_conversation_whatsapp.py` |
| WhatsApp Transport | Demo mode persistence, webhook verification, HMAC-SHA256 & `wamid` dedup | `tests/test_conversation_whatsapp.py` |
| Booking Rules | Holidays, blocked slots, patient ownership checks on cancel/reschedule | `tests/test_conversation_whatsapp.py` |
| Flutter UI | Patient Login screen rendering & input validation smoke test | `flutter_app/test/widget_test.dart` |
