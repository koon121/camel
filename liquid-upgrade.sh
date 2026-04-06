#!/bin/bash
set -e
echo "🌊 Liquid UX/UI System Upgrade..."

BASE="/var/www/halawa-store"
CLIENT="$BASE/client/src"

# ============================================================
# 1. LIQUID CSS SYSTEM
# ============================================================
cat > $CLIENT/index.css << 'CSS'
@tailwind base;
@tailwind components;
@tailwind utilities;

/* ===== FONTS ===== */
@import url('https://fonts.googleapis.com/css2?family=El+Messiri:wght@400;500;600;700&family=Tajawal:wght@300;400;500;700;800;900&display=swap');

/* ===== LIQUID THEME SYSTEM ===== */
:root {
  --bg-deep:     #08040f;
  --bg-mid:      #110820;
  --bg-surface:  #1a0d30;
  --liquid-1:    rgba(139,47,201,0.12);
  --liquid-2:    rgba(139,47,201,0.06);
  --border:      rgba(139,47,201,0.2);
  --border-soft: rgba(139,47,201,0.1);
  --accent:      #9B4DCA;
  --accent-deep: #6B21A8;
  --accent2:     #C9A84C;
  --glow:        rgba(139,47,201,0.35);
  --glow-soft:   rgba(139,47,201,0.15);
  --text:        #F0E8FF;
  --text-muted:  rgba(240,232,255,0.5);
  --text-dim:    rgba(240,232,255,0.3);
  --success:     #10B981;
  --warning:     #F59E0B;
  --danger:      #EF4444;
  --radius-sm:   10px;
  --radius-md:   16px;
  --radius-lg:   24px;
  --radius-xl:   32px;
}

.theme-gold {
  --bg-deep:     #080603;
  --bg-mid:      #120e04;
  --bg-surface:  #1c1508;
  --liquid-1:    rgba(212,175,55,0.1);
  --liquid-2:    rgba(212,175,55,0.05);
  --border:      rgba(212,175,55,0.2);
  --border-soft: rgba(212,175,55,0.08);
  --accent:      #D4AF37;
  --accent-deep: #A07B20;
  --accent2:     #8B1A1A;
  --glow:        rgba(212,175,55,0.35);
  --glow-soft:   rgba(212,175,55,0.12);
  --text:        #FFF8E7;
  --text-muted:  rgba(255,248,231,0.5);
  --text-dim:    rgba(255,248,231,0.25);
}

.theme-turquoise {
  --bg-deep:     #020b14;
  --bg-mid:      #041424;
  --bg-surface:  #071e32;
  --liquid-1:    rgba(0,188,212,0.1);
  --liquid-2:    rgba(0,188,212,0.05);
  --border:      rgba(0,188,212,0.2);
  --border-soft: rgba(0,188,212,0.08);
  --accent:      #00BCD4;
  --accent-deep: #0097A7;
  --accent2:     #1a6b3a;
  --glow:        rgba(0,188,212,0.35);
  --glow-soft:   rgba(0,188,212,0.12);
  --text:        #E8F8FF;
  --text-muted:  rgba(232,248,255,0.5);
  --text-dim:    rgba(232,248,255,0.25);
}

.theme-rose {
  --bg-deep:     #0d0309;
  --bg-mid:      #180512;
  --bg-surface:  #220819;
  --liquid-1:    rgba(233,30,99,0.1);
  --liquid-2:    rgba(233,30,99,0.05);
  --border:      rgba(233,30,99,0.2);
  --border-soft: rgba(233,30,99,0.08);
  --accent:      #E91E63;
  --accent-deep: #C2185B;
  --accent2:     #C9A84C;
  --glow:        rgba(233,30,99,0.35);
  --glow-soft:   rgba(233,30,99,0.12);
  --text:        #FFF0F5;
  --text-muted:  rgba(255,240,245,0.5);
  --text-dim:    rgba(255,240,245,0.25);
}

/* ===== BASE ===== */
*, *::before, *::after { box-sizing: border-box; margin: 0; padding: 0; }
html { direction: rtl; scroll-behavior: smooth; }

body {
  font-family: 'Tajawal', sans-serif;
  background: var(--bg-deep);
  color: var(--text);
  min-height: 100vh;
  overflow-x: hidden;
  line-height: 1.6;
}

h1,h2,h3,h4,.display { font-family: 'El Messiri', serif; }

/* ===== LIQUID BACKGROUND ===== */
body::before {
  content: '';
  position: fixed;
  inset: 0;
  background:
    radial-gradient(ellipse 80% 60% at 20% 10%, var(--glow-soft) 0%, transparent 60%),
    radial-gradient(ellipse 60% 80% at 90% 80%, var(--liquid-1) 0%, transparent 60%),
    radial-gradient(ellipse 40% 40% at 60% 40%, var(--liquid-2) 0%, transparent 60%);
  pointer-events: none;
  z-index: 0;
  transition: all 0.8s ease;
}

/* Grain texture */
body::after {
  content: '';
  position: fixed;
  inset: 0;
  background-image: url("data:image/svg+xml,%3Csvg viewBox='0 0 512 512' xmlns='http://www.w3.org/2000/svg'%3E%3Cfilter id='n'%3E%3CfeTurbulence type='fractalNoise' baseFrequency='0.75' numOctaves='4' stitchTiles='stitch'/%3E%3C/filter%3E%3Crect width='100%25' height='100%25' filter='url(%23n)' opacity='0.03'/%3E%3C/svg%3E");
  pointer-events: none;
  z-index: 0;
  opacity: 0.5;
}

/* ===== LIQUID GLASS CARDS ===== */
.glass {
  background: var(--liquid-1);
  backdrop-filter: blur(24px) saturate(180%);
  -webkit-backdrop-filter: blur(24px) saturate(180%);
  border: 1px solid var(--border);
  border-radius: var(--radius-md);
  position: relative;
  overflow: hidden;
  transition: all 0.4s cubic-bezier(0.23, 1, 0.32, 1);
}

.glass::before {
  content: '';
  position: absolute;
  inset: 0;
  background: linear-gradient(135deg, rgba(255,255,255,0.06) 0%, transparent 50%);
  pointer-events: none;
  border-radius: inherit;
}

.glass:hover {
  border-color: var(--accent);
  box-shadow: 0 0 0 1px var(--border), 0 20px 60px var(--glow-soft), 0 0 100px var(--liquid-2);
  transform: translateY(-4px);
}

/* Legacy support */
.glass-card { @apply glass; }

.glass-sm {
  background: var(--liquid-2);
  backdrop-filter: blur(12px);
  border: 1px solid var(--border-soft);
  border-radius: var(--radius-sm);
}

.glass-surface {
  background: var(--bg-surface);
  border: 1px solid var(--border-soft);
  border-radius: var(--radius-md);
}

/* ===== LIQUID BUTTONS ===== */
.btn-primary {
  display: inline-flex;
  align-items: center;
  gap: 8px;
  padding: 12px 28px;
  border-radius: 50px;
  font-family: 'Tajawal', sans-serif;
  font-weight: 700;
  font-size: 0.95rem;
  border: none;
  cursor: pointer;
  position: relative;
  overflow: hidden;
  transition: all 0.3s cubic-bezier(0.23, 1, 0.32, 1);
  background: linear-gradient(135deg, var(--accent) 0%, var(--accent-deep) 100%);
  color: #fff;
  box-shadow: 0 4px 20px var(--glow-soft), 0 0 0 1px rgba(255,255,255,0.1) inset;
}

.btn-primary::before {
  content: '';
  position: absolute;
  top: 0; left: -100%;
  width: 100%; height: 100%;
  background: linear-gradient(90deg, transparent, rgba(255,255,255,0.15), transparent);
  transition: left 0.5s ease;
}

.btn-primary:hover::before { left: 100%; }
.btn-primary:hover {
  transform: translateY(-2px);
  box-shadow: 0 8px 30px var(--glow), 0 0 0 1px rgba(255,255,255,0.15) inset;
}
.btn-primary:active { transform: translateY(0); }
.btn-primary:disabled { opacity: 0.5; cursor: not-allowed; transform: none; }

/* Legacy */
.accent-btn { @apply btn-primary; }

.btn-outline {
  display: inline-flex;
  align-items: center;
  gap: 8px;
  padding: 11px 24px;
  border-radius: 50px;
  font-family: 'Tajawal', sans-serif;
  font-weight: 600;
  font-size: 0.9rem;
  background: transparent;
  color: var(--text);
  border: 1.5px solid var(--border);
  cursor: pointer;
  transition: all 0.3s ease;
}
.btn-outline:hover { border-color: var(--accent); color: var(--accent); background: var(--liquid-2); }
.outline-btn { @apply btn-outline; }

/* ===== LIQUID INPUTS ===== */
input, textarea, select {
  background: var(--liquid-2) !important;
  border: 1.5px solid var(--border-soft) !important;
  color: var(--text) !important;
  border-radius: var(--radius-sm) !important;
  padding: 11px 16px !important;
  width: 100%;
  font-family: 'Tajawal', sans-serif;
  font-size: 0.9rem;
  transition: all 0.3s ease;
  backdrop-filter: blur(8px);
}
input:focus, textarea:focus, select:focus {
  outline: none !important;
  border-color: var(--accent) !important;
  background: var(--liquid-1) !important;
  box-shadow: 0 0 0 3px var(--glow-soft) !important;
}
input::placeholder, textarea::placeholder { color: var(--text-dim) !important; }
option { background: var(--bg-mid) !important; color: var(--text) !important; }

/* ===== TYPOGRAPHY ===== */
.text-accent    { color: var(--accent); }
.text-muted     { color: var(--text-muted); }
.text-dim       { color: var(--text-dim); }
.glow-text      { text-shadow: 0 0 40px var(--glow); }
.section-title  { font-family: 'El Messiri', serif; font-weight: 700; }

/* ===== LIQUID DIVIDER ===== */
.liquid-divider {
  width: 50px; height: 3px;
  background: linear-gradient(90deg, var(--accent), transparent);
  border-radius: 2px;
  margin: 12px 0 24px;
}
.liquid-divider.center { margin: 12px auto 24px; }

/* ===== BANNER SYSTEM ===== */
.banner-wrap {
  position: relative;
  width: 100%;
  overflow: hidden;
  cursor: pointer;
}
.banner-wrap img {
  width: 100%;
  height: 100%;
  object-fit: cover;
  transition: transform 0.8s cubic-bezier(0.23, 1, 0.32, 1);
}
.banner-wrap:hover img { transform: scale(1.06); }

.banner-overlay {
  position: absolute;
  inset: 0;
  display: flex;
  align-items: center;
  padding: 0 8%;
}
.banner-overlay::before {
  content: '';
  position: absolute;
  inset: 0;
  background: linear-gradient(90deg, rgba(0,0,0,0.65) 0%, transparent 60%);
}
.banner-overlay.end::before {
  background: linear-gradient(270deg, rgba(0,0,0,0.65) 0%, transparent 60%);
}
.banner-overlay.center::before {
  background: radial-gradient(ellipse at center, rgba(0,0,0,0.6) 0%, transparent 70%);
}
.banner-content { position: relative; z-index: 1; max-width: 500px; }
.banner-title {
  font-family: 'El Messiri', serif;
  font-size: clamp(2rem, 5vw, 4rem);
  font-weight: 700;
  line-height: 1.2;
  color: #fff;
  text-shadow: 0 2px 30px rgba(0,0,0,0.5);
}
.banner-sub {
  font-size: clamp(0.85rem, 2vw, 1.1rem);
  color: rgba(255,255,255,0.8);
  margin-top: 8px;
  line-height: 1.5;
}

/* ===== PRODUCT CARD ===== */
.product-card {
  @apply glass;
  overflow: hidden;
  cursor: pointer;
}
.product-card .product-img {
  position: relative;
  height: 200px;
  overflow: hidden;
}
.product-card .product-img img {
  width: 100%;
  height: 100%;
  object-fit: cover;
  transition: transform 0.6s cubic-bezier(0.23, 1, 0.32, 1);
}
.product-card:hover .product-img img { transform: scale(1.1); }

/* ===== BADGE ===== */
.badge {
  display: inline-block;
  padding: 3px 10px;
  border-radius: 20px;
  font-size: 0.7rem;
  font-weight: 700;
  letter-spacing: 0.5px;
}
.badge-gold   { background: linear-gradient(135deg, #D4AF37, #A07B20); color: #fff; }
.badge-new    { background: linear-gradient(135deg, #00BCD4, #0097A7); color: #fff; }
.badge-hot    { background: linear-gradient(135deg, #E91E63, #C2185B); color: #fff; }
.badge-sold   { background: linear-gradient(135deg, #666, #444); color: #fff; }

/* ===== SCROLLBAR ===== */
::-webkit-scrollbar { width: 5px; height: 5px; }
::-webkit-scrollbar-track { background: var(--bg-deep); }
::-webkit-scrollbar-thumb { background: var(--accent); border-radius: 3px; }
::-webkit-scrollbar-thumb:hover { background: var(--accent-deep); }

/* ===== NAVBAR ===== */
.navbar {
  position: fixed;
  top: 0;
  width: 100%;
  z-index: 100;
  transition: all 0.4s ease;
}
.navbar.scrolled {
  background: rgba(var(--bg-mid), 0.85);
  backdrop-filter: blur(20px);
  border-bottom: 1px solid var(--border-soft);
}

/* ===== ADMIN SIDEBAR ===== */
.admin-layout { display: flex; min-height: 100vh; }
.admin-sidebar {
  width: 240px;
  min-height: 100vh;
  position: fixed;
  right: 0;
  top: 0;
  bottom: 0;
  z-index: 50;
  background: var(--bg-mid);
  border-left: 1px solid var(--border-soft);
  display: flex;
  flex-direction: column;
  padding: 24px 16px;
  transition: all 0.3s ease;
}
.admin-main { flex: 1; margin-right: 240px; padding: 32px; min-height: 100vh; }

.sidebar-link {
  display: flex;
  align-items: center;
  gap: 10px;
  padding: 10px 14px;
  border-radius: var(--radius-sm);
  font-weight: 500;
  font-size: 0.875rem;
  color: var(--text-muted);
  text-decoration: none;
  transition: all 0.2s ease;
  margin-bottom: 2px;
  position: relative;
}
.sidebar-link:hover { background: var(--liquid-1); color: var(--text); }
.sidebar-link.active {
  background: linear-gradient(135deg, var(--accent), var(--accent-deep));
  color: #fff;
  font-weight: 700;
  box-shadow: 0 4px 15px var(--glow-soft);
}
.sidebar-link .badge-count {
  margin-right: auto;
  background: var(--accent);
  color: #fff;
  font-size: 0.65rem;
  font-weight: 800;
  padding: 2px 6px;
  border-radius: 10px;
  min-width: 18px;
  text-align: center;
}

/* ===== STAT CARD ===== */
.stat-card {
  @apply glass;
  padding: 20px;
  display: flex;
  flex-direction: column;
  gap: 8px;
  text-decoration: none;
  color: var(--text);
}
.stat-card:hover { text-decoration: none; color: var(--text); }
.stat-num { font-size: 2rem; font-weight: 900; font-family: 'El Messiri', serif; }
.stat-label { font-size: 0.8rem; color: var(--text-muted); }

/* ===== TABLE ===== */
.liquid-table { width: 100%; border-collapse: collapse; font-size: 0.875rem; }
.liquid-table th {
  padding: 12px 16px;
  text-align: right;
  color: var(--text-muted);
  font-weight: 600;
  font-size: 0.8rem;
  border-bottom: 1px solid var(--border-soft);
  background: var(--liquid-2);
}
.liquid-table td {
  padding: 14px 16px;
  border-bottom: 1px solid var(--border-soft);
  vertical-align: middle;
}
.liquid-table tr:hover td { background: var(--liquid-2); }
.liquid-table tr:last-child td { border-bottom: none; }

/* ===== STATUS PILLS ===== */
.status-pill {
  display: inline-flex;
  align-items: center;
  gap: 5px;
  padding: 4px 10px;
  border-radius: 20px;
  font-size: 0.72rem;
  font-weight: 700;
}
.status-new      { background: rgba(0,188,212,0.2);  color: #00BCD4; border: 1px solid rgba(0,188,212,0.3); }
.status-process  { background: rgba(245,158,11,0.2); color: #F59E0B; border: 1px solid rgba(245,158,11,0.3); }
.status-done     { background: rgba(16,185,129,0.2); color: #10B981; border: 1px solid rgba(16,185,129,0.3); }
.status-cancel   { background: rgba(239,68,68,0.2);  color: #EF4444; border: 1px solid rgba(239,68,68,0.3); }

/* ===== TOAST ===== */
.liquid-toast {
  font-family: 'Tajawal', sans-serif !important;
  background: var(--bg-surface) !important;
  color: var(--text) !important;
  border: 1px solid var(--border) !important;
  backdrop-filter: blur(20px) !important;
  box-shadow: 0 8px 32px var(--glow-soft) !important;
  border-radius: var(--radius-sm) !important;
  direction: rtl !important;
}

/* ===== PAGE TRANSITIONS ===== */
.page-enter { animation: pageIn 0.4s cubic-bezier(0.23, 1, 0.32, 1) forwards; }
@keyframes pageIn {
  from { opacity: 0; transform: translateY(16px); }
  to   { opacity: 1; transform: translateY(0); }
}

/* ===== FLOATING ACTION ===== */
.fab-whatsapp {
  position: fixed;
  bottom: 24px;
  left: 24px;
  z-index: 99;
  width: 56px;
  height: 56px;
  border-radius: 50%;
  background: #25D366;
  display: flex;
  align-items: center;
  justify-content: center;
  box-shadow: 0 4px 24px rgba(37,211,102,0.45);
  transition: all 0.3s cubic-bezier(0.23, 1, 0.32, 1);
  cursor: pointer;
  text-decoration: none;
}
.fab-whatsapp:hover {
  transform: scale(1.12) translateY(-3px);
  box-shadow: 0 8px 32px rgba(37,211,102,0.6);
}

/* ===== MODAL ===== */
.modal-overlay {
  position: fixed;
  inset: 0;
  background: rgba(0,0,0,0.7);
  backdrop-filter: blur(8px);
  z-index: 200;
  display: flex;
  align-items: center;
  justify-content: center;
  padding: 16px;
}
.modal-box {
  @apply glass;
  width: 100%;
  max-width: 520px;
  max-height: 90vh;
  overflow-y: auto;
  padding: 28px;
  animation: modalIn 0.3s cubic-bezier(0.23, 1, 0.32, 1);
}
@keyframes modalIn {
  from { opacity: 0; transform: scale(0.92) translateY(20px); }
  to   { opacity: 1; transform: scale(1) translateY(0); }
}

/* ===== SKELETON ===== */
.skeleton {
  background: linear-gradient(90deg, var(--liquid-1) 0%, var(--liquid-2) 50%, var(--liquid-1) 100%);
  background-size: 200% 100%;
  animation: shimmer 1.5s infinite;
  border-radius: var(--radius-sm);
}
@keyframes shimmer {
  0% { background-position: 200% 0; }
  100% { background-position: -200% 0; }
}

/* ===== SEARCH ===== */
.search-wrap { position: relative; }
.search-wrap input { padding-right: 44px !important; }
.search-icon { position: absolute; right: 14px; top: 50%; transform: translateY(-50%); color: var(--text-dim); pointer-events: none; }

/* ===== RESPONSIVE ===== */
@media (max-width: 768px) {
  .admin-sidebar { transform: translateX(100%); }
  .admin-sidebar.open { transform: translateX(0); }
  .admin-main { margin-right: 0; padding: 16px; }
}

/* ===== CUSTOM CURSOR ===== */
@media (hover: hover) {
  * { cursor: none !important; }
  .custom-cursor {
    width: 20px; height: 20px;
    border: 2px solid var(--accent);
    border-radius: 50%;
    position: fixed;
    pointer-events: none;
    z-index: 9999;
    transition: transform 0.15s ease, width 0.3s ease, height 0.3s ease, border-color 0.3s ease;
    mix-blend-mode: difference;
  }
  .custom-cursor-dot {
    width: 6px; height: 6px;
    background: var(--accent);
    border-radius: 50%;
    position: fixed;
    pointer-events: none;
    z-index: 9999;
    transition: transform 0.05s ease;
  }
}
CSS

# ============================================================
# 2. UPDATED NAVBAR
# ============================================================
cat > $CLIENT/components/Navbar.tsx << 'EOF'
import { useState, useEffect } from 'react';
import { Link, useLocation } from 'react-router-dom';
import { ShoppingCart, Menu, X } from 'lucide-react';
import { motion, AnimatePresence } from 'framer-motion';
import { useCartStore } from '../store/cartStore';
import api from '../lib/api';

export default function Navbar() {
  const [open, setOpen] = useState(false);
  const [scrolled, setScrolled] = useState(false);
  const [settings, setSettings] = useState<any>({});
  const items = useCartStore(s => s.items);
  const location = useLocation();
  const cartCount = items.reduce((s, i) => s + i.qty, 0);

  useEffect(() => {
    api.get('/settings/public').then(r => setSettings(r.data));
    const fn = () => setScrolled(window.scrollY > 30);
    window.addEventListener('scroll', fn);
    return () => window.removeEventListener('scroll', fn);
  }, []);

  useEffect(() => { setOpen(false); }, [location]);

  const links = [
    { to: '/', label: 'الرئيسية' },
    { to: '/products', label: 'المنتجات' },
    { to: '/about', label: 'من نحن' },
    { to: '/contact', label: 'تواصل معنا' },
  ];

  return (
    <nav className={`navbar ${scrolled ? 'scrolled' : ''}`}>
      <div className="max-w-7xl mx-auto px-5 py-4 flex items-center justify-between relative z-10">
        <Link to="/" className="display text-xl font-bold text-accent flex items-center gap-2">
          🍰 {settings.store_name_ar || 'حلويات الأصيل'}
        </Link>

        {/* Desktop Links */}
        <div className="hidden md:flex items-center gap-7">
          {links.map(l => (
            <Link key={l.to} to={l.to}
              className={`text-sm font-medium transition-all duration-300 hover:text-accent relative group ${location.pathname === l.to ? 'text-accent' : ''}`}
              style={{ color: location.pathname === l.to ? 'var(--accent)' : 'var(--text-muted)' }}>
              {l.label}
              <span className="absolute -bottom-1 left-0 right-0 h-0.5 rounded-full transition-all duration-300"
                style={{ background: 'var(--accent)', width: location.pathname === l.to ? '100%' : '0%' }} />
            </Link>
          ))}
        </div>

        <div className="flex items-center gap-3">
          <Link to="/cart" className="relative p-2 rounded-xl transition-all hover:bg-white/10">
            <ShoppingCart className="w-5 h-5" style={{ color: 'var(--accent)' }} />
            <AnimatePresence>
              {cartCount > 0 && (
                <motion.span key={cartCount}
                  initial={{ scale: 0 }} animate={{ scale: 1 }} exit={{ scale: 0 }}
                  className="absolute -top-1 -left-1 w-5 h-5 rounded-full text-xs flex items-center justify-center font-black text-white"
                  style={{ background: 'var(--accent)' }}>
                  {cartCount}
                </motion.span>
              )}
            </AnimatePresence>
          </Link>
          <button onClick={() => setOpen(!open)} className="md:hidden p-2 rounded-xl hover:bg-white/10 transition-all">
            {open ? <X className="w-5 h-5" /> : <Menu className="w-5 h-5" />}
          </button>
        </div>
      </div>

      {/* Mobile Menu */}
      <AnimatePresence>
        {open && (
          <motion.div initial={{ opacity: 0, height: 0 }} animate={{ opacity: 1, height: 'auto' }}
            exit={{ opacity: 0, height: 0 }} className="md:hidden overflow-hidden"
            style={{ background: 'var(--bg-mid)', borderTop: '1px solid var(--border-soft)' }}>
            {links.map(l => (
              <Link key={l.to} to={l.to}
                className="block px-5 py-3.5 text-sm font-medium border-b transition-all hover:text-accent"
                style={{ borderColor: 'var(--border-soft)', color: location.pathname === l.to ? 'var(--accent)' : 'var(--text-muted)' }}>
                {l.label}
              </Link>
            ))}
          </motion.div>
        )}
      </AnimatePresence>
    </nav>
  );
}
EOF

# ============================================================
# 3. PRODUCT CARD — Liquid
# ============================================================
cat > $CLIENT/components/ProductCard.tsx << 'EOF'
import { Link } from 'react-router-dom';
import { ShoppingCart, Heart } from 'lucide-react';
import { motion } from 'framer-motion';
import { useCartStore } from '../store/cartStore';
import toast from 'react-hot-toast';

interface Props {
  product: any;
  index?: number;
}

export default function ProductCard({ product, index = 0 }: Props) {
  const addItem = useCartStore(s => s.addItem);

  const badgeClass: any = { 'مميز': 'badge-gold', 'جديد': 'badge-new', 'نفاد': 'badge-sold' };

  const handleAdd = (e: React.MouseEvent) => {
    e.preventDefault();
    if (!product.in_stock) return;
    addItem({ id: product.id, name_ar: product.name_ar, price: product.price, image_path: product.image_path });
    toast.success(`تمت إضافة ${product.name_ar} 🛒`, { className: 'liquid-toast' });
  };

  return (
    <motion.div
      initial={{ opacity: 0, y: 20 }}
      whileInView={{ opacity: 1, y: 0 }}
      transition={{ delay: index * 0.06, duration: 0.5, ease: [0.23, 1, 0.32, 1] }}
      viewport={{ once: true }}>
      <Link to={`/products/${product.id}`} className="product-card block">
        <div className="product-img">
          <img src={product.image_path} alt={product.name_ar}
            onError={e => { (e.target as HTMLImageElement).src = `https://picsum.photos/seed/${product.id}/400/400`; }} />

          {/* Overlay on hover */}
          <div className="absolute inset-0 flex items-end justify-between p-3 opacity-0 hover:opacity-100 transition-opacity"
            style={{ background: 'linear-gradient(transparent, rgba(0,0,0,0.6))' }}>
            <button onClick={handleAdd}
              className="btn-primary text-xs py-2 px-3 gap-1"
              disabled={!product.in_stock}>
              <ShoppingCart className="w-3.5 h-3.5" />
              {product.in_stock ? 'أضف للسلة' : 'نفد'}
            </button>
          </div>

          {/* Badge */}
          {product.badge && (
            <span className={`badge ${badgeClass[product.badge] || 'badge-gold'} absolute top-3 right-3`}>
              {product.badge}
            </span>
          )}

          {/* Out of stock */}
          {!product.in_stock && (
            <div className="absolute inset-0 flex items-center justify-center"
              style={{ background: 'rgba(0,0,0,0.55)' }}>
              <span className="font-bold text-red-400">نفد المخزون</span>
            </div>
          )}
        </div>

        <div className="p-4">
          <p className="text-xs mb-1" style={{ color: 'var(--text-dim)' }}>{product.category_name || ''}</p>
          <h3 className="font-bold text-sm mb-3 line-clamp-1">{product.name_ar}</h3>
          <div className="flex items-center justify-between">
            <span className="font-black text-lg text-accent">{product.price} <span className="text-xs">﷼</span></span>
            <button onClick={handleAdd} disabled={!product.in_stock}
              className="w-9 h-9 rounded-xl flex items-center justify-center transition-all hover:scale-110 active:scale-95 disabled:opacity-40"
              style={{ background: 'var(--accent)' }}>
              <ShoppingCart className="w-4 h-4 text-white" />
            </button>
          </div>
        </div>
      </Link>
    </motion.div>
  );
}
EOF

# ============================================================
# 4. LOADING SKELETON
# ============================================================
cat > $CLIENT/components/LoadingSkeleton.tsx << 'EOF'
export default function LoadingSkeleton() {
  return (
    <div className="glass overflow-hidden">
      <div className="skeleton h-48" />
      <div className="p-4 space-y-3">
        <div className="skeleton h-3 w-1/3 rounded" />
        <div className="skeleton h-4 w-3/4 rounded" />
        <div className="flex justify-between items-center">
          <div className="skeleton h-6 w-1/3 rounded" />
          <div className="skeleton w-9 h-9 rounded-xl" />
        </div>
      </div>
    </div>
  );
}
EOF

# ============================================================
# 5. WHATSAPP BUTTON
# ============================================================
cat > $CLIENT/components/WhatsAppButton.tsx << 'EOF'
import { useEffect, useState } from 'react';
import { motion } from 'framer-motion';
import api from '../lib/api';

export default function WhatsAppButton() {
  const [wa, setWa] = useState('');
  useEffect(() => { api.get('/settings/public').then(r => setWa(r.data.whatsapp || '')); }, []);
  if (!wa) return null;

  return (
    <motion.a href={`https://wa.me/${wa}`} target="_blank" rel="noreferrer"
      className="fab-whatsapp" title="تواصل عبر واتساب"
      initial={{ scale: 0, opacity: 0 }}
      animate={{ scale: 1, opacity: 1 }}
      transition={{ delay: 1, type: 'spring', stiffness: 200 }}>
      <svg viewBox="0 0 24 24" className="w-7 h-7 fill-white">
        <path d="M17.472 14.382c-.297-.149-1.758-.867-2.03-.967-.273-.099-.471-.148-.67.15-.197.297-.767.966-.94 1.164-.173.199-.347.223-.644.075-.297-.15-1.255-.463-2.39-1.475-.883-.788-1.48-1.761-1.653-2.059-.173-.297-.018-.458.13-.606.134-.133.298-.347.446-.52.149-.174.198-.298.298-.497.099-.198.05-.371-.025-.52-.075-.149-.669-1.612-.916-2.207-.242-.579-.487-.5-.669-.51-.173-.008-.371-.01-.57-.01-.198 0-.52.074-.792.372-.272.297-1.04 1.016-1.04 2.479 0 1.462 1.065 2.875 1.213 3.074.149.198 2.096 3.2 5.077 4.487.709.306 1.262.489 1.694.625.712.227 1.36.195 1.871.118.571-.085 1.758-.719 2.006-1.413.248-.694.248-1.289.173-1.413-.074-.124-.272-.198-.57-.347m-5.421 7.403h-.004a9.87 9.87 0 01-5.031-1.378l-.361-.214-3.741.982.998-3.648-.235-.374a9.86 9.86 0 01-1.51-5.26c.001-5.45 4.436-9.884 9.888-9.884 2.64 0 5.122 1.03 6.988 2.898a9.825 9.825 0 012.893 6.994c-.003 5.45-4.437 9.884-9.885 9.884m8.413-18.297A11.815 11.815 0 0012.05 0C5.495 0 .16 5.335.157 11.892c0 2.096.547 4.142 1.588 5.945L.057 24l6.305-1.654a11.882 11.882 0 005.683 1.448h.005c6.554 0 11.89-5.335 11.893-11.893a11.821 11.821 0 00-3.48-8.413z"/>
      </svg>
    </motion.a>
  );
}
EOF

# ============================================================
# 6. FOOTER
# ============================================================
cat > $CLIENT/components/Footer.tsx << 'EOF'
import { Link } from 'react-router-dom';
import { Phone, MapPin, Clock, Instagram } from 'lucide-react';
import { useEffect, useState } from 'react';
import api from '../lib/api';

export default function Footer() {
  const [s, setS] = useState<any>({});
  useEffect(() => { api.get('/settings/public').then(r => setS(r.data)); }, []);

  return (
    <footer style={{ background: 'var(--bg-mid)', borderTop: '1px solid var(--border-soft)' }}>
      <div className="max-w-7xl mx-auto px-5 py-14 grid grid-cols-1 md:grid-cols-4 gap-8">
        <div className="md:col-span-2">
          <h3 className="display text-2xl font-bold text-accent mb-2">🍰 {s.store_name_ar}</h3>
          <p className="text-sm leading-relaxed mb-5" style={{ color: 'var(--text-muted)' }}>{s.tagline_ar}</p>
          <div className="flex gap-3">
            {s.whatsapp && (
              <a href={`https://wa.me/${s.whatsapp}`} target="_blank" rel="noreferrer"
                className="w-10 h-10 rounded-xl flex items-center justify-center glass-sm hover:border-accent transition-all text-sm font-bold text-accent">
                W
              </a>
            )}
            {s.instagram && (
              <a href={`https://instagram.com/${s.instagram}`} target="_blank" rel="noreferrer"
                className="w-10 h-10 rounded-xl flex items-center justify-center glass-sm hover:border-accent transition-all">
                <Instagram className="w-4 h-4 text-accent" />
              </a>
            )}
            {s.snapchat && (
              <a href={`https://snapchat.com/add/${s.snapchat}`} target="_blank" rel="noreferrer"
                className="w-10 h-10 rounded-xl flex items-center justify-center glass-sm hover:border-accent transition-all text-accent font-black text-xs">
                SC
              </a>
            )}
          </div>
        </div>

        <div>
          <h4 className="font-bold mb-4 text-sm">روابط سريعة</h4>
          <div className="space-y-2.5">
            {[['/', 'الرئيسية'], ['/products', 'المنتجات'], ['/about', 'من نحن'], ['/contact', 'اتصل بنا']].map(([to, label]) => (
              <Link key={to} to={to}
                className="block text-sm transition-all hover:text-accent"
                style={{ color: 'var(--text-muted)' }}>
                {label}
              </Link>
            ))}
          </div>
        </div>

        <div>
          <h4 className="font-bold mb-4 text-sm">تواصل معنا</h4>
          <div className="space-y-3">
            {s.phone && <div className="flex items-center gap-2 text-sm" style={{ color: 'var(--text-muted)' }}><Phone className="w-3.5 h-3.5 text-accent flex-shrink-0" />{s.phone}</div>}
            {s.address && <div className="flex items-start gap-2 text-sm" style={{ color: 'var(--text-muted)' }}><MapPin className="w-3.5 h-3.5 text-accent flex-shrink-0 mt-0.5" />{s.address}</div>}
            {s.working_hours && <div className="flex items-start gap-2 text-sm" style={{ color: 'var(--text-muted)' }}><Clock className="w-3.5 h-3.5 text-accent flex-shrink-0 mt-0.5" />{s.working_hours}</div>}
          </div>
        </div>
      </div>
      <div className="border-t py-5 text-center text-xs" style={{ borderColor: 'var(--border-soft)', color: 'var(--text-dim)' }}>
        © {new Date().getFullYear()} {s.store_name_ar} — جميع الحقوق محفوظة
      </div>
    </footer>
  );
}
EOF

# ============================================================
# 7. ADMIN SIDEBAR — Liquid
# ============================================================
cat > $CLIENT/pages/admin/AdminSidebar.tsx << 'EOF'
import { NavLink, useNavigate } from 'react-router-dom';
import { LayoutDashboard, Package, FolderOpen, Settings, Palette, MessageSquare, ShoppingBag, LogOut, ExternalLink, Image, ChevronRight } from 'lucide-react';
import { useEffect, useState } from 'react';
import api from '../../lib/api';

const links = [
  { to: '/admin/dashboard',   icon: <LayoutDashboard className="w-4 h-4"/>, label: 'الرئيسية' },
  { to: '/admin/products',    icon: <Package className="w-4 h-4"/>,         label: 'المنتجات' },
  { to: '/admin/categories',  icon: <FolderOpen className="w-4 h-4"/>,      label: 'الفئات' },
  { to: '/admin/banners',     icon: <Image className="w-4 h-4"/>,           label: 'البنرات' },
  { to: '/admin/orders',      icon: <ShoppingBag className="w-4 h-4"/>,     label: 'الطلبات', badge: 'orders' },
  { to: '/admin/messages',    icon: <MessageSquare className="w-4 h-4"/>,   label: 'الرسائل', badge: 'messages' },
  { to: '/admin/theme',       icon: <Palette className="w-4 h-4"/>,         label: 'الثيم' },
  { to: '/admin/settings',    icon: <Settings className="w-4 h-4"/>,        label: 'الإعدادات' },
];

export default function AdminSidebar() {
  const navigate = useNavigate();
  const [stats, setStats] = useState<any>({});
  const logout = () => { localStorage.removeItem('admin_token'); localStorage.removeItem('admin_username'); navigate('/admin/login'); };

  useEffect(() => { api.get('/admin/stats').then(r => setStats(r.data)).catch(() => {}); }, []);

  const getBadge = (key: string) => {
    if (key === 'messages') return stats.messagesCount > 0 ? stats.messagesCount : null;
    if (key === 'orders') return stats.ordersCount > 0 ? stats.ordersCount : null;
    return null;
  };

  return (
    <aside className="admin-sidebar">
      <div className="mb-8">
        <div className="display text-base font-bold text-accent mb-0.5">⚙️ لوحة التحكم</div>
        <p className="text-xs" style={{ color: 'var(--text-dim)' }}>حلويات الأصيل</p>
      </div>

      <nav className="flex-1 space-y-0.5">
        {links.map(l => {
          const badge = l.badge ? getBadge(l.badge) : null;
          return (
            <NavLink key={l.to} to={l.to}
              className={({ isActive }) => `sidebar-link ${isActive ? 'active' : ''}`}>
              {l.icon}
              <span className="flex-1">{l.label}</span>
              {badge && <span className="badge-count">{badge}</span>}
            </NavLink>
          );
        })}
      </nav>

      <div className="pt-4 border-t space-y-0.5" style={{ borderColor: 'var(--border-soft)' }}>
        <a href="/" target="_blank" className="sidebar-link">
          <ExternalLink className="w-4 h-4"/>
          <span>زيارة المتجر</span>
        </a>
        <button onClick={logout} className="sidebar-link w-full" style={{ color: 'var(--danger)' }}>
          <LogOut className="w-4 h-4"/>
          <span>تسجيل خروج</span>
        </button>
      </div>
    </aside>
  );
}
EOF

# ============================================================
# 8. MAIN.TSX — Custom cursor + Toaster
# ============================================================
cat > $CLIENT/main.tsx << 'EOF'
import React, { useEffect, useState } from 'react';
import ReactDOM from 'react-dom/client';
import { BrowserRouter } from 'react-router-dom';
import { Toaster } from 'react-hot-toast';
import App from './App';
import './index.css';

function CustomCursor() {
  const [pos, setPos] = useState({ x: 0, y: 0 });
  const [dot, setDot] = useState({ x: 0, y: 0 });

  useEffect(() => {
    const onMove = (e: MouseEvent) => {
      setDot({ x: e.clientX, y: e.clientY });
      setTimeout(() => setPos({ x: e.clientX, y: e.clientY }), 80);
    };
    window.addEventListener('mousemove', onMove);
    return () => window.removeEventListener('mousemove', onMove);
  }, []);

  return (
    <>
      <div className="custom-cursor" style={{ left: pos.x - 10, top: pos.y - 10, position: 'fixed' }} />
      <div className="custom-cursor-dot" style={{ left: dot.x - 3, top: dot.y - 3, position: 'fixed' }} />
    </>
  );
}

ReactDOM.createRoot(document.getElementById('root')!).render(
  <React.StrictMode>
    <BrowserRouter>
      <CustomCursor />
      <App />
      <Toaster position="bottom-center" toastOptions={{
        className: 'liquid-toast',
        duration: 3000,
        style: { direction: 'rtl', fontFamily: 'Tajawal, sans-serif' }
      }} />
    </BrowserRouter>
  </React.StrictMode>
);
EOF

echo ""
echo "✅ Liquid UX/UI System تم تثبيته!"
echo ""
echo "شغّل الآن:"
echo "cd /var/www/halawa-store/client && npm run build && pm2 restart halawa-api"
