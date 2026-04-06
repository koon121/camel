#!/bin/bash
set -e
echo "🔐 بوابة دخول موحدة داخل المتجر..."

BASE="/var/www/halawa-store"
CLIENT="$BASE/client/src"

# ============================================================
# 1. AUTH MODAL COMPONENT — يفتح كـ overlay داخل المتجر
# ============================================================
mkdir -p $CLIENT/components
cat > $CLIENT/components/AuthModal.tsx << 'EOF'
import { useState } from 'react';
import { useNavigate } from 'react-router-dom';
import { motion, AnimatePresence } from 'framer-motion';
import { X, Mail, Lock, User, Phone, Eye, EyeOff, MapPin } from 'lucide-react';
import toast from 'react-hot-toast';
import { useAuthStore } from '../store/authStore';
import api from '../lib/api';

interface Props {
  open: boolean;
  onClose: () => void;
  defaultTab?: 'login' | 'register';
}

export default function AuthModal({ open, onClose, defaultTab = 'login' }: Props) {
  const [tab, setTab] = useState<'login' | 'register'>(defaultTab);
  const [showPass, setShowPass] = useState(false);
  const [loading, setLoading] = useState(false);
  const { login } = useAuthStore();
  const navigate = useNavigate();

  const [loginForm, setLoginForm] = useState({ email: '', password: '' });
  const [regForm, setRegForm] = useState({
    name: '', email: '', phone: '', password: '', confirm: '', city: ''
  });

  const handleLogin = async () => {
    if (!loginForm.email || !loginForm.password) {
      toast.error('يرجى تعبئة جميع الحقول', { className: 'liquid-toast' }); return;
    }
    setLoading(true);
    try {
      const r = await api.post('/auth/login', { email: loginForm.email, password: loginForm.password });
      login(r.data.token, r.data.user);
      toast.success(`مرحباً ${r.data.user.name} 👋`, { className: 'liquid-toast' });
      onClose();
      if (r.data.user.role === 'admin') navigate('/admin/dashboard');
    } catch (e: any) {
      toast.error(e.response?.data?.error || 'بيانات الدخول غير صحيحة', { className: 'liquid-toast' });
    }
    setLoading(false);
  };

  const handleRegister = async () => {
    if (!regForm.name || !regForm.email || !regForm.password) {
      toast.error('يرجى تعبئة الحقول المطلوبة', { className: 'liquid-toast' }); return;
    }
    if (regForm.password.length < 6) {
      toast.error('كلمة المرور 6 أحرف على الأقل', { className: 'liquid-toast' }); return;
    }
    if (regForm.password !== regForm.confirm) {
      toast.error('كلمة المرور غير متطابقة', { className: 'liquid-toast' }); return;
    }
    setLoading(true);
    try {
      const r = await api.post('/auth/register', {
        name: regForm.name, email: regForm.email,
        phone: regForm.phone, password: regForm.password, city: regForm.city
      });
      login(r.data.token, r.data.user);
      toast.success('تم إنشاء حسابك بنجاح 🎉', { className: 'liquid-toast' });
      onClose();
    } catch (e: any) {
      toast.error(e.response?.data?.error || 'حدث خطأ', { className: 'liquid-toast' });
    }
    setLoading(false);
  };

  return (
    <AnimatePresence>
      {open && (
        <>
          {/* Backdrop */}
          <motion.div
            initial={{ opacity: 0 }} animate={{ opacity: 1 }} exit={{ opacity: 0 }}
            onClick={onClose}
            style={{
              position: 'fixed', inset: 0, zIndex: 300,
              background: 'rgba(0,0,0,0.75)',
              backdropFilter: 'blur(10px)',
              WebkitBackdropFilter: 'blur(10px)',
            }}
          />

          {/* Modal */}
          <motion.div
            initial={{ opacity: 0, scale: 0.9, y: 30 }}
            animate={{ opacity: 1, scale: 1, y: 0 }}
            exit={{ opacity: 0, scale: 0.92, y: 20 }}
            transition={{ type: 'spring', stiffness: 280, damping: 24 }}
            style={{
              position: 'fixed', zIndex: 301,
              top: '50%', left: '50%',
              transform: 'translate(-50%, -50%)',
              width: '100%', maxWidth: 420,
              maxHeight: '90vh', overflowY: 'auto',
              padding: '0 16px',
            }}
          >
            <div style={{
              background: 'var(--bg-surface)',
              border: '1px solid var(--border)',
              borderRadius: 24,
              overflow: 'hidden',
              boxShadow: '0 30px 80px rgba(0,0,0,0.5), 0 0 0 1px var(--border)',
            }}>
              {/* Header */}
              <div style={{
                padding: '20px 24px 0',
                display: 'flex', alignItems: 'center', justifyContent: 'space-between',
              }}>
                {/* Logo small */}
                <div style={{ display: 'flex', alignItems: 'center', gap: 10 }}>
                  <svg width="32" height="32" viewBox="0 0 120 140" fill="none">
                    <path d="M24 72 L30 108 Q36 118 60 118 Q84 118 90 108 L96 72 Z"
                      stroke="var(--accent)" strokeWidth="2" strokeLinejoin="round" fill="none"/>
                    <line x1="48" y1="72" x2="46" y2="116" stroke="var(--accent)" strokeWidth="0.8" opacity="0.4"/>
                    <line x1="60" y1="72" x2="60" y2="117" stroke="var(--accent)" strokeWidth="0.8" opacity="0.4"/>
                    <line x1="72" y1="72" x2="74" y2="116" stroke="var(--accent)" strokeWidth="0.8" opacity="0.4"/>
                    <path d="M20 72 Q18 58 22 52 Q36 44 60 44 Q84 44 98 52 Q102 58 100 72 Z"
                      stroke="var(--accent)" strokeWidth="2" fill="none"/>
                    <path d="M22 52 Q18 38 26 28 Q36 16 60 16 Q84 16 94 28 Q102 38 98 52"
                      stroke="var(--accent)" strokeWidth="2.2" fill="none" strokeLinecap="round"/>
                    <path d="M34 28 Q28 14 38 6 Q46 0 60 0 Q74 0 82 6 Q92 14 86 28"
                      stroke="var(--accent)" strokeWidth="2" fill="none" strokeLinecap="round"/>
                    <path d="M44 6 Q40 -6 50 -12 Q54 -16 60 -16 Q66 -16 70 -12 Q80 -6 76 6"
                      stroke="var(--accent)" strokeWidth="1.8" fill="none" strokeLinecap="round"/>
                    <circle cx="60" cy="-26" r="5" stroke="var(--accent)" strokeWidth="1.8" fill="none"/>
                    <circle cx="36" cy="40" r="2.5" fill="var(--accent)" opacity="0.7"/>
                    <circle cx="84" cy="40" r="2.5" fill="var(--accent)" opacity="0.7"/>
                    <circle cx="44" cy="16" r="2" fill="var(--accent)" opacity="0.6"/>
                    <circle cx="76" cy="16" r="2" fill="var(--accent)" opacity="0.6"/>
                  </svg>
                  <div>
                    <div style={{
                      fontFamily: '"Cormorant Garamond", serif',
                      fontSize: 15, fontWeight: 300,
                      letterSpacing: '0.2em', color: 'var(--accent)',
                      textTransform: 'uppercase', lineHeight: 1.1,
                    }}>VELVET</div>
                    <div style={{
                      fontFamily: '"Cormorant Garamond", serif',
                      fontSize: 10, fontWeight: 300,
                      letterSpacing: '0.3em', color: 'var(--text-muted)',
                      textTransform: 'uppercase', lineHeight: 1,
                    }}>CRUMBS</div>
                  </div>
                </div>
                <button onClick={onClose} style={{
                  background: 'var(--glass2)', border: '1px solid var(--border-soft)',
                  borderRadius: '50%', width: 32, height: 32,
                  display: 'flex', alignItems: 'center', justifyContent: 'center',
                  cursor: 'pointer', color: 'var(--text-muted)',
                }}>
                  <X style={{ width: 15, height: 15 }} />
                </button>
              </div>

              {/* Tabs */}
              <div style={{ padding: '16px 24px 0' }}>
                <div style={{
                  display: 'flex', gap: 4, padding: 4,
                  background: 'var(--glass2)', borderRadius: 14,
                  border: '1px solid var(--border-soft)',
                }}>
                  {[
                    { id: 'login', label: 'تسجيل الدخول' },
                    { id: 'register', label: 'حساب جديد' },
                  ].map(t => (
                    <button key={t.id} onClick={() => setTab(t.id as any)}
                      style={{
                        flex: 1, padding: '9px 0', borderRadius: 10,
                        border: 'none', cursor: 'pointer',
                        fontFamily: 'Tajawal, sans-serif', fontSize: 13, fontWeight: tab === t.id ? 700 : 500,
                        background: tab === t.id ? 'var(--accent)' : 'transparent',
                        color: tab === t.id ? '#fff' : 'var(--text-muted)',
                        transition: 'all 0.25s ease',
                        boxShadow: tab === t.id ? '0 4px 14px var(--glow-soft)' : 'none',
                      }}>
                      {t.label}
                    </button>
                  ))}
                </div>
              </div>

              {/* Forms */}
              <div style={{ padding: '20px 24px 24px' }}>
                <AnimatePresence mode="wait">
                  {tab === 'login' ? (
                    <motion.div key="login"
                      initial={{ opacity: 0, x: -16 }} animate={{ opacity: 1, x: 0 }}
                      exit={{ opacity: 0, x: 16 }} transition={{ duration: 0.2 }}
                      style={{ display: 'flex', flexDirection: 'column', gap: 14 }}>

                      <div>
                        <label style={{ display: 'block', fontSize: 11, color: 'var(--text-muted)', marginBottom: 6, fontFamily: 'Tajawal, sans-serif' }}>
                          البريد الإلكتروني أو اسم المستخدم
                        </label>
                        <div style={{ position: 'relative' }}>
                          <Mail style={{ position: 'absolute', right: 12, top: '50%', transform: 'translateY(-50%)', width: 15, height: 15, color: 'var(--text-dim)', pointerEvents: 'none' }} />
                          <input placeholder="أدخل البريد أو اسم المستخدم"
                            value={loginForm.email}
                            onChange={e => setLoginForm({ ...loginForm, email: e.target.value })}
                            onKeyDown={e => e.key === 'Enter' && handleLogin()}
                            style={{ paddingRight: 38 }} />
                        </div>
                      </div>

                      <div>
                        <label style={{ display: 'block', fontSize: 11, color: 'var(--text-muted)', marginBottom: 6, fontFamily: 'Tajawal, sans-serif' }}>
                          كلمة المرور
                        </label>
                        <div style={{ position: 'relative' }}>
                          <Lock style={{ position: 'absolute', right: 12, top: '50%', transform: 'translateY(-50%)', width: 15, height: 15, color: 'var(--text-dim)', pointerEvents: 'none' }} />
                          <input type={showPass ? 'text' : 'password'} placeholder="••••••••"
                            value={loginForm.password}
                            onChange={e => setLoginForm({ ...loginForm, password: e.target.value })}
                            onKeyDown={e => e.key === 'Enter' && handleLogin()}
                            style={{ paddingRight: 38, paddingLeft: 38 }} />
                          <button onClick={() => setShowPass(!showPass)} style={{
                            position: 'absolute', left: 12, top: '50%', transform: 'translateY(-50%)',
                            background: 'none', border: 'none', cursor: 'pointer', color: 'var(--text-dim)', padding: 0,
                          }}>
                            {showPass ? <EyeOff style={{ width: 15, height: 15 }} /> : <Eye style={{ width: 15, height: 15 }} />}
                          </button>
                        </div>
                      </div>

                      <button onClick={handleLogin} disabled={loading}
                        className="accent-btn"
                        style={{ width: '100%', justifyContent: 'center', padding: '13px', fontSize: '0.95rem', marginTop: 4 }}>
                        {loading ? 'جاري الدخول...' : '← دخول'}
                      </button>

                      {/* Admin hint */}
                      <div style={{
                        padding: '10px 14px', borderRadius: 10, textAlign: 'center',
                        background: 'var(--glass2)', border: '1px solid var(--border-soft)',
                      }}>
                        <p style={{ fontSize: 11, color: 'var(--text-dim)', fontFamily: 'Tajawal, sans-serif', margin: 0 }}>
                          للإدارة: <span style={{ color: 'var(--accent)', fontFamily: 'monospace' }}>admin</span>
                          {' / '}
                          <span style={{ color: 'var(--accent)', fontFamily: 'monospace' }}>admin123</span>
                        </p>
                      </div>
                    </motion.div>

                  ) : (
                    <motion.div key="register"
                      initial={{ opacity: 0, x: 16 }} animate={{ opacity: 1, x: 0 }}
                      exit={{ opacity: 0, x: -16 }} transition={{ duration: 0.2 }}
                      style={{ display: 'flex', flexDirection: 'column', gap: 12 }}>

                      {/* Name */}
                      <div>
                        <label style={{ display: 'block', fontSize: 11, color: 'var(--text-muted)', marginBottom: 6, fontFamily: 'Tajawal, sans-serif' }}>الاسم الكامل *</label>
                        <div style={{ position: 'relative' }}>
                          <User style={{ position: 'absolute', right: 12, top: '50%', transform: 'translateY(-50%)', width: 15, height: 15, color: 'var(--text-dim)', pointerEvents: 'none' }} />
                          <input placeholder="محمد أحمد" value={regForm.name}
                            onChange={e => setRegForm({ ...regForm, name: e.target.value })}
                            style={{ paddingRight: 38 }} />
                        </div>
                      </div>

                      {/* Email */}
                      <div>
                        <label style={{ display: 'block', fontSize: 11, color: 'var(--text-muted)', marginBottom: 6, fontFamily: 'Tajawal, sans-serif' }}>البريد الإلكتروني *</label>
                        <div style={{ position: 'relative' }}>
                          <Mail style={{ position: 'absolute', right: 12, top: '50%', transform: 'translateY(-50%)', width: 15, height: 15, color: 'var(--text-dim)', pointerEvents: 'none' }} />
                          <input type="email" placeholder="example@email.com" value={regForm.email}
                            onChange={e => setRegForm({ ...regForm, email: e.target.value })}
                            style={{ paddingRight: 38 }} />
                        </div>
                      </div>

                      {/* Phone + City */}
                      <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: 10 }}>
                        <div>
                          <label style={{ display: 'block', fontSize: 11, color: 'var(--text-muted)', marginBottom: 6, fontFamily: 'Tajawal, sans-serif' }}>الجوال</label>
                          <div style={{ position: 'relative' }}>
                            <Phone style={{ position: 'absolute', right: 10, top: '50%', transform: 'translateY(-50%)', width: 13, height: 13, color: 'var(--text-dim)', pointerEvents: 'none' }} />
                            <input placeholder="05xxxxxxxx" value={regForm.phone}
                              onChange={e => setRegForm({ ...regForm, phone: e.target.value })}
                              style={{ paddingRight: 30, fontSize: '0.82rem' }} />
                          </div>
                        </div>
                        <div>
                          <label style={{ display: 'block', fontSize: 11, color: 'var(--text-muted)', marginBottom: 6, fontFamily: 'Tajawal, sans-serif' }}>المدينة</label>
                          <div style={{ position: 'relative' }}>
                            <MapPin style={{ position: 'absolute', right: 10, top: '50%', transform: 'translateY(-50%)', width: 13, height: 13, color: 'var(--text-dim)', pointerEvents: 'none' }} />
                            <select value={regForm.city}
                              onChange={e => setRegForm({ ...regForm, city: e.target.value })}
                              style={{ paddingRight: 28, fontSize: '0.82rem' }}>
                              <option value="">اختر</option>
                              {['الرياض','جدة','مكة المكرمة','المدينة المنورة','الدمام','الخبر','تبوك','أبها','القصيم'].map(c => (
                                <option key={c} value={c}>{c}</option>
                              ))}
                            </select>
                          </div>
                        </div>
                      </div>

                      {/* Password */}
                      <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: 10 }}>
                        <div>
                          <label style={{ display: 'block', fontSize: 11, color: 'var(--text-muted)', marginBottom: 6, fontFamily: 'Tajawal, sans-serif' }}>كلمة المرور *</label>
                          <input type={showPass ? 'text' : 'password'} placeholder="6+ أحرف"
                            value={regForm.password}
                            onChange={e => setRegForm({ ...regForm, password: e.target.value })}
                            style={{ fontSize: '0.82rem' }} />
                        </div>
                        <div>
                          <label style={{ display: 'block', fontSize: 11, color: 'var(--text-muted)', marginBottom: 6, fontFamily: 'Tajawal, sans-serif' }}>التأكيد *</label>
                          <input type={showPass ? 'text' : 'password'} placeholder="••••••••"
                            value={regForm.confirm}
                            onChange={e => setRegForm({ ...regForm, confirm: e.target.value })}
                            style={{ fontSize: '0.82rem' }} />
                        </div>
                      </div>

                      <label style={{ display: 'flex', alignItems: 'center', gap: 8, cursor: 'pointer', fontSize: 11, color: 'var(--text-muted)', fontFamily: 'Tajawal, sans-serif' }}>
                        <input type="checkbox" required style={{ width: 'auto', accentColor: 'var(--accent)' }} />
                        أوافق على الشروط والأحكام وسياسة الخصوصية
                      </label>

                      <button onClick={handleRegister} disabled={loading}
                        className="accent-btn"
                        style={{ width: '100%', justifyContent: 'center', padding: '13px', fontSize: '0.95rem' }}>
                        {loading ? 'جاري التسجيل...' : '✨ إنشاء حساب'}
                      </button>
                    </motion.div>
                  )}
                </AnimatePresence>
              </div>
            </div>
          </motion.div>
        </>
      )}
    </AnimatePresence>
  );
}
EOF

# ============================================================
# 2. AUTH CONTEXT — Global state for modal
# ============================================================
cat > $CLIENT/store/uiStore.ts << 'EOF'
import { create } from 'zustand';

interface UIStore {
  authModalOpen: boolean;
  authModalTab: 'login' | 'register';
  openLogin: () => void;
  openRegister: () => void;
  closeAuth: () => void;
}

export const useUIStore = create<UIStore>((set) => ({
  authModalOpen: false,
  authModalTab: 'login',
  openLogin: () => set({ authModalOpen: true, authModalTab: 'login' }),
  openRegister: () => set({ authModalOpen: true, authModalTab: 'register' }),
  closeAuth: () => set({ authModalOpen: false }),
}));
EOF

# ============================================================
# 3. UPDATED NAVBAR — with login/register buttons
# ============================================================
cat > $CLIENT/components/Navbar.tsx << 'EOF'
import { useState, useEffect, useRef } from 'react';
import { Link, useLocation, useNavigate } from 'react-router-dom';
import { ShoppingCart, Menu, X, User, LogOut, Settings, Package, ChevronDown } from 'lucide-react';
import { motion, AnimatePresence } from 'framer-motion';
import { useCartStore } from '../store/cartStore';
import { useAuthStore } from '../store/authStore';
import { useUIStore } from '../store/uiStore';
import BrandLogo from './BrandLogo';

export default function Navbar() {
  const [open, setOpen] = useState(false);
  const [userMenu, setUserMenu] = useState(false);
  const [scrolled, setScrolled] = useState(false);
  const items = useCartStore(s => s.items);
  const { user, isLoggedIn, logout } = useAuthStore();
  const { openLogin, openRegister } = useUIStore();
  const location = useLocation();
  const navigate = useNavigate();
  const menuRef = useRef<HTMLDivElement>(null);
  const cartCount = items.reduce((s, i) => s + i.qty, 0);

  useEffect(() => {
    const onScroll = () => setScrolled(window.scrollY > 30);
    window.addEventListener('scroll', onScroll);
    const onOut = (e: MouseEvent) => {
      if (menuRef.current && !menuRef.current.contains(e.target as Node)) setUserMenu(false);
    };
    document.addEventListener('mousedown', onOut);
    return () => { window.removeEventListener('scroll', onScroll); document.removeEventListener('mousedown', onOut); };
  }, []);

  useEffect(() => { setOpen(false); setUserMenu(false); }, [location.pathname]);

  const links = [
    { to: '/', label: 'الرئيسية' },
    { to: '/products', label: 'المنتجات' },
    { to: '/about', label: 'من نحن' },
    { to: '/contact', label: 'تواصل' },
  ];

  const handleLogout = () => { logout(); navigate('/'); };

  const navBg = scrolled
    ? 'rgba(8,3,8,0.88)'
    : 'transparent';

  return (
    <nav style={{
      position: 'fixed', top: 0, left: 0, right: 0, zIndex: 100,
      background: navBg,
      backdropFilter: scrolled ? 'blur(24px)' : 'none',
      WebkitBackdropFilter: scrolled ? 'blur(24px)' : 'none',
      borderBottom: scrolled ? '1px solid var(--border-soft)' : 'none',
      transition: 'all 0.35s ease',
    }}>
      <div style={{
        maxWidth: 1280, margin: '0 auto', padding: '0 20px',
        height: 64, display: 'flex', alignItems: 'center',
        justifyContent: 'space-between', gap: 12,
      }}>
        {/* Logo */}
        <BrandLogo size="md" />

        {/* Desktop nav links */}
        <div className="hidden md:flex" style={{ alignItems: 'center', gap: 28, flex: 1, justifyContent: 'center' }}>
          {links.map(l => (
            <Link key={l.to} to={l.to} style={{
              fontSize: '0.875rem', fontWeight: 500, textDecoration: 'none',
              fontFamily: 'Tajawal, sans-serif',
              color: location.pathname === l.to ? 'var(--accent)' : 'var(--text-muted)',
              borderBottom: location.pathname === l.to ? '2px solid var(--accent)' : '2px solid transparent',
              paddingBottom: 2, transition: 'all 0.2s',
            }}>
              {l.label}
            </Link>
          ))}
        </div>

        {/* Right: actions */}
        <div style={{ display: 'flex', alignItems: 'center', gap: 8 }}>

          {/* Cart */}
          <Link to="/cart" style={{
            position: 'relative', padding: 8, borderRadius: 10,
            display: 'flex', color: 'var(--accent)', textDecoration: 'none',
          }}>
            <ShoppingCart style={{ width: 20, height: 20 }} />
            <AnimatePresence>
              {cartCount > 0 && (
                <motion.span key={cartCount}
                  initial={{ scale: 0 }} animate={{ scale: 1 }} exit={{ scale: 0 }}
                  style={{
                    position: 'absolute', top: 2, left: 2,
                    width: 18, height: 18, borderRadius: '50%',
                    background: 'var(--accent)', color: '#1A0C08',
                    fontSize: 10, fontWeight: 900, fontFamily: 'Tajawal, sans-serif',
                    display: 'flex', alignItems: 'center', justifyContent: 'center',
                  }}>
                  {cartCount}
                </motion.span>
              )}
            </AnimatePresence>
          </Link>

          {/* Auth buttons */}
          {isLoggedIn() ? (
            /* User menu */
            <div style={{ position: 'relative' }} ref={menuRef}>
              <button onClick={() => setUserMenu(!userMenu)} style={{
                display: 'flex', alignItems: 'center', gap: 7,
                padding: '6px 10px', borderRadius: 50,
                background: 'var(--glass)', border: '1px solid var(--border)',
                cursor: 'pointer', color: 'var(--text)',
                transition: 'all 0.2s',
              }}>
                <div style={{
                  width: 28, height: 28, borderRadius: '50%',
                  background: 'linear-gradient(135deg, var(--accent), var(--accent-deep))',
                  display: 'flex', alignItems: 'center', justifyContent: 'center',
                  fontSize: 12, fontWeight: 700, color: '#1A0C08', fontFamily: 'Tajawal, sans-serif',
                }}>
                  {user?.name?.[0]?.toUpperCase()}
                </div>
                <span className="hidden sm:block" style={{
                  fontSize: 13, fontWeight: 500, color: 'var(--text)',
                  maxWidth: 72, overflow: 'hidden', textOverflow: 'ellipsis', whiteSpace: 'nowrap',
                  fontFamily: 'Tajawal, sans-serif',
                }}>
                  {user?.name?.split(' ')[0]}
                </span>
                <ChevronDown style={{ width: 13, height: 13, color: 'var(--text-muted)', transition: 'transform 0.2s', transform: userMenu ? 'rotate(180deg)' : 'rotate(0deg)' }} />
              </button>

              <AnimatePresence>
                {userMenu && (
                  <motion.div
                    initial={{ opacity: 0, y: 8, scale: 0.95 }}
                    animate={{ opacity: 1, y: 0, scale: 1 }}
                    exit={{ opacity: 0, y: 8, scale: 0.95 }}
                    style={{
                      position: 'absolute', left: 0, top: 'calc(100% + 10px)',
                      width: 230, zIndex: 200, borderRadius: 16, padding: 8,
                      background: 'var(--bg-surface)',
                      border: '1px solid var(--border)',
                      boxShadow: '0 20px 60px rgba(0,0,0,0.45)',
                    }}>

                    {/* User info */}
                    <div style={{ padding: '10px 14px 10px', borderBottom: '1px solid var(--border-soft)', marginBottom: 6 }}>
                      <p style={{ fontWeight: 700, fontSize: 13, margin: 0, fontFamily: 'Tajawal, sans-serif', color: 'var(--text)' }}>{user?.name}</p>
                      <p style={{ fontSize: 11, margin: '3px 0 0', color: 'var(--text-muted)', fontFamily: 'Tajawal, sans-serif' }}>{user?.email}</p>
                      {user?.role === 'admin' && (
                        <span style={{
                          display: 'inline-block', marginTop: 5, fontSize: 10, fontWeight: 700,
                          padding: '2px 8px', borderRadius: 20,
                          background: 'var(--accent)', color: '#1A0C08',
                          fontFamily: 'Tajawal, sans-serif',
                        }}>⚙️ مدير</span>
                      )}
                    </div>

                    {user?.role === 'admin' && (
                      <Link to="/admin/dashboard" style={{
                        display: 'flex', alignItems: 'center', gap: 9, padding: '10px 14px',
                        borderRadius: 10, fontSize: 13, fontWeight: 700,
                        color: 'var(--accent)', textDecoration: 'none',
                        fontFamily: 'Tajawal, sans-serif', transition: 'background 0.15s',
                      }}>
                        <Settings style={{ width: 15, height: 15 }} /> لوحة التحكم
                      </Link>
                    )}

                    <Link to="/profile" style={{
                      display: 'flex', alignItems: 'center', gap: 9, padding: '10px 14px',
                      borderRadius: 10, fontSize: 13, color: 'var(--text-muted)',
                      textDecoration: 'none', fontFamily: 'Tajawal, sans-serif',
                    }}>
                      <User style={{ width: 15, height: 15 }} /> ملفي الشخصي
                    </Link>

                    <Link to="/profile" style={{
                      display: 'flex', alignItems: 'center', gap: 9, padding: '10px 14px',
                      borderRadius: 10, fontSize: 13, color: 'var(--text-muted)',
                      textDecoration: 'none', fontFamily: 'Tajawal, sans-serif',
                    }}>
                      <Package style={{ width: 15, height: 15 }} /> طلباتي
                    </Link>

                    <div style={{ borderTop: '1px solid var(--border-soft)', marginTop: 6, paddingTop: 6 }}>
                      <button onClick={handleLogout} style={{
                        display: 'flex', alignItems: 'center', gap: 9, padding: '10px 14px',
                        borderRadius: 10, fontSize: 13, color: '#EF4444', width: '100%',
                        background: 'none', border: 'none', cursor: 'pointer',
                        fontFamily: 'Tajawal, sans-serif', textAlign: 'right',
                      }}>
                        <LogOut style={{ width: 15, height: 15 }} /> تسجيل الخروج
                      </button>
                    </div>
                  </motion.div>
                )}
              </AnimatePresence>
            </div>

          ) : (
            /* Login + Register buttons */
            <div className="hidden sm:flex" style={{ alignItems: 'center', gap: 8 }}>
              <button onClick={openLogin} style={{
                padding: '8px 16px', borderRadius: 50, border: '1.5px solid var(--border)',
                background: 'none', cursor: 'pointer', fontSize: '0.82rem', fontWeight: 600,
                color: 'var(--text-muted)', fontFamily: 'Tajawal, sans-serif', transition: 'all 0.2s',
              }}>
                دخول
              </button>
              <button onClick={openRegister}
                className="accent-btn"
                style={{ padding: '8px 18px', fontSize: '0.82rem', borderRadius: 50 }}>
                تسجيل
              </button>
            </div>
          )}

          {/* Mobile hamburger */}
          <button className="md:hidden sm:hidden" onClick={() => setOpen(!open)} style={{
            background: 'none', border: 'none', cursor: 'pointer',
            color: 'var(--text)', padding: 8, borderRadius: 10,
          }}>
            {open ? <X style={{ width: 20, height: 20 }} /> : <Menu style={{ width: 20, height: 20 }} />}
          </button>

          {/* Mobile: show hamburger always */}
          <button
            onClick={() => setOpen(!open)}
            className="flex md:hidden"
            style={{
              background: 'none', border: 'none', cursor: 'pointer',
              color: 'var(--text)', padding: 6, borderRadius: 10,
            }}>
            {open ? <X style={{ width: 20, height: 20 }} /> : <Menu style={{ width: 20, height: 20 }} />}
          </button>
        </div>
      </div>

      {/* Mobile menu */}
      <AnimatePresence>
        {open && (
          <motion.div
            initial={{ opacity: 0, height: 0 }} animate={{ opacity: 1, height: 'auto' }}
            exit={{ opacity: 0, height: 0 }}
            style={{ overflow: 'hidden', background: 'var(--bg-mid)', borderTop: '1px solid var(--border-soft)' }}>

            {links.map(l => (
              <Link key={l.to} to={l.to} onClick={() => setOpen(false)} style={{
                display: 'block', padding: '13px 20px',
                borderBottom: '1px solid var(--border-soft)',
                color: location.pathname === l.to ? 'var(--accent)' : 'var(--text-muted)',
                textDecoration: 'none', fontSize: '0.9rem', fontWeight: 500,
                fontFamily: 'Tajawal, sans-serif',
              }}>
                {l.label}
              </Link>
            ))}

            {!isLoggedIn() ? (
              <div style={{ display: 'flex', gap: 10, padding: '14px 20px' }}>
                <button onClick={() => { setOpen(false); openLogin(); }} style={{
                  flex: 1, padding: '11px', borderRadius: 12,
                  border: '1.5px solid var(--border)', background: 'none',
                  cursor: 'pointer', fontSize: '0.9rem', fontWeight: 600,
                  color: 'var(--text)', fontFamily: 'Tajawal, sans-serif',
                }}>
                  دخول
                </button>
                <button onClick={() => { setOpen(false); openRegister(); }}
                  className="accent-btn" style={{ flex: 1, justifyContent: 'center', padding: '11px', borderRadius: 12, fontSize: '0.9rem' }}>
                  تسجيل
                </button>
              </div>
            ) : (
              <>
                {user?.role === 'admin' && (
                  <Link to="/admin/dashboard" onClick={() => setOpen(false)} style={{
                    display: 'block', padding: '13px 20px',
                    borderBottom: '1px solid var(--border-soft)',
                    color: 'var(--accent)', fontWeight: 700,
                    textDecoration: 'none', fontFamily: 'Tajawal, sans-serif',
                  }}>
                    ⚙️ لوحة التحكم
                  </Link>
                )}
                <Link to="/profile" onClick={() => setOpen(false)} style={{
                  display: 'block', padding: '13px 20px',
                  borderBottom: '1px solid var(--border-soft)',
                  color: 'var(--text-muted)', textDecoration: 'none', fontFamily: 'Tajawal, sans-serif',
                }}>
                  👤 {user?.name}
                </Link>
                <button onClick={() => { setOpen(false); handleLogout(); }} style={{
                  display: 'block', width: '100%', padding: '13px 20px',
                  textAlign: 'right', color: '#EF4444', background: 'none',
                  border: 'none', cursor: 'pointer', fontFamily: 'Tajawal, sans-serif', fontSize: '0.9rem',
                }}>
                  خروج ←
                </button>
              </>
            )}
          </motion.div>
        )}
      </AnimatePresence>
    </nav>
  );
}
EOF

# ============================================================
# 4. UPDATE APP.TSX — inject AuthModal globally
# ============================================================
cat > $CLIENT/App.tsx << 'EOF'
import { Routes, Route, Navigate } from 'react-router-dom';
import { AnimatePresence } from 'framer-motion';
import { useAuthStore } from './store/authStore';
import { useUIStore } from './store/uiStore';
import Navbar from './components/Navbar';
import Footer from './components/Footer';
import WhatsAppButton from './components/WhatsAppButton';
import AuthModal from './components/AuthModal';
import Home from './pages/Home';
import Products from './pages/Products';
import ProductDetail from './pages/ProductDetail';
import Cart from './pages/Cart';
import Checkout from './pages/Checkout';
import About from './pages/About';
import Contact from './pages/Contact';
import NotFound from './pages/NotFound';
import Login from './pages/admin/Login';
import Dashboard from './pages/admin/Dashboard';
import AdminProducts from './pages/admin/AdminProducts';
import AdminCategories from './pages/admin/AdminCategories';
import AdminBanners from './pages/admin/AdminBanners';
import AdminSettings from './pages/admin/AdminSettings';
import AdminTheme from './pages/admin/AdminTheme';
import AdminMessages from './pages/admin/AdminMessages';
import AdminOrders from './pages/admin/AdminOrders';
import AdminShipping from './pages/admin/AdminShipping';
import AdminCoupons from './pages/admin/AdminCoupons';
import AdminCustomers from './pages/admin/AdminCustomers';
import AdminReports from './pages/admin/AdminReports';

function AdminRoute({ children }: { children: React.ReactNode }) {
  const token = localStorage.getItem('admin_token');
  return token ? <>{children}</> : <Navigate to="/admin/login" replace />;
}
const A = ({ c }: { c: React.ReactNode }) => <AdminRoute>{c}</AdminRoute>;

const Store = ({ children }: { children: React.ReactNode }) => (
  <><Navbar />{children}<Footer /><WhatsAppButton /></>
);

export default function App() {
  const { authModalOpen, authModalTab, closeAuth } = useUIStore();

  return (
    <>
      {/* Global Auth Modal */}
      <AuthModal open={authModalOpen} onClose={closeAuth} defaultTab={authModalTab} />

      <AnimatePresence mode="wait">
        <Routes>
          {/* Admin */}
          <Route path="/admin/login"      element={<Login />} />
          <Route path="/admin"            element={<Navigate to="/admin/dashboard" replace />} />
          <Route path="/admin/dashboard"  element={<A c={<Dashboard />} />} />
          <Route path="/admin/products"   element={<A c={<AdminProducts />} />} />
          <Route path="/admin/categories" element={<A c={<AdminCategories />} />} />
          <Route path="/admin/banners"    element={<A c={<AdminBanners />} />} />
          <Route path="/admin/orders"     element={<A c={<AdminOrders />} />} />
          <Route path="/admin/customers"  element={<A c={<AdminCustomers />} />} />
          <Route path="/admin/shipping"   element={<A c={<AdminShipping />} />} />
          <Route path="/admin/coupons"    element={<A c={<AdminCoupons />} />} />
          <Route path="/admin/reports"    element={<A c={<AdminReports />} />} />
          <Route path="/admin/messages"   element={<A c={<AdminMessages />} />} />
          <Route path="/admin/theme"      element={<A c={<AdminTheme />} />} />
          <Route path="/admin/settings"   element={<A c={<AdminSettings />} />} />

          {/* Store */}
          <Route path="/"            element={<Store><Home /></Store>} />
          <Route path="/products"    element={<Store><Products /></Store>} />
          <Route path="/products/:id" element={<Store><ProductDetail /></Store>} />
          <Route path="/cart"        element={<Store><Cart /></Store>} />
          <Route path="/checkout"    element={<Store><Checkout /></Store>} />
          <Route path="/about"       element={<Store><About /></Store>} />
          <Route path="/contact"     element={<Store><Contact /></Store>} />
          <Route path="/profile"     element={<Store><div className="pt-24 p-8 text-center">الملف الشخصي قريباً</div></Store>} />
          <Route path="*"            element={<NotFound />} />
        </Routes>
      </AnimatePresence>
    </>
  );
}
EOF

echo "✅ تم!"
echo ""
echo "شغّل:"
echo "cd /var/www/halawa-store/client && npm run build && cd .. && pm2 restart halawa-api"
