import { useState, useEffect, useRef } from 'react';
import { Link, useLocation, useNavigate } from 'react-router-dom';
import { ShoppingCart, Menu, X, User, LogOut, Settings, Search, ChevronDown } from 'lucide-react';
import { motion, AnimatePresence } from 'framer-motion';
import { useCartStore } from '../store/cartStore';
import { useAuthStore } from '../store/authStore';
import { useUIStore } from '../store/uiStore';
import BrandLogo from './BrandLogo';

export default function Navbar() {
  const [open, setOpen] = useState(false);
  const [userMenu, setUserMenu] = useState(false);
  const [scrolled, setScrolled] = useState(false);
  const [searchOpen, setSearchOpen] = useState(false);
  const [searchQ, setSearchQ] = useState('');
  const items = useCartStore(s => s.items);
  const { user, isLoggedIn, logout } = useAuthStore();
  const { openLogin, openRegister } = useUIStore();
  const location = useLocation();
  const navigate = useNavigate();
  const menuRef = useRef<HTMLDivElement>(null);
  const cartCount = items.reduce((s, i) => s + i.qty, 0);

  useEffect(() => {
    const onScroll = () => setScrolled(window.scrollY > 10);
    window.addEventListener('scroll', onScroll);
    const onOut = (e: MouseEvent) => {
      if (menuRef.current && !menuRef.current.contains(e.target as Node)) setUserMenu(false);
    };
    document.addEventListener('mousedown', onOut);
    return () => { window.removeEventListener('scroll', onScroll); document.removeEventListener('mousedown', onOut); };
  }, []);

  useEffect(() => { setOpen(false); setUserMenu(false); }, [location.pathname]);

  const handleSearch = (e: React.FormEvent) => {
    e.preventDefault();
    if (searchQ.trim()) { navigate(`/products?search=${searchQ}`); setSearchOpen(false); setSearchQ(''); }
  };

  const links = [
    { to: '/products?sort=featured', label: '🔥 عروض' },
    { to: '/products?category=2', label: 'كيك' },
    { to: '/products?category=4', label: 'الكنافة' },
    { to: '/products?category=3', label: 'صواني الشوكولاتة' },
    { to: '/products?category=5', label: 'تمور' },
  ];

  return (
    <nav className={`navbar ${scrolled ? 'scrolled' : ''}`} style={{ zIndex: 100 }}>
      {/* Main bar */}
      <div style={{
        maxWidth: 1280, margin: '0 auto', padding: '0 20px',
        height: 68, display: 'flex', alignItems: 'center', gap: 12,
      }}>
        {/* Mobile hamburger */}
        <button onClick={() => setOpen(!open)} className="flex md:hidden"
          style={{ background: 'none', border: 'none', cursor: 'pointer', color: 'var(--text)', padding: 6, borderRadius: 8, flexShrink: 0 }}>
          {open ? <X size={22} /> : <Menu size={22} />}
        </button>

        {/* Logo */}
        <BrandLogo size="md" />

        {/* Search bar — center, desktop */}
        <form onSubmit={handleSearch} className="hidden md:flex"
          style={{ flex: 1, maxWidth: 420, margin: '0 auto', position: 'relative' }}>
          <input
            placeholder="ابحث عن منتج..."
            value={searchQ}
            onChange={e => setSearchQ(e.target.value)}
            style={{
              width: '100%', paddingRight: 44, paddingLeft: 14,
              height: 42, borderRadius: 10,
              fontFamily: 'Tajawal, sans-serif', fontSize: '0.875rem',
            }}
          />
          <button type="submit" style={{
            position: 'absolute', right: 12, top: '50%', transform: 'translateY(-50%)',
            background: 'none', border: 'none', cursor: 'pointer', color: 'var(--text-muted)',
          }}>
            <Search size={17} />
          </button>
        </form>

        {/* Right actions */}
        <div style={{ display: 'flex', alignItems: 'center', gap: 8, flexShrink: 0 }}>
          {/* Mobile search */}
          <button onClick={() => setSearchOpen(!searchOpen)} className="flex md:hidden"
            style={{ background: 'none', border: 'none', cursor: 'pointer', color: 'var(--text)', padding: 6 }}>
            <Search size={20} />
          </button>

          {/* Cart */}
          <Link to="/cart" style={{ position: 'relative', padding: 8, display: 'flex', color: 'var(--accent)', textDecoration: 'none' }}>
            <ShoppingCart size={22} />
            <AnimatePresence>
              {cartCount > 0 && (
                <motion.span key={cartCount} initial={{ scale: 0 }} animate={{ scale: 1 }} exit={{ scale: 0 }}
                  style={{ position: 'absolute', top: 2, left: 2, width: 18, height: 18, borderRadius: '50%', background: 'var(--accent)', color: '#fff', fontSize: 10, fontWeight: 900, display: 'flex', alignItems: 'center', justifyContent: 'center', fontFamily: 'Tajawal,sans-serif' }}>
                  {cartCount}
                </motion.span>
              )}
            </AnimatePresence>
          </Link>

          {/* Auth */}
          {isLoggedIn() ? (
            <div style={{ position: 'relative' }} ref={menuRef}>
              <button onClick={() => setUserMenu(!userMenu)} style={{
                display: 'flex', alignItems: 'center', gap: 6, padding: '6px 10px',
                borderRadius: 50, background: 'var(--glass)', border: '1px solid var(--border)',
                cursor: 'pointer', color: 'var(--text)',
              }}>
                <div style={{ width: 28, height: 28, borderRadius: '50%', background: 'var(--accent)', display: 'flex', alignItems: 'center', justifyContent: 'center', fontSize: 12, fontWeight: 700, color: '#fff', fontFamily: 'Tajawal,sans-serif' }}>
                  {user?.name?.[0]?.toUpperCase()}
                </div>
                <span className="hidden sm:block" style={{ fontSize: 13, fontFamily: 'Tajawal,sans-serif', fontWeight: 500, color: 'var(--text)' }}>
                  {user?.name?.split(' ')[0]}
                </span>
                <ChevronDown size={13} style={{ color: 'var(--text-muted)' }} />
              </button>
              <AnimatePresence>
                {userMenu && (
                  <motion.div initial={{ opacity: 0, y: 8, scale: 0.95 }} animate={{ opacity: 1, y: 0, scale: 1 }} exit={{ opacity: 0, y: 8, scale: 0.95 }}
                    style={{ position: 'absolute', left: 0, top: 'calc(100% + 8px)', width: 210, zIndex: 200, borderRadius: 14, padding: 8, background: 'var(--bg-mid)', border: '1px solid var(--border)', boxShadow: '0 16px 48px rgba(0,0,0,0.15)' }}>
                    <div style={{ padding: '8px 12px 10px', borderBottom: '1px solid var(--border-soft)', marginBottom: 4 }}>
                      <p style={{ fontWeight: 700, fontSize: 13, margin: 0, fontFamily: 'Tajawal,sans-serif' }}>{user?.name}</p>
                      <p style={{ fontSize: 11, margin: '2px 0 0', color: 'var(--text-muted)', fontFamily: 'Tajawal,sans-serif' }}>{user?.email}</p>
                    </div>
                    {user?.role === 'admin' && (
                      <Link to="/admin/dashboard" style={{ display: 'flex', alignItems: 'center', gap: 8, padding: '9px 12px', borderRadius: 8, fontSize: 13, fontWeight: 700, color: 'var(--accent)', textDecoration: 'none', fontFamily: 'Tajawal,sans-serif' }}>
                        <Settings size={14} /> لوحة التحكم
                      </Link>
                    )}
                    <button onClick={() => { logout(); navigate('/'); }} style={{ display: 'flex', alignItems: 'center', gap: 8, padding: '9px 12px', borderRadius: 8, fontSize: 13, color: '#EF4444', width: '100%', background: 'none', border: 'none', cursor: 'pointer', fontFamily: 'Tajawal,sans-serif', textAlign: 'right' }}>
                      <LogOut size={14} /> تسجيل الخروج
                    </button>
                  </motion.div>
                )}
              </AnimatePresence>
            </div>
          ) : (
            <div className="hidden sm:flex" style={{ alignItems: 'center', gap: 8 }}>
              <button onClick={openLogin} style={{ padding: '8px 16px', borderRadius: 8, border: '1.5px solid var(--border)', background: 'none', cursor: 'pointer', fontSize: '0.82rem', fontWeight: 600, color: 'var(--text)', fontFamily: 'Tajawal,sans-serif' }}>
                دخول
              </button>
              <button onClick={openRegister} className="accent-btn" style={{ padding: '8px 16px', borderRadius: 8, fontSize: '0.82rem' }}>
                تسجيل
              </button>
            </div>
          )}
        </div>
      </div>

      {/* Categories bar — desktop */}
      <div className="hidden md:flex" style={{ borderTop: '1px solid var(--border-soft)', background: 'var(--bg-mid)' }}>
        <div style={{ maxWidth: 1280, margin: '0 auto', padding: '0 20px', display: 'flex', alignItems: 'center', gap: 4, height: 46, overflowX: 'auto' }}>
          {links.map(l => (
            <Link key={l.to} to={l.to} style={{
              padding: '6px 16px', borderRadius: 50, whiteSpace: 'nowrap', flexShrink: 0,
              textDecoration: 'none', fontFamily: 'Tajawal,sans-serif', fontSize: '0.85rem', fontWeight: 500,
              color: 'var(--text-muted)', transition: 'all 0.2s',
              background: 'transparent',
            }}
              onMouseEnter={e => { (e.target as HTMLElement).style.color = 'var(--accent)'; (e.target as HTMLElement).style.background = 'var(--glass2)'; }}
              onMouseLeave={e => { (e.target as HTMLElement).style.color = 'var(--text-muted)'; (e.target as HTMLElement).style.background = 'transparent'; }}>
              {l.label}
            </Link>
          ))}
        </div>
      </div>

      {/* Mobile search */}
      <AnimatePresence>
        {searchOpen && (
          <motion.div initial={{ opacity: 0, height: 0 }} animate={{ opacity: 1, height: 'auto' }} exit={{ opacity: 0, height: 0 }}
            style={{ background: 'var(--bg-mid)', borderTop: '1px solid var(--border-soft)', padding: '10px 16px', overflow: 'hidden' }}>
            <form onSubmit={handleSearch} style={{ position: 'relative' }}>
              <input placeholder="ابحث..." value={searchQ} onChange={e => setSearchQ(e.target.value)}
                style={{ paddingRight: 44, fontFamily: 'Tajawal,sans-serif' }} autoFocus />
              <button type="submit" style={{ position: 'absolute', right: 12, top: '50%', transform: 'translateY(-50%)', background: 'none', border: 'none', cursor: 'pointer', color: 'var(--text-muted)' }}>
                <Search size={16} />
              </button>
            </form>
          </motion.div>
        )}
      </AnimatePresence>

      {/* Mobile menu */}
      <AnimatePresence>
        {open && (
          <motion.div initial={{ opacity: 0, height: 0 }} animate={{ opacity: 1, height: 'auto' }} exit={{ opacity: 0, height: 0 }}
            style={{ background: 'var(--bg-mid)', borderTop: '1px solid var(--border-soft)', overflow: 'hidden' }}>
            {links.map(l => (
              <Link key={l.to} to={l.to} onClick={() => setOpen(false)} style={{ display: 'block', padding: '13px 20px', borderBottom: '1px solid var(--border-soft)', color: 'var(--text-muted)', textDecoration: 'none', fontSize: '0.9rem', fontFamily: 'Tajawal,sans-serif', fontWeight: 500 }}>
                {l.label}
              </Link>
            ))}
            {!isLoggedIn() && (
              <div style={{ display: 'flex', gap: 10, padding: '12px 16px' }}>
                <button onClick={() => { setOpen(false); openLogin(); }} style={{ flex: 1, padding: 10, borderRadius: 8, border: '1.5px solid var(--border)', background: 'none', cursor: 'pointer', fontFamily: 'Tajawal,sans-serif', fontWeight: 600, color: 'var(--text)', fontSize: '0.875rem' }}>دخول</button>
                <button onClick={() => { setOpen(false); openRegister(); }} className="accent-btn" style={{ flex: 1, justifyContent: 'center', borderRadius: 8, padding: 10, fontSize: '0.875rem' }}>تسجيل</button>
              </div>
            )}
          </motion.div>
        )}
      </AnimatePresence>
    </nav>
  );
}
