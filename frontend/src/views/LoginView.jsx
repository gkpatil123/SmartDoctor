import React, { useState } from 'react';
import { Stethoscope, Lock, User, LogIn, AlertCircle, Sparkles } from 'lucide-react';
import { api } from '../services/api';

export const LoginView = ({ onLoginSuccess }) => {
  const [username, setUsername] = useState('');
  const [password, setPassword] = useState('');
  const [error, setError] = useState('');
  const [loading, setLoading] = useState(false);

  const handleSubmit = async (e) => {
    e.preventDefault();
    if (!username.trim() || !password) {
      setError('Please enter both username and password.');
      return;
    }
    setLoading(true);
    setError('');
    const res = await api.login(username.trim(), password);
    setLoading(false);

    if (res.success) {
      onLoginSuccess({
        token: res.access_token,
        role: res.role || 'admin',
        doctorId: res.doctor_id || '',
        doctorName: res.doctor_name || ''
      });
    } else {
      setError(res.error || 'Invalid credentials');
    }
  };

  const quickFill = (u, p) => {
    setUsername(u);
    setPassword(p);
    setError('');
  };

  return (
    <div className="app-container" style={{ justifyContent: 'center', alignItems: 'center', padding: '24px' }}>
      <div className="aurora-container">
        <div className="aurora-orb aurora-orb-1" />
        <div className="aurora-orb aurora-orb-2" />
        <div className="aurora-orb aurora-orb-3" />
      </div>
      <div className="noise-overlay" />

      <div
        className="glass-card"
        style={{
          width: '100%',
          maxWidth: '460px',
          padding: '36px 32px',
          position: 'relative',
          zIndex: 2,
          borderRadius: '24px',
          boxShadow: '0 24px 60px rgba(0, 0, 0, 0.55), 0 0 36px rgba(6, 182, 212, 0.14)'
        }}
      >
        {/* Brand Header */}
        <div style={{ display: 'flex', flexDirection: 'column', alignItems: 'center', textAlign: 'center', marginBottom: '28px' }}>
          <div style={{
            width: '60px',
            height: '60px',
            borderRadius: '18px',
            background: 'linear-gradient(135deg, #06B6D4 0%, #6366F1 100%)',
            display: 'flex',
            alignItems: 'center',
            justifyContent: 'center',
            boxShadow: '0 0 28px rgba(6, 182, 212, 0.45)',
            border: '1px solid rgba(255, 255, 255, 0.3)',
            marginBottom: '16px'
          }}>
            <Stethoscope size={30} color="#FFFFFF" />
          </div>
          <div style={{
            display: 'inline-flex',
            alignItems: 'center',
            gap: '6px',
            fontSize: '11px',
            fontWeight: '700',
            textTransform: 'uppercase',
            letterSpacing: '1px',
            color: 'var(--cyan-bright)',
            marginBottom: '6px'
          }}>
            <Sparkles size={12} />
            <span>Doctor & Clinic Portal</span>
          </div>
          <h1 style={{ fontSize: '26px', fontWeight: '800', color: '#FFFFFF', marginBottom: '6px' }}>
            SmartDoctor Login
          </h1>
          <p style={{ fontSize: '13.5px', color: 'var(--text-secondary)', lineHeight: 1.5 }}>
            Sign in with your doctor or clinic admin credentials to manage appointments, schedules, and patients.
          </p>
        </div>

        {/* Login Form */}
        <form onSubmit={handleSubmit} style={{ display: 'flex', flexDirection: 'column', gap: '16px' }}>
          <div>
            <label style={{ display: 'block', fontSize: '12px', fontWeight: '600', color: 'var(--text-secondary)', marginBottom: '7px' }}>
              Doctor / Admin Username
            </label>
            <div style={{ position: 'relative' }}>
              <User size={16} color="var(--text-muted)" style={{ position: 'absolute', left: '14px', top: '50%', transform: 'translateY(-50%)' }} />
              <input
                type="text"
                className="glass-input"
                style={{ paddingLeft: '40px' }}
                value={username}
                onChange={(e) => setUsername(e.target.value)}
                placeholder="e.g. kulkarni, priya, rohan, or admin"
                autoFocus
              />
            </div>
          </div>

          <div>
            <label style={{ display: 'block', fontSize: '12px', fontWeight: '600', color: 'var(--text-secondary)', marginBottom: '7px' }}>
              Password
            </label>
            <div style={{ position: 'relative' }}>
              <Lock size={16} color="var(--text-muted)" style={{ position: 'absolute', left: '14px', top: '50%', transform: 'translateY(-50%)' }} />
              <input
                type="password"
                className="glass-input"
                style={{ paddingLeft: '40px' }}
                value={password}
                onChange={(e) => setPassword(e.target.value)}
                placeholder="Enter your password"
              />
            </div>
          </div>

          {error && (
            <div style={{
              display: 'flex',
              alignItems: 'center',
              gap: '8px',
              padding: '10px 12px',
              borderRadius: '10px',
              background: 'rgba(244, 63, 94, 0.14)',
              border: '1px solid rgba(244, 63, 94, 0.35)',
              color: '#FDA4AF',
              fontSize: '12.5px'
            }}>
              <AlertCircle size={16} />
              <span>{error}</span>
            </div>
          )}

          <button
            type="submit"
            disabled={loading}
            className="glass-btn glass-btn-primary"
            style={{
              width: '100%',
              padding: '13px',
              borderRadius: '12px',
              fontSize: '14.5px',
              fontWeight: '700',
              marginTop: '4px',
              display: 'flex',
              alignItems: 'center',
              justifyContent: 'center',
              gap: '8px'
            }}
          >
            <LogIn size={17} />
            <span>{loading ? 'Signing In...' : 'Sign In to Doctor Dashboard'}</span>
          </button>
        </form>

        {/* Quick Demo Credentials */}
        <div style={{
          marginTop: '24px',
          paddingTop: '18px',
          borderTop: '1px solid rgba(255, 255, 255, 0.08)'
        }}>
          <div style={{ fontSize: '11px', fontWeight: '700', color: 'var(--text-muted)', textTransform: 'uppercase', letterSpacing: '0.8px', marginBottom: '10px' }}>
            Quick Demo Accounts (Click to fill)
          </div>
          <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: '8px' }}>
            <button
              type="button"
              onClick={() => quickFill('kulkarni', 'doctor123')}
              className="glass-btn"
              style={{ padding: '8px 10px', fontSize: '12px', justifyContent: 'flex-start', textAlign: 'left' }}
            >
              🩺 Dr. Kulkarni
            </button>
            <button
              type="button"
              onClick={() => quickFill('priya', 'doctor123')}
              className="glass-btn"
              style={{ padding: '8px 10px', fontSize: '12px', justifyContent: 'flex-start', textAlign: 'left' }}
            >
              👶 Dr. Priya
            </button>
            <button
              type="button"
              onClick={() => quickFill('rohan', 'doctor123')}
              className="glass-btn"
              style={{ padding: '8px 10px', fontSize: '12px', justifyContent: 'flex-start', textAlign: 'left' }}
            >
              🦷 Dr. Rohan
            </button>
            <button
              type="button"
              onClick={() => quickFill('admin', 'admin')}
              className="glass-btn"
              style={{ padding: '8px 10px', fontSize: '12px', justifyContent: 'flex-start', textAlign: 'left' }}
            >
              🛡️ Clinic Admin
            </button>
          </div>
        </div>
      </div>
    </div>
  );
};
