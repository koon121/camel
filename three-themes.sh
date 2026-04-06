#!/bin/bash
set -e
echo "🎨 3 Themes + Bottom Nav..."

BASE="/var/www/halawa-store"
CLIENT="$BASE/client/src"

# ============================================================
# 1. COMPLETE CSS — 3 Themes + Bottom Nav
# ============================================================
cat > $CLIENT/index.css << 'CSS'
@tailwind base;
@tailwind components;
@tailwind utilities;

@import url('https://fonts.googleapis.com/css2?family=Cormorant+Garamond:ital,wght@0,300;0,400;1,300&family=El+Messiri:wght@400;500;600;700&family=Tajawal:wght@300;400;500;700;800&display=swap');

/* ============================================================
   THEME 1: VELVET DARK (default)
   ============================================================ */
:root {
  --bg:          #080308;
  --bg-mid:      #120810;
  --bg-surface:  #1c1018;
  --glass:       rgba(201,168,76,0.08);
  --glass2:      rgba(201,168,76,0.04);
  --border:      rgba(201,168,76,0.2);
  --border-soft: rgba(201,168,76,0.08);
  --accent:      #C9A84C;
  --accent-deep: #A07B20;
  --accent2:     #8B1A2E;
  --glow:        rgba(201,168,76,0.35);
  --glow-soft:   rgba(201,168,76,0.12);
  --text:        #FFF8F0;
  --text-muted:  rgba(255,248,240,0.55);
  --text-dim:    rgba(255,248,240,0.28);
}

/* ============================================================
   THEME 2: GLASS (زجاجي شفاف)
   ============================================================ */
.theme-glass {
  --bg:          #0f1923;
  --bg-mid:      #162433;
  --bg-surface:  #1e3347;
  --glass:       rgba(255,255,255,0.08);
  --glass2:      rgba(255,255,255,0.04);
  --border:      rgba(255,255,255,0.15);
  --border-soft: rgba(255,255,255,0.07);
  --accent:      #64B5F6;
  --accent-deep: #1565C0;
  --accent2:     #C9A84C;
  --glow:        rgba(100,181,246,0.35);
  --glow-soft:   rgba(100,181,246,0.12);
  --text:        #FFFFFF;
  --text-muted:  rgba(255,255,255,0.6);
  --text-dim:    rgba(255,255,255,0.3);
}

/* ============================================================
   THEME 3: CREAM (كريمي فاتح)
   ============================================================ */
.theme-cream {
  --bg:          #F5F0E8;
  --bg-mid:      #FFFFFF;
  --bg-surface:  #FFFFFF;
  --glass:       rgba(255,255,255,0.95);
  --glass2:      rgba(245,240,232,0.9);
  --border:      rgba(0,0,0,0.08);
  --border-soft: rgba(0,0,0,0.04);
  --accent:      #1A1A1A;
  --accent-deep: #000000;
  --accent2:     #C9A84C;
  --glow:        rgba(0,0,0,0.1);
  --glow-soft:   rgba(0,0,0,0.05);
  --text:        #1A1A1A;
  --text-muted:  rgba(26,26,26,0.55);
  --text-dim:    rgba(26,26,26,0.3);
}

/* ============================================================
   BASE
   ============================================================ */
*,*::before,*::after { box-sizing: border-box; margin: 0; padding: 0; }
html { direction: rtl; scroll-behavior: smooth; -webkit-text-size-adjust: 100%; }

body {
  font-family: 'Tajawal', sans-serif;
  background: var(--bg);
  color: var(--text);
  min-height: 100vh;
  overflow-x: hidden;
  -webkit-font-smoothing: antialiased;
  transition: background 0.5s ease, color 0.3s ease;
  padding-bottom: 70px; /* space for bottom nav */
}

/* Grain for dark themes */
body::after {
  content: '';
  position: fixed;
  inset: 0;
  background-image: url("data:image/svg+xml,%3Csvg viewBox='0 0 512 512' xmlns='http://www.w3.org/2000/svg'%3E%3Cfilter id='n'%3E%3CfeTurbulence type='fractalNoise' baseFrequency='0.8' numOctaves='4' stitchTiles='stitch'/%3E%3C/filter%3E%3Crect width='100%25' height='100%25' filter='url(%23n)' opacity='0.025'/%3E%3C/svg%3E");
  pointer-events: none;
  z-index: 0;
  opacity: 0.4;
}
.theme-cream body::after { display: none; }

/* Glass theme background */
.theme-glass body {
  background: linear-gradient(135deg, #0f1923 0%, #162433 50%, #0a1520 100%);
}

h1,h2,h3,h4,.display { font-family: 'El Messiri', serif; }

/* ============================================================
   GLASS CARDS
   ============================================================ */
.glass-card, .glass {
  background: var(--glass);
  backdrop-filter: blur(24px) saturate(180%);
  -webkit-backdrop-filter: blur(24px) saturate(180%);
  border: 1px solid var(--border);
  border-radius: 18px;
  position: relative;
  transition: all 0.35s cubic-bezier(0.23,1,0.32,1);
}
.glass-card:hover, .glass:hover {
  border-color: var(--accent);
  box-shadow: 0 16px 48px var(--glow-soft);
  transform: translateY(-3px);
}
.glass-card::before, .glass::before {
  content: '';
  position: absolute;
  inset: 0;
  border-radius: inherit;
  background: linear-gradient(135deg, rgba(255,255,255,0.06) 0%, transparent 60%);
  pointer-events: none;
}

/* Cream overrides */
.theme-cream .glass-card,
.theme-cream .glass {
  background: #FFFFFF;
  border: 1px solid rgba(0,0,0,0.07);
  box-shadow: 0 2px 16px rgba(0,0,0,0.06);
}
.theme-cream .glass-card:hover,
.theme-cream .glass:hover {
  box-shadow: 0 8px 32px rgba(0,0,0,0.1);
  border-color: rgba(0,0,0,0.15);
}
.theme-cream .glass-card::before,
.theme-cream .glass::before { display: none; }

/* Glass theme extra blur */
.theme-glass .glass-card,
.theme-glass .glass {
  background: rgba(255,255,255,0.07);
  border: 1px solid rgba(255,255,255,0.15);
  box-shadow: 0 8px 32px rgba(0,0,0,0.3), inset 0 1px 0 rgba(255,255,255,0.1);
}
.theme-glass .glass-card:hover,
.theme-glass .glass:hover {
  background: rgba(255,255,255,0.12);
  border-color: rgba(100,181,246,0.5);
  box-shadow: 0 16px 48px rgba(100,181,246,0.2);
}

/* ============================================================
   BUTTONS
   ============================================================ */
.accent-btn, .btn-primary {
  display: inline-flex;
  align-items: center;
  justify-content: center;
  gap: 8px;
  padding: 12px 28px;
  border-radius: 50px;
  font-family: 'Tajawal', sans-serif;
  font-weight: 700;
  font-size: 0.9rem;
  border: none;
  cursor: pointer;
  background: var(--accent);
  color: #fff;
  transition: all 0.3s ease;
  text-decoration: none;
  white-space: nowrap;
}
.accent-btn:hover, .btn-primary:hover {
  filter: brightness(1.1);
  transform: translateY(-2px);
  box-shadow: 0 8px 24px var(--glow-soft);
}
.accent-btn:disabled, .btn-primary:disabled { opacity: 0.45; cursor: not-allowed; transform: none; }

.theme-cream .accent-btn,
.theme-cream .btn-primary {
  background: #1A1A1A;
  color: #fff;
}

.btn-outline, .outline-btn {
  display: inline-flex;
  align-items: center;
  justify-content: center;
  gap: 8px;
  padding: 11px 24px;
  border-radius: 50px;
  font-family: 'Tajawal', sans-serif;
  font-weight: 600;
  font-size: 0.88rem;
  background: transparent;
  color: var(--text);
  border: 1.5px solid var(--border);
  cursor: pointer;
  transition: all 0.25s ease;
  text-decoration: none;
}
.btn-outline:hover, .outline-btn:hover { border-color: var(--accent); color: var(--accent); }

/* ============================================================
   INPUTS
   ============================================================ */
input, textarea, select {
  background: var(--glass2) !important;
  border: 1.5px solid var(--border-soft) !important;
  color: var(--text) !important;
  border-radius: 12px !important;
  padding: 11px 16px !important;
  width: 100%;
  font-family: 'Tajawal', sans-serif;
  font-size: 0.9rem;
  outline: none;
  transition: all 0.25s ease;
  backdrop-filter: blur(8px);
}
input:focus, textarea:focus, select:focus {
  border-color: var(--accent) !important;
  background: var(--glass) !important;
  box-shadow: 0 0 0 3px var(--glow-soft) !important;
}
input::placeholder, textarea::placeholder { color: var(--text-dim) !important; }
option { background: var(--bg-mid) !important; color: var(--text) !important; }

.theme-cream input,
.theme-cream textarea,
.theme-cream select {
  background: #F5F0E8 !important;
  border-color: rgba(0,0,0,0.1) !important;
}

/* ============================================================
   NAVBAR
   ============================================================ */
.navbar {
  position: fixed;
  top: 0; left: 0; right: 0;
  z-index: 100;
  transition: all 0.35s ease;
  padding: 0;
}
.navbar.scrolled {
  background: rgba(8,3,8,0.9);
  backdrop-filter: blur(24px);
  -webkit-backdrop-filter: blur(24px);
  border-bottom: 1px solid var(--border-soft);
}
.theme-cream .navbar.scrolled {
  background: rgba(245,240,232,0.95);
  border-bottom: 1px solid rgba(0,0,0,0.08);
}
.theme-glass .navbar.scrolled {
  background: rgba(15,25,35,0.88);
  border-bottom: 1px solid rgba(255,255,255,0.1);
}

/* ============================================================
   BOTTOM NAV — Swipeable mobile nav
   ============================================================ */
.bottom-nav {
  position: fixed;
  bottom: 0; left: 0; right: 0;
  z-index: 90;
  height: 62px;
  display: flex;
  align-items: stretch;
  background: var(--bg-mid);
  border-top: 1px solid var(--border-soft);
  backdrop-filter: blur(20px);
  -webkit-backdrop-filter: blur(20px);
  padding-bottom: env(safe-area-inset-bottom);
  user-select: none;
  touch-action: pan-x;
}
.theme-cream .bottom-nav {
  background: rgba(255,255,255,0.97);
  border-top: 1px solid rgba(0,0,0,0.07);
  box-shadow: 0 -4px 20px rgba(0,0,0,0.06);
}
.theme-glass .bottom-nav {
  background: rgba(15,25,35,0.92);
  border-top: 1px solid rgba(255,255,255,0.1);
}

.bottom-nav-item {
  flex: 1;
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: center;
  gap: 3px;
  text-decoration: none;
  color: var(--text-dim);
  position: relative;
  transition: all 0.2s ease;
  cursor: pointer;
  border: none;
  background: none;
  font-family: 'Tajawal', sans-serif;
  -webkit-tap-highlight-color: transparent;
}
.bottom-nav-item.active { color: var(--accent); }
.bottom-nav-item.active::before {
  content: '';
  position: absolute;
  top: 0;
  left: 50%;
  transform: translateX(-50%);
  width: 28px;
  height: 2.5px;
  border-radius: 0 0 3px 3px;
  background: var(--accent);
}
.bottom-nav-item span {
  font-size: 10px;
  font-weight: 500;
  line-height: 1;
}
.bottom-nav-item.active span { font-weight: 700; }

/* Page swipe transition */
.page-slide-enter { animation: slideIn 0.3s cubic-bezier(0.23,1,0.32,1); }
@keyframes slideIn {
  from { opacity: 0; transform: translateX(20px); }
  to   { opacity: 1; transform: translateX(0); }
}

/* Hide bottom nav on desktop */
@media (min-width: 768px) {
  .bottom-nav { display: none; }
  body { padding-bottom: 0; }
}

/* ============================================================
   PRODUCT CARDS
   ============================================================ */
.product-card-link {
  text-decoration: none;
  color: inherit;
  display: block;
  border-radius: 16px;
  overflow: hidden;
  background: var(--glass);
  border: 1px solid var(--border);
  transition: all 0.35s cubic-bezier(0.23,1,0.32,1);
}
.product-card-link:hover {
  border-color: var(--accent);
  box-shadow: 0 12px 40px var(--glow-soft);
  transform: translateY(-4px);
}
.theme-cream .product-card-link {
  background: #FFFFFF;
  border: 1px solid rgba(0,0,0,0.07);
  box-shadow: 0 2px 12px rgba(0,0,0,0.05);
}
.theme-cream .product-card-link:hover {
  box-shadow: 0 8px 28px rgba(0,0,0,0.1);
  border-color: rgba(0,0,0,0.12);
}
.theme-glass .product-card-link {
  background: rgba(255,255,255,0.07);
  border: 1px solid rgba(255,255,255,0.12);
  box-shadow: 0 4px 20px rgba(0,0,0,0.25);
}

/* Price display */
.price-original {
  text-decoration: line-through;
  color: var(--text-dim);
  font-size: 0.8rem;
  font-family: 'Tajawal', sans-serif;
}
.price-sale {
  font-family: 'El Messiri', serif;
  font-weight: 900;
  color: var(--text);
  font-size: 1.1rem;
}

/* ============================================================
   BANNER
   ============================================================ */
.banner-wrap { position: relative; width: 100%; overflow: hidden; cursor: pointer; display: block; text-decoration: none; }
.banner-wrap img { width: 100%; height: 100%; object-fit: cover; display: block; transition: transform 0.7s ease; }
.banner-wrap:hover img { transform: scale(1.04); }
.banner-overlay { position: absolute; inset: 0; display: flex; align-items: center; padding: 0 8%; }
.banner-overlay::before { content: ''; position: absolute; inset: 0; background: linear-gradient(90deg, rgba(0,0,0,0.6) 0%, transparent 65%); }
.banner-overlay.pos-end::before { background: linear-gradient(270deg, rgba(0,0,0,0.6) 0%, transparent 65%); }
.banner-overlay.pos-center::before { background: radial-gradient(ellipse at center, rgba(0,0,0,0.55) 0%, transparent 70%); }
.banner-content { position: relative; z-index: 1; max-width: 520px; }
.banner-title { font-family: 'El Messiri', serif; font-size: clamp(1.8rem,4.5vw,3.8rem); font-weight: 700; color: #fff; line-height: 1.2; margin-bottom: 10px; text-shadow: 0 2px 20px rgba(0,0,0,0.4); }
.banner-sub { font-size: clamp(0.85rem,1.8vw,1.05rem); color: rgba(255,255,255,0.82); line-height: 1.55; margin-bottom: 24px; }

/* ============================================================
   SECTION
   ============================================================ */
.section { padding: clamp(32px,6vw,80px) clamp(16px,4vw,40px); }
.container { max-width: 1280px; margin: 0 auto; }
.section-title { font-family: 'El Messiri',serif; font-size: clamp(1.6rem,3.5vw,2.5rem); font-weight: 700; }
.section-divider { width: 44px; height: 3px; background: var(--accent); border-radius: 2px; margin: 10px 0 24px; }
.section-divider.center { margin: 10px auto 24px; }

/* ============================================================
   GRIDS
   ============================================================ */
.grid-products { display: grid; gap: clamp(10px,2vw,20px); grid-template-columns: repeat(2,1fr); }
@media (min-width: 640px)  { .grid-products { grid-template-columns: repeat(3,1fr); } }
@media (min-width: 1024px) { .grid-products { grid-template-columns: repeat(4,1fr); } }
@media (min-width: 1280px) { .grid-products { grid-template-columns: repeat(5,1fr); } }

/* ============================================================
   SKELETON
   ============================================================ */
.skeleton { background: linear-gradient(90deg, var(--glass) 0%, var(--glass2) 50%, var(--glass) 100%); background-size: 200% 100%; animation: shimmer 1.5s infinite; border-radius: 10px; }
@keyframes shimmer { 0%{background-position:200% 0} 100%{background-position:-200% 0} }

/* ============================================================
   MODAL
   ============================================================ */
.modal-overlay { position: fixed; inset: 0; background: rgba(0,0,0,0.72); backdrop-filter: blur(10px); z-index: 200; display: flex; align-items: center; justify-content: center; padding: 16px; overflow-y: auto; }
.modal-box { background: var(--bg-surface); border: 1px solid var(--border); border-radius: 20px; width: 100%; max-width: 540px; max-height: 90vh; overflow-y: auto; padding: clamp(20px,4vw,32px); animation: modalIn 0.3s cubic-bezier(0.23,1,0.32,1); }
@keyframes modalIn { from{opacity:0;transform:scale(0.92) translateY(20px)} to{opacity:1;transform:scale(1) translateY(0)} }

/* ============================================================
   ADMIN
   ============================================================ */
.admin-wrap { display: flex; min-height: 100vh; background: var(--bg); }
.admin-sidebar { width: 240px; min-height: 100vh; position: fixed; right: 0; top: 0; bottom: 0; z-index: 50; display: flex; flex-direction: column; padding: 20px 12px; background: var(--bg-mid); border-left: 1px solid var(--border-soft); transition: transform 0.3s ease; overflow-y: auto; }
.admin-main { flex: 1; margin-right: 240px; padding: clamp(16px,3vw,36px); min-height: 100vh; }
.admin-topbar { display: none; position: fixed; top: 0; left: 0; right: 0; z-index: 60; height: 56px; padding: 0 16px; align-items: center; justify-content: space-between; background: var(--bg-mid); border-bottom: 1px solid var(--border-soft); }
.sidebar-link { display: flex; align-items: center; gap: 10px; padding: 10px 12px; border-radius: 12px; font-weight: 500; font-size: 0.84rem; color: var(--text-muted); text-decoration: none; transition: all 0.2s; margin-bottom: 2px; border: none; background: none; cursor: pointer; width: 100%; text-align: right; font-family: 'Tajawal',sans-serif; white-space: nowrap; }
.sidebar-link:hover { background: var(--glass); color: var(--text); }
.sidebar-link.active { background: linear-gradient(135deg,var(--accent),var(--accent-deep)); color: #fff; font-weight: 700; box-shadow: 0 4px 14px var(--glow-soft); }
.badge-count { margin-right: auto; background: var(--accent); color: #fff; font-size: 0.65rem; font-weight: 800; padding: 2px 6px; border-radius: 10px; min-width: 18px; text-align: center; }
.table-wrap { width: 100%; overflow-x: auto; -webkit-overflow-scrolling: touch; border-radius: 16px; }
.liquid-table { width: 100%; border-collapse: collapse; font-size: 0.85rem; min-width: 520px; }
.liquid-table th { padding: 12px 14px; text-align: right; color: var(--text-muted); font-weight: 600; font-size: 0.78rem; border-bottom: 1px solid var(--border-soft); background: var(--glass2); white-space: nowrap; font-family: 'Tajawal',sans-serif; }
.liquid-table td { padding: 13px 14px; border-bottom: 1px solid var(--border-soft); vertical-align: middle; font-family: 'Tajawal',sans-serif; }
.liquid-table tr:last-child td { border-bottom: none; }
.liquid-table tr:hover td { background: var(--glass2); }
.stat-card { background: var(--glass); border: 1px solid var(--border); border-radius: 16px; padding: 20px; display: flex; flex-direction: column; gap: 8px; text-decoration: none; color: var(--text); transition: all 0.3s ease; position: relative; overflow: hidden; }
.stat-card:hover { transform: translateY(-3px); border-color: var(--accent); box-shadow: 0 12px 40px var(--glow-soft); }
.admin-grid-4 { display: grid; gap: 14px; grid-template-columns: repeat(2,1fr); }
@media (min-width: 1024px) { .admin-grid-4 { grid-template-columns: repeat(4,1fr); } }
@media (max-width: 1023px) {
  .admin-sidebar { transform: translateX(100%); }
  .admin-sidebar.open { transform: translateX(0); box-shadow: -20px 0 60px rgba(0,0,0,0.5); }
  .admin-main { margin-right: 0; padding-top: 68px; }
  .admin-topbar { display: flex; }
}

/* ============================================================
   STATUS PILLS
   ============================================================ */
.pill-new     { background:rgba(0,188,212,0.15);  color:#00BCD4; border:1px solid rgba(0,188,212,0.3);  padding:4px 10px; border-radius:20px; font-size:0.72rem; font-weight:700; white-space:nowrap; }
.pill-process { background:rgba(245,158,11,0.15); color:#F59E0B; border:1px solid rgba(245,158,11,0.3); padding:4px 10px; border-radius:20px; font-size:0.72rem; font-weight:700; white-space:nowrap; }
.pill-done    { background:rgba(16,185,129,0.15); color:#10B981; border:1px solid rgba(16,185,129,0.3); padding:4px 10px; border-radius:20px; font-size:0.72rem; font-weight:700; white-space:nowrap; }
.pill-cancel  { background:rgba(239,68,68,0.15);  color:#EF4444; border:1px solid rgba(239,68,68,0.3);  padding:4px 10px; border-radius:20px; font-size:0.72rem; font-weight:700; white-space:nowrap; }

/* ============================================================
   UTILS
   ============================================================ */
.text-accent  { color: var(--accent) !important; }
.text-muted   { color: var(--text-muted) !important; }
.text-dim     { color: var(--text-dim) !important; }
.glow-text    { text-shadow: 0 0 30px var(--glow); }
.liquid-toast { font-family: 'Tajawal',sans-serif !important; background: var(--bg-surface) !important; color: var(--text) !important; border: 1px solid var(--border) !important; border-radius: 12px !important; direction: rtl !important; }
::-webkit-scrollbar { width: 5px; height: 5px; }
::-webkit-scrollbar-track { background: var(--bg); }
::-webkit-scrollbar-thumb { background: var(--accent); border-radius: 3px; }
CSS

# ============================================================
# 2. BOTTOM NAV COMPONENT — Swipeable
# ============================================================
cat > $CLIENT/components/BottomNav.tsx << 'EOF'
import { Link, useLocation, useNavigate } from 'react-router-dom';
import { useEffect, useRef, useState } from 'react';
import { useCartStore } from '../store/cartStore';
import { useAuthStore } from '../store/authStore';
import { useUIStore } from '../store/uiStore';

const TABS = [
  { to: '/',         icon: '🏠', label: 'الرئيسية' },
  { to: '/products', icon: '🛍️', label: 'المنتجات' },
  { to: '/cart',     icon: '🛒', label: 'السلة',    badge: true },
  { to: '/about',    icon: '✨', label: 'من نحن' },
  { to: '/contact',  icon: '💬', label: 'تواصل' },
];

export default function BottomNav() {
  const location = useLocation();
  const navigate = useNavigate();
  const cartCount = useCartStore(s => s.items).reduce((a, i) => a + i.qty, 0);
  const { isLoggedIn } = useAuthStore();
  const { openLogin } = useUIStore();

  // Swipe detection
  const startX = useRef(0);
  const startTime = useRef(0);
  const currentIdx = TABS.findIndex(t => t.to === location.pathname);

  const handleTouchStart = (e: React.TouchEvent) => {
    startX.current = e.touches[0].clientX;
    startTime.current = Date.now();
  };

  const handleTouchEnd = (e: React.TouchEvent) => {
    const dx = e.changedTouches[0].clientX - startX.current;
    const dt = Date.now() - startTime.current;
    if (Math.abs(dx) > 60 && dt < 350) {
      // RTL: swipe right = go to previous tab (higher index), swipe left = next (lower index)
      const newIdx = dx > 0
        ? Math.min(currentIdx + 1, TABS.length - 1)
        : Math.max(currentIdx - 1, 0);
      if (newIdx !== currentIdx) navigate(TABS[newIdx].to);
    }
  };

  // Hide on admin pages
  if (location.pathname.startsWith('/admin')) return null;

  return (
    <nav
      className="bottom-nav"
      onTouchStart={handleTouchStart}
      onTouchEnd={handleTouchEnd}
    >
      {TABS.map(tab => {
        const isActive = location.pathname === tab.to ||
          (tab.to === '/products' && location.pathname.startsWith('/products'));
        const count = tab.badge ? cartCount : 0;

        return (
          <Link
            key={tab.to}
            to={tab.to}
            className={`bottom-nav-item ${isActive ? 'active' : ''}`}
          >
            <div style={{ position: 'relative', lineHeight: 1 }}>
              <span style={{ fontSize: 20 }}>{tab.icon}</span>
              {count > 0 && (
                <span style={{
                  position: 'absolute', top: -6, left: -6,
                  width: 16, height: 16, borderRadius: '50%',
                  background: 'var(--accent)', color: '#fff',
                  fontSize: 9, fontWeight: 900,
                  display: 'flex', alignItems: 'center', justifyContent: 'center',
                  fontFamily: 'Tajawal,sans-serif',
                }}>
                  {count}
                </span>
              )}
            </div>
            <span>{tab.label}</span>
          </Link>
        );
      })}
    </nav>
  );
}
EOF

# ============================================================
# 3. THEME STORE — 3 themes
# ============================================================
cat > $CLIENT/store/themeStore.ts << 'EOF'
import { create } from 'zustand';

export type Theme = 'velvet' | 'glass' | 'cream';

interface ThemeStore {
  theme: Theme;
  setTheme: (t: Theme) => void;
}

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

# ============================================================
# 4. ADMIN THEME PAGE — 3 themes
# ============================================================
cat > $CLIENT/pages/admin/AdminTheme.tsx << 'EOF'
import { useEffect, useState } from 'react';
import { Check } from 'lucide-react';
import toast from 'react-hot-toast';
import AdminLayout from './AdminLayout';
import { useThemeStore } from '../../store/themeStore';
import api from '../../lib/api';

const THEMES = [
  {
    id: 'velvet',
    name: 'Velvet Dark',
    nameAr: 'الذهبي الداكن',
    emoji: '🍂',
    desc: 'الثيم الرسمي — خلفية بنفسجية داكنة مع ذهب فاخر. مستوحى من أرقى بيوت الحلويات العالمية.',
    preview: {
      bg: 'linear-gradient(135deg, #120810 0%, #1c1018 100%)',
      accent: '#C9A84C',
      card: 'rgba(201,168,76,0.08)',
      border: 'rgba(201,168,76,0.25)',
      text: '#FFF8F0',
    },
  },
  {
    id: 'glass',
    name: 'Glass Blue',
    nameAr: 'الزجاجي الشفاف',
    emoji: '🔷',
    desc: 'ثيم زجاجي شفاف بلون أزرق فاتح. يمنح شعوراً بالنقاء والحداثة والأناقة.',
    preview: {
      bg: 'linear-gradient(135deg, #0f1923 0%, #162433 100%)',
      accent: '#64B5F6',
      card: 'rgba(255,255,255,0.08)',
      border: 'rgba(255,255,255,0.18)',
      text: '#FFFFFF',
    },
  },
  {
    id: 'cream',
    name: 'Cream Light',
    nameAr: 'الكريمي الفاتح',
    emoji: '🤍',
    desc: 'ثيم فاتح كريمي نظيف. مناسب للمتاجر التي تريد مظهراً عصرياً ومريحاً كمتاجر الحلويات الراقية.',
    preview: {
      bg: 'linear-gradient(135deg, #F5F0E8 0%, #FFFFFF 100%)',
      accent: '#1A1A1A',
      card: '#FFFFFF',
      border: 'rgba(0,0,0,0.08)',
      text: '#1A1A1A',
    },
  },
];

export default function AdminTheme() {
  const { theme, setTheme } = useThemeStore();
  const [active, setActive] = useState(theme);

  useEffect(() => {
    api.get('/admin/settings').then(r => {
      if (r.data.active_theme) {
        const t = r.data.active_theme as any;
        setActive(t); setTheme(t);
      }
    });
  }, []);

  const activate = async (id: string) => {
    setActive(id as any); setTheme(id as any);
    await api.put('/admin/settings', { active_theme: id });
    toast.success('تم تغيير الثيم ✓', { className: 'liquid-toast' });
  };

  return (
    <AdminLayout title="🎨 تغيير ثيم المتجر">
      <p style={{ color: 'var(--text-muted)', fontFamily: 'Tajawal,sans-serif', fontSize: '0.9rem', marginBottom: 28 }}>
        اختر الثيم المناسب — يُطبّق فوراً على جميع صفحات المتجر
      </p>

      <div style={{ display: 'grid', gridTemplateColumns: 'repeat(auto-fit,minmax(280px,1fr))', gap: 20 }}>
        {THEMES.map(t => (
          <div
            key={t.id}
            onClick={() => activate(t.id)}
            style={{
              borderRadius: 20,
              overflow: 'hidden',
              cursor: 'pointer',
              transition: 'all 0.35s cubic-bezier(0.23,1,0.32,1)',
              border: `2px solid ${active === t.id ? t.preview.accent : 'var(--border-soft)'}`,
              boxShadow: active === t.id ? `0 0 0 1px ${t.preview.accent}40, 0 20px 50px ${t.preview.accent}25` : '0 4px 16px rgba(0,0,0,0.15)',
              transform: active === t.id ? 'scale(1.02)' : 'scale(1)',
            }}
          >
            {/* Preview */}
            <div style={{ height: 160, background: t.preview.bg, position: 'relative', padding: 16, display: 'flex', flexDirection: 'column', justifyContent: 'space-between' }}>
              {/* Mock navbar */}
              <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'space-between' }}>
                <span style={{ fontFamily: '"Cormorant Garamond",serif', fontSize: 11, fontWeight: 300, letterSpacing: '0.2em', color: t.preview.accent, textTransform: 'uppercase' }}>VELVET CRUMBS</span>
                <div style={{ display: 'flex', gap: 6 }}>
                  {['', '', ''].map((_, i) => (
                    <div key={i} style={{ width: 24, height: 6, borderRadius: 3, background: t.preview.text, opacity: 0.25 }} />
                  ))}
                </div>
              </div>

              {/* Mock cards */}
              <div style={{ display: 'flex', gap: 8 }}>
                {[1, 2, 3].map(i => (
                  <div key={i} style={{ flex: 1, height: 60, borderRadius: 8, background: t.preview.card, border: `1px solid ${t.preview.border}`, overflow: 'hidden' }}>
                    <div style={{ height: '60%', background: t.preview.text, opacity: 0.08 }} />
                    <div style={{ padding: '4px 6px' }}>
                      <div style={{ height: 5, width: '70%', borderRadius: 2, background: t.preview.text, opacity: 0.2 }} />
                    </div>
                  </div>
                ))}
              </div>

              {/* Check + badge */}
              {active === t.id && (
                <div style={{ position: 'absolute', top: 12, left: 12, width: 28, height: 28, borderRadius: '50%', background: t.preview.accent, display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
                  <Check size={15} color={t.id === 'cream' ? '#fff' : '#fff'} />
                </div>
              )}
              <div style={{ position: 'absolute', top: 12, right: 12 }}>
                <span style={{ fontSize: 22 }}>{t.emoji}</span>
              </div>
            </div>

            {/* Info */}
            <div style={{ padding: '16px 18px', background: 'var(--bg-surface)' }}>
              <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'space-between', marginBottom: 6 }}>
                <div>
                  <h3 style={{ fontFamily: '"El Messiri",serif', fontWeight: 700, fontSize: '1rem', margin: 0, color: t.preview.accent === '#1A1A1A' ? 'var(--text)' : t.preview.accent }}>
                    {t.nameAr}
                  </h3>
                  <p style={{ fontFamily: '"Cormorant Garamond",serif', fontSize: '0.78rem', color: 'var(--text-dim)', margin: '2px 0 0', letterSpacing: '0.1em' }}>
                    {t.name}
                  </p>
                </div>
                {active === t.id && (
                  <span style={{ fontSize: '0.7rem', fontWeight: 700, padding: '3px 10px', borderRadius: 20, background: t.preview.accent, color: t.id === 'cream' ? '#fff' : '#fff', fontFamily: 'Tajawal,sans-serif' }}>
                    مفعّل
                  </span>
                )}
              </div>
              <p style={{ color: 'var(--text-muted)', fontSize: '0.8rem', lineHeight: 1.6, margin: 0, fontFamily: 'Tajawal,sans-serif' }}>
                {t.desc}
              </p>
            </div>
          </div>
        ))}
      </div>

      <div className="glass-card" style={{ marginTop: 24, padding: '14px 18px', display: 'flex', alignItems: 'center', gap: 10 }}>
        <span style={{ fontSize: 20 }}>💡</span>
        <p style={{ fontFamily: 'Tajawal,sans-serif', fontSize: '0.85rem', color: 'var(--text-muted)', margin: 0 }}>
          يمكنك تغيير الثيم في أي وقت — يُطبّق التغيير فوراً على جميع الأجهزة
        </p>
      </div>
    </AdminLayout>
  );
}
EOF

# ============================================================
# 5. APP.TSX — BottomNav outside admin
# ============================================================
cat > $CLIENT/App.tsx << 'EOF'
import { Routes, Route, Navigate } from 'react-router-dom';
import { AnimatePresence } from 'framer-motion';
import { useUIStore } from './store/uiStore';
import Navbar from './components/Navbar';
import Footer from './components/Footer';
import WhatsAppButton from './components/WhatsAppButton';
import AuthModal from './components/AuthModal';
import BottomNav from './components/BottomNav';
import Home from './pages/Home';
import Products from './pages/Products';
import ProductDetail from './pages/ProductDetail';
import Cart from './pages/Cart';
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
  return localStorage.getItem('admin_token') ? <>{children}</> : <Navigate to="/admin/login" replace />;
}
const A = ({ c }: { c: React.ReactNode }) => <AdminRoute>{c}</AdminRoute>;

const Store = ({ children }: { children: React.ReactNode }) => (
  <><Navbar />{children}<Footer /><WhatsAppButton /><BottomNav /></>
);

export default function App() {
  const { authModalOpen, authModalTab, closeAuth } = useUIStore();
  return (
    <>
      <AuthModal open={authModalOpen} onClose={closeAuth} defaultTab={authModalTab} />
      <AnimatePresence mode="wait">
        <Routes>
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
          <Route path="/"            element={<Store><Home /></Store>} />
          <Route path="/products"    element={<Store><Products /></Store>} />
          <Route path="/products/:id" element={<Store><ProductDetail /></Store>} />
          <Route path="/cart"        element={<Store><Cart /></Store>} />
          <Route path="/about"       element={<Store><About /></Store>} />
          <Route path="/contact"     element={<Store><Contact /></Store>} />
          <Route path="/login"       element={<Navigate to="/" replace />} />
          <Route path="/profile"     element={<Store><div style={{minHeight:'80vh',paddingTop:96,textAlign:'center',fontFamily:'Tajawal,sans-serif'}}><h2>الملف الشخصي</h2></div></Store>} />
          <Route path="*"            element={<NotFound />} />
        </Routes>
      </AnimatePresence>
    </>
  );
}
EOF

# Update DB
cd $BASE/server
node -e "
const db = require('better-sqlite3')('./database.sqlite');
try { db.prepare('UPDATE settings SET value=? WHERE key=?').run('velvet','active_theme'); } catch {}
db.close();
console.log('✅ Done');
" 2>/dev/null || true

echo "✅ تم!"
echo "cd /var/www/halawa-store/client && npm run build && cd .. && pm2 restart halawa-api"
