#!/bin/bash
set -e
echo "🧁 Velvet Crumbs Logo — Full Install..."

BASE="/var/www/halawa-store"
CLIENT="$BASE/client/src"

# ============================================================
# BRAND LOGO — SVG كب كيك احترافي مدمج
# ============================================================
cat > $CLIENT/components/BrandLogo.tsx << 'LOGOEOF'
import { Link } from 'react-router-dom';

interface Props {
  size?: 'xs' | 'sm' | 'md' | 'lg' | 'xl';
  variant?: 'full' | 'icon' | 'text';
  href?: string;
}

function CupcakeSVG({ size }: { size: number }) {
  return (
    <svg
      width={size}
      height={size}
      viewBox="0 0 120 140"
      fill="none"
      xmlns="http://www.w3.org/2000/svg"
      style={{ flexShrink: 0, display: 'block' }}
    >
      {/* ── FROSTING FILL (light cream) ── */}
      <path
        d="M18 72
           C14 56 16 42 24 32
           C30 22 40 16 60 16
           C80 16 90 22 96 32
           C104 42 106 56 102 72 Z"
        fill="var(--accent)"
        opacity="0.12"
      />

      {/* ── CUP BODY FILL ── */}
      <path
        d="M24 72 L30 108 Q36 118 60 118 Q84 118 90 108 L96 72 Z"
        fill="var(--accent)"
        opacity="0.08"
      />

      {/* ── CUP wrapper ── */}
      <path
        d="M24 72 L30 108 Q36 118 60 118 Q84 118 90 108 L96 72 Z"
        stroke="var(--accent)"
        strokeWidth="2"
        strokeLinejoin="round"
        fill="none"
      />

      {/* Vertical pleats on cup */}
      <line x1="36" y1="74" x2="32" y2="114" stroke="var(--accent)" strokeWidth="0.8" opacity="0.4"/>
      <line x1="48" y1="72" x2="46" y2="116" stroke="var(--accent)" strokeWidth="0.8" opacity="0.4"/>
      <line x1="60" y1="72" x2="60" y2="117" stroke="var(--accent)" strokeWidth="0.8" opacity="0.4"/>
      <line x1="72" y1="72" x2="74" y2="116" stroke="var(--accent)" strokeWidth="0.8" opacity="0.4"/>
      <line x1="84" y1="74" x2="88" y2="114" stroke="var(--accent)" strokeWidth="0.8" opacity="0.4"/>

      {/* Top edge of cup */}
      <path d="M24 72 Q60 66 96 72" stroke="var(--accent)" strokeWidth="1.2" fill="none" opacity="0.6"/>

      {/* ── CAKE BODY (between cup & frosting) ── */}
      <path
        d="M20 72 Q18 58 22 52 Q36 44 60 44 Q84 44 98 52 Q102 58 100 72 Z"
        stroke="var(--accent)"
        strokeWidth="2"
        strokeLinejoin="round"
        fill="none"
      />

      {/* ── FROSTING LAYER 1 (wide base) ── */}
      <path
        d="M22 52
           Q18 38 26 28
           Q36 16 60 16
           Q84 16 94 28
           Q102 38 98 52"
        stroke="var(--accent)"
        strokeWidth="2.2"
        fill="none"
        strokeLinecap="round"
      />

      {/* ── FROSTING LAYER 2 ── */}
      <path
        d="M34 28
           Q28 14 38 6
           Q46 0 60 0
           Q74 0 82 6
           Q92 14 86 28"
        stroke="var(--accent)"
        strokeWidth="2"
        fill="none"
        strokeLinecap="round"
      />

      {/* ── FROSTING LAYER 3 (narrow top) ── */}
      <path
        d="M44 6
           Q40 -6 50 -12
           Q54 -16 60 -16
           Q66 -16 70 -12
           Q80 -6 76 6"
        stroke="var(--accent)"
        strokeWidth="1.8"
        fill="none"
        strokeLinecap="round"
      />

      {/* Peak tip */}
      <path
        d="M52 -12 Q56 -20 60 -22 Q64 -20 68 -12"
        stroke="var(--accent)"
        strokeWidth="1.5"
        fill="none"
        strokeLinecap="round"
      />

      {/* ── CHERRY ON TOP ── */}
      <circle cx="60" cy="-26" r="5" stroke="var(--accent)" strokeWidth="1.8" fill="var(--accent)" opacity="0.3"/>
      <circle cx="60" cy="-26" r="5" stroke="var(--accent)" strokeWidth="1.8" fill="none"/>
      {/* Cherry stem */}
      <path d="M60 -21 Q63 -16 60 -14" stroke="var(--accent)" strokeWidth="1.2" fill="none" strokeLinecap="round"/>

      {/* ── SPRINKLE DOTS on frosting ── */}
      <circle cx="36" cy="40" r="2.5" fill="var(--accent)" opacity="0.7"/>
      <circle cx="84" cy="40" r="2.5" fill="var(--accent)" opacity="0.7"/>
      <circle cx="44" cy="16" r="2"   fill="var(--accent)" opacity="0.6"/>
      <circle cx="76" cy="16" r="2"   fill="var(--accent)" opacity="0.6"/>
      <circle cx="50" cy="4"  r="1.8" fill="var(--accent)" opacity="0.55"/>
      <circle cx="70" cy="4"  r="1.8" fill="var(--accent)" opacity="0.55"/>
      <circle cx="30" cy="56" r="2.2" fill="var(--accent)" opacity="0.5"/>
      <circle cx="90" cy="56" r="2.2" fill="var(--accent)" opacity="0.5"/>
    </svg>
  );
}

export default function BrandLogo({ size = 'md', variant = 'full', href = '/' }: Props) {
  const iconSizes = { xs: 28, sm: 34, md: 46, lg: 60, xl: 84 };
  const textSizes = {
    xs: { main: 11, sub: 8,  gap: 7  },
    sm: { main: 13, sub: 10, gap: 8  },
    md: { main: 17, sub: 12, gap: 10 },
    lg: { main: 22, sub: 15, gap: 13 },
    xl: { main: 30, sub: 21, gap: 18 },
  };

  const iconSize = iconSizes[size];
  const ts = textSizes[size];

  return (
    <Link
      to={href}
      style={{ textDecoration: 'none', color: 'inherit', display: 'inline-flex', alignItems: 'center', gap: ts.gap }}
    >
      {variant !== 'text' && <CupcakeSVG size={iconSize} />}

      {variant !== 'icon' && (
        <div style={{ lineHeight: 1.15, userSelect: 'none' }}>
          <div style={{
            fontFamily: '"Cormorant Garamond", "El Messiri", Georgia, serif',
            fontWeight: 300,
            fontSize: ts.main,
            letterSpacing: '0.28em',
            color: 'var(--accent)',
            textTransform: 'uppercase',
            whiteSpace: 'nowrap',
          }}>
            VELVET
          </div>
          <div style={{
            fontFamily: '"Cormorant Garamond", "El Messiri", Georgia, serif',
            fontWeight: 300,
            fontSize: ts.sub,
            letterSpacing: '0.38em',
            color: 'var(--text-muted)',
            textTransform: 'uppercase',
            whiteSpace: 'nowrap',
          }}>
            CRUMBS
          </div>
        </div>
      )}
    </Link>
  );
}
LOGOEOF

# ============================================================
# UPDATE NAVBAR — يستخدم البراند لوغو بأحجام مختلفة
# ============================================================
cat > $CLIENT/components/Navbar.tsx << 'NAVEOF'
import { useState, useEffect, useRef } from 'react';
import { Link, useLocation, useNavigate } from 'react-router-dom';
import { ShoppingCart, Menu, X, User, LogOut, Settings, Package } from 'lucide-react';
import { motion, AnimatePresence } from 'framer-motion';
import { useCartStore } from '../store/cartStore';
import { useAuthStore } from '../store/authStore';
import BrandLogo from './BrandLogo';

export default function Navbar() {
  const [open, setOpen] = useState(false);
  const [userMenu, setUserMenu] = useState(false);
  const [scrolled, setScrolled] = useState(false);
  const items = useCartStore(s => s.items);
  const { user, isLoggedIn, logout } = useAuthStore();
  const location = useLocation();
  const navigate = useNavigate();
  const menuRef = useRef<HTMLDivElement>(null);
  const cartCount = items.reduce((s, i) => s + i.qty, 0);

  useEffect(() => {
    const onScroll = () => setScrolled(window.scrollY > 30);
    window.addEventListener('scroll', onScroll);
    const onClickOut = (e: MouseEvent) => {
      if (menuRef.current && !menuRef.current.contains(e.target as Node)) setUserMenu(false);
    };
    document.addEventListener('mousedown', onClickOut);
    return () => { window.removeEventListener('scroll', onScroll); document.removeEventListener('mousedown', onClickOut); };
  }, []);

  useEffect(() => { setOpen(false); setUserMenu(false); }, [location.pathname]);

  const links = [
    { to: '/', label: 'الرئيسية' },
    { to: '/products', label: 'المنتجات' },
    { to: '/about', label: 'من نحن' },
    { to: '/contact', label: 'تواصل' },
  ];

  const handleLogout = () => { logout(); navigate('/'); };

  return (
    <nav style={{
      position: 'fixed', top: 0, left: 0, right: 0, zIndex: 100,
      transition: 'all 0.4s ease',
      background: scrolled ? 'rgba(8,3,8,0.88)' : 'transparent',
      backdropFilter: scrolled ? 'blur(24px)' : 'none',
      WebkitBackdropFilter: scrolled ? 'blur(24px)' : 'none',
      borderBottom: scrolled ? '1px solid var(--border-soft)' : 'none',
    }}>
      {/* ── MAIN BAR ── */}
      <div style={{
        maxWidth: 1280, margin: '0 auto',
        padding: '0 20px',
        height: 64,
        display: 'flex', alignItems: 'center', justifyContent: 'space-between',
        gap: 12,
      }}>
        {/* Logo */}
        <BrandLogo size="md" />

        {/* Desktop Links */}
        <div className="hidden md:flex" style={{ alignItems: 'center', gap: 28 }}>
          {links.map(l => (
            <Link key={l.to} to={l.to} style={{
              fontSize: '0.875rem', fontWeight: 500, textDecoration: 'none',
              color: location.pathname === l.to ? 'var(--accent)' : 'var(--text-muted)',
              transition: 'color 0.2s',
              fontFamily: 'Tajawal, sans-serif',
              borderBottom: location.pathname === l.to ? '2px solid var(--accent)' : '2px solid transparent',
              paddingBottom: 2,
            }}>
              {l.label}
            </Link>
          ))}
        </div>

        {/* Actions */}
        <div style={{ display: 'flex', alignItems: 'center', gap: 6 }}>
          {/* Cart */}
          <Link to="/cart" style={{
            position: 'relative', padding: 8, borderRadius: 12,
            display: 'flex', color: 'var(--accent)',
            textDecoration: 'none',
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
                    fontSize: 10, fontWeight: 900,
                    display: 'flex', alignItems: 'center', justifyContent: 'center',
                    fontFamily: 'Tajawal, sans-serif',
                  }}>
                  {cartCount}
                </motion.span>
              )}
            </AnimatePresence>
          </Link>

          {/* User */}
          <div style={{ position: 'relative' }} ref={menuRef}>
            {isLoggedIn() ? (
              <>
                <button onClick={() => setUserMenu(!userMenu)} style={{
                  display: 'flex', alignItems: 'center', gap: 8,
                  padding: '6px 10px', borderRadius: 12,
                  background: 'none', border: 'none', cursor: 'pointer',
                  color: 'var(--text)',
                }}>
                  <div style={{
                    width: 30, height: 30, borderRadius: 8,
                    background: 'linear-gradient(135deg,var(--accent),var(--accent-deep))',
                    display: 'flex', alignItems: 'center', justifyContent: 'center',
                    fontSize: 13, fontWeight: 700, color: '#1A0C08',
                    fontFamily: 'Tajawal, sans-serif',
                  }}>
                    {user?.name?.[0]?.toUpperCase()}
                  </div>
                  <span className="hidden sm:block" style={{
                    fontSize: 13, fontWeight: 500, color: 'var(--text-muted)',
                    maxWidth: 80, overflow: 'hidden', textOverflow: 'ellipsis', whiteSpace: 'nowrap',
                    fontFamily: 'Tajawal, sans-serif',
                  }}>
                    {user?.name?.split(' ')[0]}
                  </span>
                </button>

                <AnimatePresence>
                  {userMenu && (
                    <motion.div
                      initial={{ opacity: 0, y: 8, scale: 0.95 }}
                      animate={{ opacity: 1, y: 0, scale: 1 }}
                      exit={{ opacity: 0, y: 8, scale: 0.95 }}
                      style={{
                        position: 'absolute', left: 0, top: 'calc(100% + 8px)',
                        width: 220, zIndex: 200,
                        background: 'var(--bg-surface)',
                        border: '1px solid var(--border)',
                        borderRadius: 16, padding: 8,
                        boxShadow: '0 20px 60px rgba(0,0,0,0.4)',
                      }}>
                      <div style={{ padding: '10px 14px 8px', borderBottom: '1px solid var(--border-soft)', marginBottom: 4 }}>
                        <p style={{ fontWeight: 700, fontSize: 13, margin: 0, fontFamily: 'Tajawal, sans-serif' }}>{user?.name}</p>
                        <p style={{ color: 'var(--text-muted)', fontSize: 11, margin: '2px 0 0', fontFamily: 'Tajawal, sans-serif' }}>{user?.email}</p>
                      </div>
                      {user?.role === 'admin' && (
                        <Link to="/admin/dashboard" style={{
                          display: 'flex', alignItems: 'center', gap: 8, padding: '10px 14px',
                          borderRadius: 10, fontSize: 13, fontWeight: 700,
                          color: 'var(--accent)', textDecoration: 'none',
                          fontFamily: 'Tajawal, sans-serif',
                        }}>
                          <Settings style={{ width: 15, height: 15 }} /> لوحة التحكم
                        </Link>
                      )}
                      <Link to="/profile" style={{
                        display: 'flex', alignItems: 'center', gap: 8, padding: '10px 14px',
                        borderRadius: 10, fontSize: 13, color: 'var(--text-muted)',
                        textDecoration: 'none', fontFamily: 'Tajawal, sans-serif',
                      }}>
                        <User style={{ width: 15, height: 15 }} /> ملفي الشخصي
                      </Link>
                      <Link to="/profile" style={{
                        display: 'flex', alignItems: 'center', gap: 8, padding: '10px 14px',
                        borderRadius: 10, fontSize: 13, color: 'var(--text-muted)',
                        textDecoration: 'none', fontFamily: 'Tajawal, sans-serif',
                      }}>
                        <Package style={{ width: 15, height: 15 }} /> طلباتي
                      </Link>
                      <button onClick={handleLogout} style={{
                        display: 'flex', alignItems: 'center', gap: 8, padding: '10px 14px',
                        borderRadius: 10, fontSize: 13, color: '#EF4444', width: '100%',
                        background: 'none', border: 'none', cursor: 'pointer',
                        fontFamily: 'Tajawal, sans-serif', textAlign: 'right',
                      }}>
                        <LogOut style={{ width: 15, height: 15 }} /> تسجيل الخروج
                      </button>
                    </motion.div>
                  )}
                </AnimatePresence>
              </>
            ) : (
              <Link to="/login" style={{
                display: 'inline-flex', alignItems: 'center', gap: 6,
                padding: '8px 16px', borderRadius: 50, fontSize: '0.82rem',
                fontWeight: 600, color: 'var(--text)', textDecoration: 'none',
                border: '1.5px solid var(--border)', transition: 'all 0.25s',
                fontFamily: 'Tajawal, sans-serif',
              }}>
                <User style={{ width: 14, height: 14 }} /> دخول
              </Link>
            )}
          </div>

          {/* Hamburger */}
          <button
            className="md:hidden"
            onClick={() => setOpen(!open)}
            style={{ background: 'none', border: 'none', cursor: 'pointer', color: 'var(--text)', padding: 8, borderRadius: 10 }}
          >
            {open ? <X style={{ width: 20, height: 20 }} /> : <Menu style={{ width: 20, height: 20 }} />}
          </button>
        </div>
      </div>

      {/* ── MOBILE MENU ── */}
      <AnimatePresence>
        {open && (
          <motion.div
            initial={{ opacity: 0, height: 0 }}
            animate={{ opacity: 1, height: 'auto' }}
            exit={{ opacity: 0, height: 0 }}
            style={{
              overflow: 'hidden',
              background: 'var(--bg-mid)',
              borderTop: '1px solid var(--border-soft)',
            }}>
            {links.map(l => (
              <Link key={l.to} to={l.to}
                onClick={() => setOpen(false)}
                style={{
                  display: 'block', padding: '14px 20px',
                  borderBottom: '1px solid var(--border-soft)',
                  color: location.pathname === l.to ? 'var(--accent)' : 'var(--text-muted)',
                  textDecoration: 'none', fontSize: '0.9rem', fontWeight: 500,
                  fontFamily: 'Tajawal, sans-serif',
                }}>
                {l.label}
              </Link>
            ))}
            {!isLoggedIn() && (
              <Link to="/login" onClick={() => setOpen(false)} style={{
                display: 'block', padding: '14px 20px',
                color: 'var(--accent)', fontWeight: 700,
                textDecoration: 'none', fontSize: '0.9rem',
                fontFamily: 'Tajawal, sans-serif',
              }}>
                👤 دخول / تسجيل
              </Link>
            )}
            {isLoggedIn() && (
              <>
                <Link to="/profile" onClick={() => setOpen(false)} style={{
                  display: 'block', padding: '14px 20px',
                  borderBottom: '1px solid var(--border-soft)',
                  color: 'var(--text-muted)', textDecoration: 'none',
                  fontSize: '0.9rem', fontFamily: 'Tajawal, sans-serif',
                }}>
                  👤 {user?.name}
                </Link>
                {user?.role === 'admin' && (
                  <Link to="/admin/dashboard" onClick={() => setOpen(false)} style={{
                    display: 'block', padding: '14px 20px',
                    borderBottom: '1px solid var(--border-soft)',
                    color: 'var(--accent)', fontWeight: 700,
                    textDecoration: 'none', fontSize: '0.9rem',
                    fontFamily: 'Tajawal, sans-serif',
                  }}>
                    ⚙️ لوحة التحكم
                  </Link>
                )}
                <button onClick={() => { setOpen(false); handleLogout(); }} style={{
                  display: 'block', width: '100%', padding: '14px 20px',
                  textAlign: 'right', color: '#EF4444', background: 'none',
                  border: 'none', cursor: 'pointer', fontSize: '0.9rem',
                  fontFamily: 'Tajawal, sans-serif',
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
NAVEOF

# ============================================================
# UPDATE LOGIN PAGE — uses BrandLogo
# ============================================================
cat > $CLIENT/pages/admin/Login.tsx << 'LOGINEOF'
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
LOGINEOF

# ============================================================
# BUILD
# ============================================================
echo ""
echo "✅ اكتمل! الآن شغّل:"
echo ""
echo "cd /var/www/halawa-store/client && npm run build && pm2 restart halawa-api"
