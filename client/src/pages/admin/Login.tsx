import { useState } from 'react';
import { useNavigate } from 'react-router-dom';
import { motion } from 'framer-motion';
import { Lock, User, Eye, EyeOff } from 'lucide-react';
import toast from 'react-hot-toast';
import api from '../../lib/api';
import BrandLogo from '../../components/BrandLogo';

export default function Login() {
  const [form, setForm] = useState({ username: '', password: '' });
  const [loading, setLoading] = useState(false);
  const [showPass, setShowPass] = useState(false);
  const navigate = useNavigate();

  const login = async () => {
    if (!form.username || !form.password) { toast.error('يرجى تعبئة جميع الحقول'); return; }
    setLoading(true);
    try {
      const r = await api.post('/admin/login', { username: form.username, password: form.password });
      localStorage.setItem('admin_token', r.data.token);
      localStorage.setItem('admin_username', r.data.username);
      toast.success('مرحباً بك 👋', { className: 'liquid-toast' });
      navigate('/admin/dashboard');
    } catch {
      toast.error('اسم المستخدم أو كلمة المرور خاطئة', { className: 'liquid-toast' });
    }
    setLoading(false);
  };

  return (
    <div style={{ minHeight: '100vh', display: 'flex', alignItems: 'center', justifyContent: 'center', padding: 16, background: 'var(--bg-deep)' }}>
      {/* Background glow */}
      <div style={{
        position: 'fixed', inset: 0, pointerEvents: 'none',
        background: 'radial-gradient(ellipse at 50% 40%, var(--glow-soft) 0%, transparent 65%)',
      }} />

      <motion.div style={{ width: '100%', maxWidth: 400, position: 'relative', zIndex: 1 }}
        initial={{ opacity: 0, y: 24 }} animate={{ opacity: 1, y: 0 }} transition={{ duration: 0.5 }}>

        {/* Brand */}
        <div style={{ textAlign: 'center', marginBottom: 32 }}>
          <div style={{ display: 'flex', justifyContent: 'center', marginBottom: 16 }}>
            <BrandLogo size="lg" variant="icon" href="/" />
          </div>
          <div style={{ display: 'flex', justifyContent: 'center' }}>
            <BrandLogo size="lg" variant="text" href="/" />
          </div>
          <p style={{ color: 'var(--text-muted)', fontSize: 13, marginTop: 8, fontFamily: 'Tajawal, sans-serif' }}>
            لوحة تحكم المتجر
          </p>
        </div>

        {/* Card */}
        <div className="glass-card" style={{ padding: '28px 24px' }}>
          <div style={{ display: 'flex', flexDirection: 'column', gap: 16 }}>
            {/* Username */}
            <div>
              <label style={{ display: 'block', fontSize: 12, color: 'var(--text-muted)', marginBottom: 6, fontFamily: 'Tajawal, sans-serif' }}>
                اسم المستخدم
              </label>
              <div style={{ position: 'relative' }}>
                <User style={{ position: 'absolute', right: 12, top: '50%', transform: 'translateY(-50%)', width: 15, height: 15, color: 'var(--text-dim)', pointerEvents: 'none' }} />
                <input
                  placeholder="admin"
                  value={form.username}
                  onChange={e => setForm({ ...form, username: e.target.value })}
                  onKeyDown={e => e.key === 'Enter' && login()}
                  style={{ paddingRight: 38 }}
                />
              </div>
            </div>

            {/* Password */}
            <div>
              <label style={{ display: 'block', fontSize: 12, color: 'var(--text-muted)', marginBottom: 6, fontFamily: 'Tajawal, sans-serif' }}>
                كلمة المرور
              </label>
              <div style={{ position: 'relative' }}>
                <Lock style={{ position: 'absolute', right: 12, top: '50%', transform: 'translateY(-50%)', width: 15, height: 15, color: 'var(--text-dim)', pointerEvents: 'none' }} />
                <input
                  type={showPass ? 'text' : 'password'}
                  placeholder="••••••••"
                  value={form.password}
                  onChange={e => setForm({ ...form, password: e.target.value })}
                  onKeyDown={e => e.key === 'Enter' && login()}
                  style={{ paddingRight: 38, paddingLeft: 38 }}
                />
                <button onClick={() => setShowPass(!showPass)} style={{
                  position: 'absolute', left: 12, top: '50%', transform: 'translateY(-50%)',
                  background: 'none', border: 'none', cursor: 'pointer', color: 'var(--text-dim)', padding: 0,
                }}>
                  {showPass ? <EyeOff style={{ width: 15, height: 15 }} /> : <Eye style={{ width: 15, height: 15 }} />}
                </button>
              </div>
            </div>

            {/* Button */}
            <button onClick={login} disabled={loading} className="accent-btn" style={{ width: '100%', justifyContent: 'center', marginTop: 4, fontSize: '0.95rem', padding: '13px' }}>
              {loading ? (
                <span style={{ display: 'flex', alignItems: 'center', gap: 8, justifyContent: 'center' }}>
                  <svg style={{ animation: 'spin 1s linear infinite', width: 16, height: 16 }} viewBox="0 0 24 24" fill="none">
                    <circle opacity="0.25" cx="12" cy="12" r="10" stroke="currentColor" strokeWidth="4"/>
                    <path opacity="0.75" fill="currentColor" d="M4 12a8 8 0 018-8v8z"/>
                  </svg>
                  جاري الدخول...
                </span>
              ) : '→ تسجيل الدخول'}
            </button>
          </div>
        </div>

        <p style={{ textAlign: 'center', marginTop: 20, fontSize: 12, color: 'var(--text-dim)', fontFamily: 'Tajawal, sans-serif' }}>
          © {new Date().getFullYear()} Velvet Crumbs — جميع الحقوق محفوظة
        </p>
      </motion.div>

      <style>{`@keyframes spin { from{transform:rotate(0deg)} to{transform:rotate(360deg)} }`}</style>
    </div>
  );
}
