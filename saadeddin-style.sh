#!/bin/bash
set -e
echo "🎂 Saadeddin Style Redesign..."

BASE="/var/www/halawa-store"
CLIENT="$BASE/client/src"

# ============================================================
# 1. ADD SAADEDDIN THEME TO CSS
# ============================================================
cat >> $CLIENT/index.css << 'SAADCSS'

/* ===== SAADEDDIN LIGHT THEME ===== */
.theme-saadeddin {
  --bg:          #FAF8F5;
  --bg-mid:      #FFFFFF;
  --bg-surface:  #FFFFFF;
  --glass:       rgba(255,255,255,0.98);
  --glass2:      rgba(250,248,245,0.95);
  --border:      rgba(0,0,0,0.07);
  --border-soft: rgba(0,0,0,0.04);
  --accent:      #2D6A4F;
  --accent-deep: #1B4332;
  --accent2:     #C9A84C;
  --glow:        rgba(45,106,79,0.2);
  --glow-soft:   rgba(45,106,79,0.08);
  --text:        #1A1A1A;
  --text-muted:  rgba(26,26,26,0.5);
  --text-dim:    rgba(26,26,26,0.3);
}

.theme-saadeddin body {
  background: #FAF8F5 !important;
}
.theme-saadeddin body::after { display: none; }

/* Navbar — white clean */
.theme-saadeddin .navbar,
.theme-saadeddin .navbar.scrolled {
  background: rgba(255,255,255,0.98) !important;
  border-bottom: 1px solid rgba(0,0,0,0.07) !important;
  backdrop-filter: blur(20px);
}

/* Cards */
.theme-saadeddin .glass-card,
.theme-saadeddin .glass,
.theme-saadeddin .product-card-link {
  background: #FFFFFF !important;
  border: 1px solid rgba(0,0,0,0.06) !important;
  box-shadow: 0 2px 12px rgba(0,0,0,0.04) !important;
}
.theme-saadeddin .glass-card:hover,
.theme-saadeddin .glass:hover,
.theme-saadeddin .product-card-link:hover {
  box-shadow: 0 6px 24px rgba(0,0,0,0.08) !important;
  border-color: rgba(45,106,79,0.2) !important;
  transform: translateY(-2px);
}
.theme-saadeddin .glass-card::before,
.theme-saadeddin .glass::before { display: none; }

/* Buttons */
.theme-saadeddin .accent-btn,
.theme-saadeddin .btn-primary {
  background: #2D6A4F !important;
  color: #fff !important;
  box-shadow: none !important;
  border-radius: 8px !important;
}
.theme-saadeddin .accent-btn:hover { background: #1B4332 !important; }

/* Bottom nav */
.theme-saadeddin .bottom-nav {
  background: rgba(255,255,255,0.98) !important;
  border-top: 1px solid rgba(0,0,0,0.07) !important;
}

/* Inputs */
.theme-saadeddin input,
.theme-saadeddin textarea,
.theme-saadeddin select {
  background: #F5F3F0 !important;
  border: 1.5px solid rgba(0,0,0,0.1) !important;
  color: #1A1A1A !important;
}
.theme-saadeddin input:focus,
.theme-saadeddin textarea:focus {
  border-color: #2D6A4F !important;
  box-shadow: 0 0 0 3px rgba(45,106,79,0.1) !important;
}

/* Category pills */
.theme-saadeddin .cat-pill {
  background: #FFFFFF;
  border: 1.5px solid rgba(0,0,0,0.1);
  color: #1A1A1A;
  border-radius: 50px;
  padding: 8px 18px;
  font-weight: 500;
  transition: all 0.2s;
}
.theme-saadeddin .cat-pill:hover,
.theme-saadeddin .cat-pill.active {
  background: #2D6A4F;
  color: #fff;
  border-color: #2D6A4F;
}

/* Discount badge */
.discount-badge {
  background: linear-gradient(135deg, #2D6A4F, #1B4332);
  color: #fff;
  border-radius: 12px;
  padding: 8px;
  text-align: center;
  font-family: 'Tajawal', sans-serif;
}
.discount-badge .pct { font-size: 1.1rem; font-weight: 900; display: block; }
.discount-badge .txt { font-size: 0.6rem; display: block; opacity: 0.85; line-height: 1.2; }
SAADCSS

# ============================================================
# 2. SAADEDDIN-STYLE NAVBAR
# ============================================================
cat > $CLIENT/components/Navbar.tsx << 'EOF'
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
EOF

# ============================================================
# 3. HOME PAGE — Saadeddin style
# ============================================================
cat > $CLIENT/pages/Home.tsx << 'EOF'
import { useEffect, useState } from 'react';
import { Link } from 'react-router-dom';
import { motion } from 'framer-motion';
import { ChevronLeft, Truck, Star, Shield, Clock } from 'lucide-react';
import ProductCard from '../components/ProductCard';
import LoadingSkeleton from '../components/LoadingSkeleton';
import api from '../lib/api';

export default function Home() {
  const [products, setProducts] = useState<any[]>([]);
  const [categories, setCategories] = useState<any[]>([]);
  const [banners, setBanners] = useState<any[]>([]);
  const [settings, setSettings] = useState<any>({});
  const [loading, setLoading] = useState(true);
  const [activeCat, setActiveCat] = useState('');

  useEffect(() => {
    Promise.all([
      api.get('/products?sort=featured&limit=8'),
      api.get('/categories'),
      api.get('/banners'),
      api.get('/settings/public'),
    ]).then(([p, c, b, s]) => {
      setProducts(p.data.products || []);
      setCategories(c.data || []);
      setBanners(b.data || []);
      setSettings(s.data || {});
      setLoading(false);
    });
  }, []);

  const loadByCat = (catId: string) => {
    setActiveCat(catId);
    setLoading(true);
    api.get(`/products?category=${catId}&limit=8`).then(r => {
      setProducts(r.data.products || []);
      setLoading(false);
    });
  };

  return (
    <div style={{ paddingTop: 114 }}>

      {/* ── BANNER CAROUSEL ── */}
      {banners.length > 0 && (
        <div style={{ marginBottom: 24, overflow: 'hidden' }}>
          {banners.slice(0, 1).map(banner => (
            <Link key={banner.id} to={banner.link || '/products'}
              className="banner-wrap"
              style={{ height: 'clamp(220px,40vw,480px)', display: 'block' }}>
              <img src={banner.image_path} alt={banner.title_ar} className="banner-img"
                onError={e => { (e.target as HTMLImageElement).src = 'https://images.unsplash.com/photo-1578985545062-69928b1d9587?w=1400&q=80'; }} />
              <div className={`banner-overlay pos-${banner.text_position || 'start'}`}>
                <div className="banner-content">
                  <motion.h2 className="banner-title" initial={{ opacity: 0, y: 20 }} animate={{ opacity: 1, y: 0 }} transition={{ delay: 0.2 }}>
                    {banner.title_ar}
                  </motion.h2>
                  {banner.subtitle_ar && (
                    <motion.p className="banner-sub" initial={{ opacity: 0 }} animate={{ opacity: 1 }} transition={{ delay: 0.35 }}>
                      {banner.subtitle_ar}
                    </motion.p>
                  )}
                  <motion.span className="accent-btn" initial={{ opacity: 0 }} animate={{ opacity: 1 }} transition={{ delay: 0.5 }}
                    style={{ display: 'inline-flex', borderRadius: 8 }}>
                    اضغط هنا 👆
                  </motion.span>
                </div>
              </div>
            </Link>
          ))}
        </div>
      )}

      {/* ── CATEGORY FILTER ── */}
      <div style={{ maxWidth: 1280, margin: '0 auto', padding: '0 16px 16px' }}>
        <div style={{ display: 'flex', gap: 8, overflowX: 'auto', paddingBottom: 4, scrollbarWidth: 'none', WebkitOverflowScrolling: 'touch', alignItems: 'center' }}>
          <button onClick={() => { setActiveCat(''); setLoading(true); api.get('/products?sort=featured&limit=8').then(r => { setProducts(r.data.products || []); setLoading(false); }); }}
            style={{ padding: '8px 18px', borderRadius: 50, border: `1.5px solid ${!activeCat ? 'var(--accent)' : 'var(--border)'}`, background: !activeCat ? 'var(--accent)' : 'var(--glass)', color: !activeCat ? '#fff' : 'var(--text-muted)', cursor: 'pointer', fontFamily: 'Tajawal,sans-serif', fontSize: '0.85rem', fontWeight: !activeCat ? 700 : 500, whiteSpace: 'nowrap', flexShrink: 0, transition: 'all 0.2s' }}>
            🔥 الكل
          </button>
          {categories.map(c => (
            <button key={c.id} onClick={() => loadByCat(String(c.id))}
              style={{ padding: '8px 18px', borderRadius: 50, border: `1.5px solid ${activeCat === String(c.id) ? 'var(--accent)' : 'var(--border)'}`, background: activeCat === String(c.id) ? 'var(--accent)' : 'var(--glass)', color: activeCat === String(c.id) ? '#fff' : 'var(--text-muted)', cursor: 'pointer', fontFamily: 'Tajawal,sans-serif', fontSize: '0.85rem', fontWeight: activeCat === String(c.id) ? 700 : 500, whiteSpace: 'nowrap', flexShrink: 0, transition: 'all 0.2s' }}>
              {c.icon} {c.name_ar}
            </button>
          ))}
        </div>
      </div>

      {/* ── PRODUCTS GRID ── */}
      <div style={{ maxWidth: 1280, margin: '0 auto', padding: '0 16px 24px' }}>
        <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'space-between', marginBottom: 16 }}>
          <h2 style={{ fontFamily: '"El Messiri",serif', fontSize: 'clamp(1.2rem,3vw,1.6rem)', fontWeight: 700, margin: 0 }}>
            {activeCat ? categories.find(c => String(c.id) === activeCat)?.name_ar || 'المنتجات' : 'منتجاتنا المميزة'}
          </h2>
          <Link to="/products" style={{ display: 'flex', alignItems: 'center', gap: 4, color: 'var(--accent)', textDecoration: 'none', fontFamily: 'Tajawal,sans-serif', fontSize: '0.85rem', fontWeight: 600 }}>
            المزيد <ChevronLeft size={16} />
          </Link>
        </div>
        <div className="grid-products">
          {loading ? Array(8).fill(0).map((_, i) => <LoadingSkeleton key={i} />) :
            products.map((p, i) => <ProductCard key={p.id} product={p} index={i} />)}
        </div>
      </div>

      {/* ── MORE BANNERS ── */}
      {banners.length > 1 && (
        <div style={{ maxWidth: 1280, margin: '0 auto', padding: '0 16px 24px', display: 'grid', gridTemplateColumns: 'repeat(auto-fit,minmax(280px,1fr))', gap: 12 }}>
          {banners.slice(1, 3).map(banner => (
            <Link key={banner.id} to={banner.link || '/products'} className="banner-wrap" style={{ height: 200, borderRadius: 16, overflow: 'hidden', display: 'block' }}>
              <img src={banner.image_path} alt={banner.title_ar} className="banner-img"
                onError={e => { (e.target as HTMLImageElement).src = 'https://images.unsplash.com/photo-1606312619070-d48b4c652a52?w=800&q=80'; }} />
              <div className="banner-overlay" style={{ borderRadius: 16 }}>
                <div className="banner-content">
                  <h3 style={{ fontFamily: '"El Messiri",serif', fontSize: 'clamp(1.2rem,3vw,1.8rem)', fontWeight: 700, color: '#fff', margin: 0 }}>{banner.title_ar}</h3>
                </div>
              </div>
            </Link>
          ))}
        </div>
      )}

      {/* ── WHY US ── */}
      <div style={{ background: 'var(--glass)', borderTop: '1px solid var(--border-soft)', borderBottom: '1px solid var(--border-soft)', padding: 'clamp(24px,4vw,48px) 16px', marginBottom: 24 }}>
        <div style={{ maxWidth: 1280, margin: '0 auto', display: 'grid', gridTemplateColumns: 'repeat(auto-fit,minmax(180px,1fr))', gap: 20 }}>
          {[
            { icon: <Truck size={28} />, t: 'توصيل سريع', d: 'لجميع مناطق المملكة' },
            { icon: <Star size={28} />, t: 'جودة مضمونة', d: 'مكونات طبيعية طازجة' },
            { icon: <Shield size={28} />, t: 'دفع آمن', d: 'جميع طرق الدفع متاحة' },
            { icon: <Clock size={28} />, t: 'خدمة 24/7', d: 'نحن دائماً هنا لخدمتك' },
          ].map((item, i) => (
            <motion.div key={i} initial={{ opacity: 0, y: 16 }} whileInView={{ opacity: 1, y: 0 }} transition={{ delay: i * 0.08 }} viewport={{ once: true }}
              style={{ display: 'flex', flexDirection: 'column', alignItems: 'center', textAlign: 'center', gap: 8 }}>
              <div style={{ color: 'var(--accent)' }}>{item.icon}</div>
              <p style={{ fontFamily: '"El Messiri",serif', fontWeight: 700, fontSize: '1rem', margin: 0 }}>{item.t}</p>
              <p style={{ color: 'var(--text-muted)', fontSize: '0.82rem', margin: 0, fontFamily: 'Tajawal,sans-serif' }}>{item.d}</p>
            </motion.div>
          ))}
        </div>
      </div>

    </div>
  );
}
EOF

# ============================================================
# 4. UPDATE THEME STORE + ADMIN THEME
# ============================================================
cat > $CLIENT/store/themeStore.ts << 'EOF'
import { create } from 'zustand';
export type Theme = 'velvet'|'saadeddin'|'midnight'|'rose'|'ocean'|'emerald'|'cream';
interface ThemeStore { theme: Theme; setTheme: (t: Theme) => void; }
const saved = (localStorage.getItem('theme') || 'velvet') as Theme;
document.documentElement.className = saved !== 'velvet' ? `theme-${saved}` : '';
export const useThemeStore = create<ThemeStore>((set) => ({
  theme: saved,
  setTheme: (theme) => {
    document.documentElement.className = theme !== 'velvet' ? `theme-${theme}` : '';
    localStorage.setItem('theme', theme);
    set({ theme });
  }
}));
EOF

# Update admin theme page to include saadeddin
sed -i "s/const THEMES = \[/const THEMES = [\n  {\n    id: 'saadeddin',\n    nameAr: '🟢 Saadeddin Light',\n    desc: 'أبيض نظيف مع أخضر — مستوحى من أشهر متاجر الحلويات السعودية',\n    bg: ['#FAF8F5','#FFFFFF'],\n    accent: '#2D6A4F',\n    text: '#1A1A1A',\n    card: '#FFFFFF',\n  },/" $CLIENT/pages/admin/AdminTheme.tsx 2>/dev/null || true

echo "✅ تم!"
echo ""
echo "شغّل:"
echo "cd /var/www/halawa-store/client && npm run build && cd .. && pm2 restart halawa-api"
