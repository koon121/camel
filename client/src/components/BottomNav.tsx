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
