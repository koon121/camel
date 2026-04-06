import { useState } from 'react';
import { useNavigate } from 'react-router-dom';
import { motion } from 'framer-motion';
import { Lock, User, Eye, EyeOff, Sparkles } from 'lucide-react';
import { adminApi } from '../../api';
import { useAuthStore } from '../../store/authStore';
import { useThemeStore } from '../../store/themeStore';

export default function AdminLogin() {
  const [username, setUsername] = useState('');
  const [password, setPassword] = useState('');
  const [showPass, setShowPass] = useState(false);
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState('');

  const setAuth = useAuthStore((s) => s.setAuth);
  const navigate = useNavigate();
  const { theme } = useThemeStore();
  const accentColor = theme === 'gold' ? '#D4AF37' : theme === 'turquoise' ? '#00BCD4' : '#E91E63';

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    setError('');
    setLoading(true);
    try {
      const res = await adminApi.login(username, password);
      setAuth(res.data.token, res.data.username);
      navigate('/admin');
    } catch {
      setError('اسم المستخدم أو كلمة المرور غير صحيحة');
    } finally {
      setLoading(false);
    }
  };

  return (
    <div className="min-h-screen flex items-center justify-center" style={{ background: 'var(--theme-bg)' }}>
      <div className="grain-overlay" />

      <div
        className="absolute inset-0"
        style={{
          background: `radial-gradient(ellipse at center, ${accentColor}10 0%, transparent 70%)`,
        }}
      />

      <motion.div
        initial={{ opacity: 0, y: 30, scale: 0.95 }}
        animate={{ opacity: 1, y: 0, scale: 1 }}
        className="relative z-10 w-full max-w-md px-4"
      >
        <div className="glass-card p-10" style={{ boxShadow: `0 0 80px ${accentColor}20` }}>
          {/* Logo */}
          <div className="text-center mb-8">
            <div
              className="w-16 h-16 rounded-2xl flex items-center justify-center mx-auto mb-4"
              style={{ background: `linear-gradient(135deg, ${accentColor}, var(--theme-accent2))` }}
            >
              <Sparkles size={28} color="white" />
            </div>
            <h1 className="text-2xl font-black mb-1" style={{ color: accentColor }}>لوحة التحكم</h1>
            <p className="text-sm opacity-50" style={{ color: 'var(--theme-text)' }}>حلويات الأصيل</p>
          </div>

          <form onSubmit={handleSubmit} className="space-y-5">
            <div>
              <label className="block text-sm font-medium mb-2 opacity-70" style={{ color: 'var(--theme-text)' }}>
                اسم المستخدم
              </label>
              <div className="relative">
                <input
                  type="text"
                  value={username}
                  onChange={(e) => setUsername(e.target.value)}
                  placeholder="admin"
                  className="theme-input pr-10"
                  autoComplete="username"
                />
                <User size={16} className="absolute top-1/2 right-3 -translate-y-1/2 opacity-40" style={{ color: 'var(--theme-text)' }} />
              </div>
            </div>

            <div>
              <label className="block text-sm font-medium mb-2 opacity-70" style={{ color: 'var(--theme-text)' }}>
                كلمة المرور
              </label>
              <div className="relative">
                <input
                  type={showPass ? 'text' : 'password'}
                  value={password}
                  onChange={(e) => setPassword(e.target.value)}
                  placeholder="••••••••"
                  className="theme-input pr-10 pl-10"
                  autoComplete="current-password"
                />
                <Lock size={16} className="absolute top-1/2 right-3 -translate-y-1/2 opacity-40" style={{ color: 'var(--theme-text)' }} />
                <button
                  type="button"
                  onClick={() => setShowPass(!showPass)}
                  className="absolute top-1/2 left-3 -translate-y-1/2 opacity-40 hover:opacity-70"
                  style={{ color: 'var(--theme-text)' }}
                >
                  {showPass ? <EyeOff size={16} /> : <Eye size={16} />}
                </button>
              </div>
            </div>

            {error && (
              <motion.p
                initial={{ opacity: 0 }}
                animate={{ opacity: 1 }}
                className="text-red-400 text-sm text-center bg-red-500/10 rounded-lg px-4 py-2 border border-red-500/20"
              >
                {error}
              </motion.p>
            )}

            <motion.button
              type="submit"
              disabled={loading}
              whileHover={{ scale: 1.02 }}
              whileTap={{ scale: 0.98 }}
              className="btn-primary w-full py-4 text-base"
            >
              {loading ? '⌛ جاري الدخول...' : 'دخول للوحة التحكم'}
            </motion.button>
          </form>

          <div className="mt-6 pt-4 border-t text-center text-xs opacity-40" style={{ borderColor: 'var(--theme-border)', color: 'var(--theme-text)' }}>
            افتراضي: admin / admin123
          </div>
        </div>
      </motion.div>
    </div>
  );
}
