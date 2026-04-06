import { useState } from 'react';
import { Link, useLocation, useNavigate } from 'react-router-dom';
import { motion, AnimatePresence } from 'framer-motion';
import {
  LayoutDashboard, Package, Tag, Settings, MessageSquare, ShoppingBag,
  LogOut, Menu, X, Palette, Sparkles
} from 'lucide-react';
import { useAuthStore } from '../../store/authStore';
import { useThemeStore } from '../../store/themeStore';

const NAV_ITEMS = [
  { to: '/admin', label: 'لوحة التحكم', icon: <LayoutDashboard size={20} />, exact: true },
  { to: '/admin/products', label: 'المنتجات', icon: <Package size={20} /> },
  { to: '/admin/categories', label: 'الفئات', icon: <Tag size={20} /> },
  { to: '/admin/orders', label: 'الطلبات', icon: <ShoppingBag size={20} /> },
  { to: '/admin/messages', label: 'الرسائل', icon: <MessageSquare size={20} /> },
  { to: '/admin/settings', label: 'الإعدادات', icon: <Settings size={20} /> },
  { to: '/admin/theme', label: 'الثيم', icon: <Palette size={20} /> },
];

export default function AdminLayout({ children }: { children: React.ReactNode }) {
  const [sidebarOpen, setSidebarOpen] = useState(false);
  const location = useLocation();
  const navigate = useNavigate();
  const logout = useAuthStore((s) => s.logout);
  const username = useAuthStore((s) => s.username);
  const { theme } = useThemeStore();
  const accentColor = theme === 'gold' ? '#D4AF37' : theme === 'turquoise' ? '#00BCD4' : '#E91E63';

  const handleLogout = () => {
    logout();
    navigate('/admin/login');
  };

  const isActive = (to: string, exact?: boolean) =>
    exact ? location.pathname === to : location.pathname.startsWith(to);

  const Sidebar = () => (
    <div className="h-full flex flex-col" style={{ background: 'rgba(0,0,0,0.6)', backdropFilter: 'blur(20px)', borderLeft: '1px solid var(--theme-border)' }}>
      {/* Logo */}
      <div className="p-6 border-b" style={{ borderColor: 'var(--theme-border)' }}>
        <div className="flex items-center gap-3">
          <div className="w-10 h-10 rounded-xl flex items-center justify-center" style={{ background: `linear-gradient(135deg, ${accentColor}, var(--theme-accent2))` }}>
            <Sparkles size={18} color="white" />
          </div>
          <div>
            <div className="font-black text-sm" style={{ color: accentColor }}>الأصيل</div>
            <div className="text-xs opacity-40" style={{ color: 'var(--theme-text)' }}>Admin Panel</div>
          </div>
        </div>
      </div>

      {/* Nav */}
      <nav className="flex-1 p-4 space-y-1 overflow-y-auto">
        {NAV_ITEMS.map((item) => (
          <Link
            key={item.to}
            to={item.to}
            onClick={() => setSidebarOpen(false)}
            className="flex items-center gap-3 px-4 py-3 rounded-xl transition-all font-medium text-sm"
            style={{
              background: isActive(item.to, item.exact) ? `${accentColor}20` : 'transparent',
              color: isActive(item.to, item.exact) ? accentColor : 'var(--theme-text)',
              borderRight: isActive(item.to, item.exact) ? `3px solid ${accentColor}` : '3px solid transparent',
              opacity: isActive(item.to, item.exact) ? 1 : 0.7,
            }}
          >
            {item.icon}
            {item.label}
          </Link>
        ))}
      </nav>

      {/* User / Logout */}
      <div className="p-4 border-t" style={{ borderColor: 'var(--theme-border)' }}>
        <div className="flex items-center gap-3 mb-3 px-4">
          <div className="w-8 h-8 rounded-full flex items-center justify-center font-bold text-sm" style={{ background: `${accentColor}20`, color: accentColor }}>
            {username?.[0]?.toUpperCase() || 'A'}
          </div>
          <div className="text-sm font-medium" style={{ color: 'var(--theme-text)' }}>{username}</div>
        </div>
        <button
          onClick={handleLogout}
          className="flex items-center gap-2 px-4 py-2 rounded-xl text-sm font-medium text-red-400 hover:bg-red-500/10 transition-colors w-full"
        >
          <LogOut size={16} />
          تسجيل الخروج
        </button>
      </div>
    </div>
  );

  return (
    <div className="min-h-screen flex" style={{ background: 'var(--theme-bg)', direction: 'rtl' }}>
      <div className="grain-overlay" />

      {/* Desktop Sidebar */}
      <aside className="hidden lg:block w-64 fixed top-0 right-0 bottom-0 z-30">
        <Sidebar />
      </aside>

      {/* Mobile Sidebar */}
      <AnimatePresence>
        {sidebarOpen && (
          <>
            <motion.div
              initial={{ opacity: 0 }}
              animate={{ opacity: 1 }}
              exit={{ opacity: 0 }}
              className="fixed inset-0 z-40 bg-black/50"
              onClick={() => setSidebarOpen(false)}
            />
            <motion.aside
              initial={{ x: 300 }}
              animate={{ x: 0 }}
              exit={{ x: 300 }}
              className="fixed top-0 right-0 bottom-0 w-72 z-50"
            >
              <Sidebar />
            </motion.aside>
          </>
        )}
      </AnimatePresence>

      {/* Main Content */}
      <main className="flex-1 lg:mr-64 relative z-10">
        {/* Top bar */}
        <div className="sticky top-0 z-20 flex items-center justify-between px-6 py-4 border-b" style={{ background: 'rgba(0,0,0,0.4)', backdropFilter: 'blur(20px)', borderColor: 'var(--theme-border)' }}>
          <button onClick={() => setSidebarOpen(true)} className="lg:hidden" style={{ color: 'var(--theme-text)' }}>
            <Menu size={22} />
          </button>
          <h1 className="font-bold text-lg" style={{ color: 'var(--theme-text)' }}>
            {NAV_ITEMS.find((i) => isActive(i.to, i.exact))?.label || 'لوحة التحكم'}
          </h1>
          <Link to="/" target="_blank" className="text-xs opacity-50 hover:opacity-80" style={{ color: 'var(--theme-text)' }}>
            عرض المتجر ↗
          </Link>
        </div>

        <div className="p-6">
          {children}
        </div>
      </main>
    </div>
  );
}
