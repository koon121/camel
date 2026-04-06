import { NavLink, useNavigate } from 'react-router-dom';
import { LayoutDashboard, Package, FolderOpen, Settings, Palette, MessageSquare, ShoppingBag, LogOut, ExternalLink, Image, Menu, X, Truck, Tag, Users, BarChart2 } from 'lucide-react';
import { useEffect, useState } from 'react';
import api from '../../lib/api';

const links = [
  { to:'/admin/dashboard',  icon:<LayoutDashboard size={16}/>, label:'الرئيسية' },
  { to:'/admin/products',   icon:<Package size={16}/>,         label:'المنتجات' },
  { to:'/admin/categories', icon:<FolderOpen size={16}/>,      label:'الفئات' },
  { to:'/admin/banners',    icon:<Image size={16}/>,            label:'البنرات' },
  { to:'/admin/orders',     icon:<ShoppingBag size={16}/>,     label:'الطلبات', badge:'orders' },
  { to:'/admin/customers',  icon:<Users size={16}/>,            label:'العملاء' },
  { to:'/admin/shipping',   icon:<Truck size={16}/>,            label:'الشحن' },
  { to:'/admin/coupons',    icon:<Tag size={16}/>,              label:'الكوبونات' },
  { to:'/admin/reports',    icon:<BarChart2 size={16}/>,        label:'التقارير' },
  { to:'/admin/messages',   icon:<MessageSquare size={16}/>,   label:'الرسائل', badge:'messages' },
  { to:'/admin/theme',      icon:<Palette size={16}/>,          label:'الثيم' },
  { to:'/admin/settings',   icon:<Settings size={16}/>,         label:'الإعدادات' },
];

interface Props { open?: boolean; onClose?: () => void; }

export default function AdminSidebar({ open = false, onClose }: Props) {
  const navigate = useNavigate();
  const [stats, setStats] = useState<any>({});

  useEffect(() => { api.get('/admin/stats').then(r => setStats(r.data)).catch(() => {}); }, []);

  const logout = () => {
    localStorage.removeItem('admin_token');
    localStorage.removeItem('admin_username');
    localStorage.removeItem('auth_token');
    navigate('/');
  };

  const getBadge = (key: string) => {
    if (key === 'messages') return stats.messagesCount > 0 ? stats.messagesCount : null;
    if (key === 'orders') return stats.newOrders > 0 ? stats.newOrders : null;
    return null;
  };

  return (
    <>
      {/* Sidebar */}
      <aside className={`admin-sidebar ${open ? 'open' : ''}`}>
        <div style={{ marginBottom: 24 }}>
          <div style={{ fontFamily: '"Cormorant Garamond",serif', fontSize: 16, fontWeight: 300, letterSpacing: '0.2em', color: 'var(--accent)', textTransform: 'uppercase', marginBottom: 2 }}>
            VELVET CRUMBS
          </div>
          <p style={{ color: 'var(--text-dim)', fontSize: 11, fontFamily: 'Tajawal,sans-serif' }}>لوحة التحكم</p>
        </div>

        <nav style={{ flex: 1, overflowY: 'auto', display: 'flex', flexDirection: 'column', gap: 1 }}>
          {links.map(l => {
            const badge = l.badge ? getBadge(l.badge) : null;
            return (
              <NavLink key={l.to} to={l.to} onClick={onClose}
                className={({ isActive }) => `sidebar-link ${isActive ? 'active' : ''}`}>
                {l.icon}
                <span style={{ flex: 1 }}>{l.label}</span>
                {badge && <span className="badge-count">{badge}</span>}
              </NavLink>
            );
          })}
        </nav>

        <div style={{ borderTop: '1px solid var(--border-soft)', paddingTop: 12, display: 'flex', flexDirection: 'column', gap: 1 }}>
          <a href="/" target="_blank" className="sidebar-link">
            <ExternalLink size={16} /><span>زيارة المتجر</span>
          </a>
          <button onClick={logout} className="sidebar-link" style={{ color: '#EF4444' }}>
            <LogOut size={16} /><span>تسجيل خروج</span>
          </button>
        </div>
      </aside>

      {/* Mobile overlay */}
      {open && (
        <div onClick={onClose} style={{ position: 'fixed', inset: 0, background: 'rgba(0,0,0,0.5)', zIndex: 49, backdropFilter: 'blur(4px)' }} />
      )}
    </>
  );
}
