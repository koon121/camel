#!/bin/bash
set -e
echo "🚀 تحسين لوحة التحكم + شركات الشحن السعودية..."

BASE="/var/www/halawa-store"
CLIENT="$BASE/client/src"

# ============================================================
# 1. LIQUID ADMIN CSS
# ============================================================
cat >> $CLIENT/index.css << 'ADMINCSS'

/* ============================================
   ADMIN LIQUID SYSTEM — Full Responsive
   ============================================ */

/* Layout */
.admin-wrap {
  display: flex;
  min-height: 100vh;
  background: var(--bg-deep);
  position: relative;
}

/* Sidebar */
.admin-sidebar {
  width: 240px;
  min-height: 100vh;
  position: fixed;
  right: 0;
  top: 0;
  bottom: 0;
  z-index: 50;
  display: flex;
  flex-direction: column;
  padding: 20px 12px;
  background: var(--bg-mid);
  border-left: 1px solid var(--border-soft);
  transition: transform 0.3s cubic-bezier(0.23,1,0.32,1);
  overflow-y: auto;
}

/* Main content */
.admin-main {
  flex: 1;
  margin-right: 240px;
  padding: clamp(16px, 3vw, 36px);
  min-height: 100vh;
  position: relative;
  z-index: 1;
}

/* Mobile top bar */
.admin-topbar {
  display: none;
  position: fixed;
  top: 0; left: 0; right: 0;
  z-index: 60;
  height: 56px;
  padding: 0 16px;
  align-items: center;
  justify-content: space-between;
  background: var(--bg-mid);
  border-bottom: 1px solid var(--border-soft);
  backdrop-filter: blur(20px);
}

/* Sidebar links */
.sidebar-link {
  display: flex;
  align-items: center;
  gap: 10px;
  padding: 10px 12px;
  border-radius: 12px;
  font-weight: 500;
  font-size: 0.84rem;
  color: var(--text-muted);
  text-decoration: none;
  transition: all 0.2s ease;
  margin-bottom: 2px;
  white-space: nowrap;
  border: none;
  background: none;
  cursor: pointer;
  width: 100%;
  text-align: right;
  font-family: 'Tajawal', sans-serif;
}
.sidebar-link:hover {
  background: var(--glass);
  color: var(--text);
}
.sidebar-link.active {
  background: linear-gradient(135deg, var(--accent), var(--accent-deep));
  color: #fff;
  font-weight: 700;
  box-shadow: 0 4px 14px var(--glow-soft);
}
.badge-count {
  margin-right: auto;
  background: var(--accent);
  color: #fff;
  font-size: 0.65rem;
  font-weight: 800;
  padding: 2px 6px;
  border-radius: 10px;
  min-width: 20px;
  text-align: center;
}

/* Tables */
.table-wrap {
  width: 100%;
  overflow-x: auto;
  -webkit-overflow-scrolling: touch;
  border-radius: 16px;
}
.liquid-table {
  width: 100%;
  border-collapse: collapse;
  font-size: 0.85rem;
  min-width: 520px;
}
.liquid-table th {
  padding: 12px 14px;
  text-align: right;
  color: var(--text-muted);
  font-weight: 600;
  font-size: 0.78rem;
  border-bottom: 1px solid var(--border-soft);
  background: var(--glass2);
  white-space: nowrap;
  font-family: 'Tajawal', sans-serif;
}
.liquid-table td {
  padding: 13px 14px;
  border-bottom: 1px solid var(--border-soft);
  vertical-align: middle;
  font-family: 'Tajawal', sans-serif;
}
.liquid-table tr:last-child td { border-bottom: none; }
.liquid-table tr:hover td { background: var(--glass2); }

/* Modal */
.modal-overlay {
  position: fixed; inset: 0;
  background: rgba(0,0,0,0.72);
  backdrop-filter: blur(10px);
  z-index: 200;
  display: flex;
  align-items: center;
  justify-content: center;
  padding: 16px;
  overflow-y: auto;
}
.modal-box {
  background: var(--bg-surface);
  border: 1px solid var(--border);
  border-radius: 20px;
  width: 100%;
  max-width: 540px;
  max-height: 90vh;
  overflow-y: auto;
  padding: clamp(20px, 4vw, 32px);
  animation: modalIn 0.3s cubic-bezier(0.23,1,0.32,1);
}
@keyframes modalIn {
  from { opacity:0; transform: scale(0.92) translateY(20px); }
  to   { opacity:1; transform: scale(1) translateY(0); }
}

/* Stat cards */
.stat-card {
  background: var(--glass);
  border: 1px solid var(--border);
  border-radius: 16px;
  padding: 20px;
  display: flex;
  flex-direction: column;
  gap: 8px;
  text-decoration: none;
  color: var(--text);
  transition: all 0.3s ease;
  position: relative;
  overflow: hidden;
}
.stat-card::before {
  content: '';
  position: absolute;
  inset: 0;
  background: linear-gradient(135deg, rgba(255,255,255,0.04) 0%, transparent 60%);
  pointer-events: none;
}
.stat-card:hover {
  transform: translateY(-3px);
  border-color: var(--accent);
  box-shadow: 0 12px 40px var(--glow-soft);
}

/* Status pills */
.pill-new     { background:rgba(0,188,212,0.15);  color:#00BCD4; border:1px solid rgba(0,188,212,0.3);  padding:4px 10px; border-radius:20px; font-size:0.72rem; font-weight:700; white-space:nowrap; }
.pill-process { background:rgba(245,158,11,0.15); color:#F59E0B; border:1px solid rgba(245,158,11,0.3); padding:4px 10px; border-radius:20px; font-size:0.72rem; font-weight:700; white-space:nowrap; }
.pill-shipped { background:rgba(139,47,201,0.15); color:#9B4DCA; border:1px solid rgba(139,47,201,0.3); padding:4px 10px; border-radius:20px; font-size:0.72rem; font-weight:700; white-space:nowrap; }
.pill-done    { background:rgba(16,185,129,0.15); color:#10B981; border:1px solid rgba(16,185,129,0.3); padding:4px 10px; border-radius:20px; font-size:0.72rem; font-weight:700; white-space:nowrap; }
.pill-cancel  { background:rgba(239,68,68,0.15);  color:#EF4444; border:1px solid rgba(239,68,68,0.3);  padding:4px 10px; border-radius:20px; font-size:0.72rem; font-weight:700; white-space:nowrap; }

/* Grids */
.admin-grid-2 { display:grid; gap:16px; grid-template-columns:1fr; }
.admin-grid-4 { display:grid; gap:14px; grid-template-columns:repeat(2,1fr); }

@media (min-width: 640px) {
  .admin-grid-2 { grid-template-columns:repeat(2,1fr); }
}
@media (min-width: 1024px) {
  .admin-grid-4 { grid-template-columns:repeat(4,1fr); }
}

/* Mobile responsive */
@media (max-width: 1023px) {
  .admin-sidebar {
    transform: translateX(100%);
    box-shadow: none;
  }
  .admin-sidebar.open {
    transform: translateX(0);
    box-shadow: -20px 0 60px rgba(0,0,0,0.5);
  }
  .admin-main {
    margin-right: 0;
    padding-top: 72px;
  }
  .admin-topbar {
    display: flex;
  }
}

@media (min-width: 1024px) {
  .admin-topbar { display: none !important; }
}
ADMINCSS

# ============================================================
# 2. ADMIN SIDEBAR — Responsive with toggle
# ============================================================
cat > $CLIENT/pages/admin/AdminSidebar.tsx << 'SIDEBAR'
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
SIDEBAR

# ============================================================
# 3. ADMIN LAYOUT WRAPPER
# ============================================================
cat > $CLIENT/pages/admin/AdminLayout.tsx << 'LAYOUT'
import { useState } from 'react';
import { Menu, X } from 'lucide-react';
import AdminSidebar from './AdminSidebar';

interface Props { children: React.ReactNode; title?: string; }

export default function AdminLayout({ children, title }: Props) {
  const [sidebarOpen, setSidebarOpen] = useState(false);

  return (
    <div className="admin-wrap">
      {/* Mobile topbar */}
      <div className="admin-topbar">
        <span style={{ fontFamily: '"Cormorant Garamond",serif', fontSize: 15, fontWeight: 300, letterSpacing: '0.2em', color: 'var(--accent)', textTransform: 'uppercase' }}>
          VELVET CRUMBS
        </span>
        <button onClick={() => setSidebarOpen(!sidebarOpen)}
          style={{ background: 'none', border: 'none', cursor: 'pointer', color: 'var(--text)', padding: 4 }}>
          {sidebarOpen ? <X size={22} /> : <Menu size={22} />}
        </button>
      </div>

      {/* Sidebar */}
      <AdminSidebar open={sidebarOpen} onClose={() => setSidebarOpen(false)} />

      {/* Main */}
      <main className="admin-main">
        {title && (
          <div style={{ marginBottom: 24 }}>
            <h1 style={{ fontFamily: '"El Messiri",serif', fontSize: 'clamp(1.5rem,3vw,2rem)', fontWeight: 700, margin: 0 }}>
              {title}
            </h1>
          </div>
        )}
        {children}
      </main>
    </div>
  );
}
LAYOUT

# ============================================================
# 4. DASHBOARD — Updated with AdminLayout
# ============================================================
cat > $CLIENT/pages/admin/Dashboard.tsx << 'DASH'
import { useEffect, useState } from 'react';
import { Package, ShoppingBag, MessageSquare, AlertTriangle, TrendingUp, Users, DollarSign } from 'lucide-react';
import { motion } from 'framer-motion';
import { Link } from 'react-router-dom';
import AdminLayout from './AdminLayout';
import api from '../../lib/api';

export default function Dashboard() {
  const [stats, setStats] = useState<any>({});
  const username = localStorage.getItem('admin_username') || 'admin';

  useEffect(() => { api.get('/admin/stats').then(r => setStats(r.data)); }, []);

  const cards = [
    { label:'إجمالي المنتجات', val:stats.productsCount||0, icon:<Package size={22}/>, color:'var(--accent)', link:'/admin/products' },
    { label:'إجمالي الطلبات',  val:stats.ordersCount||0,   icon:<ShoppingBag size={22}/>, color:'#00BCD4', link:'/admin/orders' },
    { label:'الإيرادات',       val:`${(stats.totalRevenue||0).toFixed(0)} ﷼`, icon:<DollarSign size={22}/>, color:'#10B981', link:'/admin/reports' },
    { label:'العملاء',         val:stats.customersCount||0, icon:<Users size={22}/>, color:'#E91E63', link:'/admin/customers' },
    { label:'رسائل جديدة',    val:stats.messagesCount||0,  icon:<MessageSquare size={22}/>, color:'#F59E0B', link:'/admin/messages' },
    { label:'طلبات جديدة',    val:stats.newOrders||0,      icon:<TrendingUp size={22}/>, color:'#9B4DCA', link:'/admin/orders' },
    { label:'مبيعات اليوم',   val:`${(stats.todaySales||0).toFixed(0)} ﷼`, icon:<DollarSign size={22}/>, color:'#00BCD4', link:'/admin/reports' },
    { label:'نافد المخزون',   val:stats.outOfStock||0,     icon:<AlertTriangle size={22}/>, color:'#FF5722', link:'/admin/products' },
  ];

  const statusColor: any = { 'جديد':'#00BCD4','قيد التنفيذ':'#FF9800','تم الشحن':'#9B4DCA','مكتمل':'#4CAF50','ملغي':'#f44336' };

  return (
    <AdminLayout title={`مرحباً، ${username} 👋`}>
      {/* Stats */}
      <div className="admin-grid-4" style={{ marginBottom: 24 }}>
        {cards.map((c, i) => (
          <motion.div key={i} initial={{ opacity:0, y:20 }} animate={{ opacity:1, y:0 }} transition={{ delay:i*0.06 }}>
            <Link to={c.link} className="stat-card">
              <div style={{ display:'flex', alignItems:'center', justifyContent:'space-between' }}>
                <div style={{ color:c.color }}>{c.icon}</div>
                <div style={{ fontFamily:'"El Messiri",serif', fontSize:'1.8rem', fontWeight:900, color:c.color }}>{c.val}</div>
              </div>
              <div style={{ color:'var(--text-muted)', fontSize:'0.8rem', fontFamily:'Tajawal,sans-serif' }}>{c.label}</div>
            </Link>
          </motion.div>
        ))}
      </div>

      {/* Quick Actions */}
      <div className="glass-card" style={{ padding:20, marginBottom:20 }}>
        <h2 style={{ fontFamily:'"El Messiri",serif', fontSize:'1.1rem', fontWeight:700, marginBottom:14 }}>إجراءات سريعة</h2>
        <div style={{ display:'flex', flexWrap:'wrap', gap:10 }}>
          {[
            ['/admin/products','➕ منتج جديد'],
            ['/admin/banners','🖼️ تعديل البنرات'],
            ['/admin/orders','📦 الطلبات'],
            ['/admin/coupons','🏷️ كوبون جديد'],
            ['/admin/settings','⚙️ الإعدادات'],
          ].map(([to,label]) => (
            <Link key={to} to={to} className="accent-btn" style={{ fontSize:'0.82rem', padding:'8px 16px' }}>{label}</Link>
          ))}
        </div>
      </div>

      {/* Recent orders */}
      <div className="glass-card" style={{ overflow:'hidden' }}>
        <div style={{ padding:'16px 20px', borderBottom:'1px solid var(--border-soft)', display:'flex', justifyContent:'space-between', alignItems:'center' }}>
          <h2 style={{ fontFamily:'"El Messiri",serif', fontSize:'1.1rem', fontWeight:700, margin:0 }}>آخر الطلبات</h2>
          <Link to="/admin/orders" style={{ fontSize:'0.82rem', color:'var(--accent)', textDecoration:'none', fontFamily:'Tajawal,sans-serif' }}>عرض الكل ←</Link>
        </div>
        <div className="table-wrap">
          <table className="liquid-table">
            <thead><tr>
              <th>#</th><th>العميل</th><th>الإجمالي</th><th>الشحن</th><th>الحالة</th><th>التاريخ</th>
            </tr></thead>
            <tbody>
              {(stats.recentOrders||[]).length === 0 && (
                <tr><td colSpan={6} style={{ textAlign:'center', padding:32, color:'var(--text-muted)' }}>لا توجد طلبات بعد</td></tr>
              )}
              {(stats.recentOrders||[]).map((o:any) => (
                <tr key={o.id}>
                  <td style={{ color:'var(--accent)', fontWeight:700 }}>#{o.id}</td>
                  <td style={{ fontWeight:600 }}>{o.customer_name||'—'}</td>
                  <td style={{ color:'var(--accent)', fontWeight:700 }}>{o.total} ﷼</td>
                  <td style={{ fontSize:'0.8rem', color:'var(--text-muted)' }}>{o.shipping_company||'—'}</td>
                  <td><span style={{ background:`${statusColor[o.status]||'#666'}20`, color:statusColor[o.status]||'#666', border:`1px solid ${statusColor[o.status]||'#666'}40`, padding:'3px 10px', borderRadius:20, fontSize:'0.72rem', fontWeight:700, whiteSpace:'nowrap' }}>{o.status}</span></td>
                  <td style={{ color:'var(--text-dim)', fontSize:'0.78rem' }}>{o.created_at?.split('T')[0]}</td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      </div>
    </AdminLayout>
  );
}
DASH

# ============================================================
# 5. ADMIN ORDERS — With Saudi shipping companies + tracking
# ============================================================
cat > $CLIENT/pages/admin/AdminOrders.tsx << 'ORDERS'
import { useEffect, useState } from 'react';
import { ShoppingBag, Phone, Eye, X, Truck, ExternalLink, Copy, Check } from 'lucide-react';
import AdminLayout from './AdminLayout';
import api from '../../lib/api';
import toast from 'react-hot-toast';

const STATUS_COLORS: any = {
  'جديد':         '#00BCD4',
  'قيد التنفيذ': '#FF9800',
  'تم الشحن':    '#9B4DCA',
  'مكتمل':        '#4CAF50',
  'ملغي':         '#f44336',
};

// Saudi Shipping Companies with tracking URLs
const SAUDI_SHIPPING: any = {
  'أرامكس':     { url: 'https://www.aramex.com/track/results?ShipmentNumber=', color: '#FF6B00', logo: '🟠' },
  'SMSA':        { url: 'https://www.smsaexpress.com/track?trackingnumber=', color: '#CC0000', logo: '🔴' },
  'DHL':         { url: 'https://www.dhl.com/sa-ar/home/tracking.html?tracking-id=', color: '#FFCC00', logo: '🟡' },
  'سبل':         { url: 'https://www.sabeel.sa/track?trackingNumber=', color: '#28A745', logo: '🟢' },
  'ناقل':        { url: 'https://naqel.com.sa/track/?awb=', color: '#0066CC', logo: '🔵' },
  'الفرسان':     { url: 'https://www.alforsan.com.sa/tracking/?awb=', color: '#8B0000', logo: '🏇' },
  'J&T Express': { url: 'https://www.jtexpress.sa/index/query/gps.html?bills=', color: '#CC0000', logo: '📦' },
  'رسائل':       { url: 'https://rasaail.com/track?trackingNumber=', color: '#00ACC1', logo: '✉️' },
  'توصيل خاص':  { url: '', color: '#666', logo: '🏍️' },
};

export default function AdminOrders() {
  const [orders, setOrders] = useState<any[]>([]);
  const [filter, setFilter] = useState('الكل');
  const [selected, setSelected] = useState<any>(null);
  const [tracking, setTracking] = useState('');
  const [shippingCo, setShippingCo] = useState('');
  const [copied, setCopied] = useState(false);
  const [search, setSearch] = useState('');

  const load = () => api.get('/admin/orders').then(r => setOrders(Array.isArray(r.data) ? r.data : r.data.orders || []));
  useEffect(() => { load(); }, []);

  const updateStatus = async (id: number, status: string) => {
    await api.patch(`/admin/orders/${id}`, { status });
    toast.success('تم تحديث الحالة ✓', { className: 'liquid-toast' });
    load();
    if (selected?.id === id) setSelected({ ...selected, status });
  };

  const saveTracking = async () => {
    if (!selected) return;
    await api.patch(`/admin/orders/${selected.id}`, {
      tracking_number: tracking,
      shipping_company: shippingCo,
      status: 'تم الشحن',
    });
    toast.success('تم حفظ بيانات الشحن ✓', { className: 'liquid-toast' });
    setSelected({ ...selected, tracking_number: tracking, shipping_company: shippingCo, status: 'تم الشحن' });
    load();
  };

  const copyTracking = (num: string) => {
    navigator.clipboard.writeText(num);
    setCopied(true);
    setTimeout(() => setCopied(false), 2000);
    toast.success('تم نسخ رقم التتبع', { className: 'liquid-toast' });
  };

  const getTrackingUrl = (company: string, number: string) => {
    const co = SAUDI_SHIPPING[company];
    return co && co.url && number ? co.url + number : null;
  };

  const statuses = ['الكل', 'جديد', 'قيد التنفيذ', 'تم الشحن', 'مكتمل', 'ملغي'];

  const filtered = orders.filter(o => {
    const matchStatus = filter === 'الكل' || o.status === filter;
    const matchSearch = !search || o.customer_name?.includes(search) || o.customer_phone?.includes(search) || String(o.id).includes(search);
    return matchStatus && matchSearch;
  });

  return (
    <AdminLayout title="إدارة الطلبات">
      {/* Filters */}
      <div style={{ display: 'flex', gap: 8, flexWrap: 'wrap', marginBottom: 16 }}>
        {statuses.map(s => (
          <button key={s} onClick={() => setFilter(s)} style={{
            padding: '7px 14px', borderRadius: 50, fontSize: '0.82rem', fontWeight: 600,
            border: 'none', cursor: 'pointer', fontFamily: 'Tajawal,sans-serif',
            background: filter === s ? 'var(--accent)' : 'var(--glass)',
            color: filter === s ? '#fff' : 'var(--text-muted)',
            transition: 'all 0.2s',
          }}>
            {s}
            {s !== 'الكل' && <span style={{ marginRight: 4, opacity: 0.7 }}>({orders.filter(o => o.status === s).length})</span>}
          </button>
        ))}
      </div>

      {/* Search */}
      <div style={{ position: 'relative', marginBottom: 16 }}>
        <input placeholder="ابحث بالاسم أو الهاتف أو رقم الطلب..."
          value={search} onChange={e => setSearch(e.target.value)}
          style={{ paddingRight: 44 }} />
      </div>

      {/* Orders */}
      <div style={{ display: 'flex', flexDirection: 'column', gap: 10 }}>
        {filtered.length === 0 && (
          <div className="glass-card" style={{ padding: 48, textAlign: 'center', color: 'var(--text-muted)' }}>لا توجد طلبات</div>
        )}
        {filtered.map(o => {
          let items: any[] = [];
          try { items = JSON.parse(o.items_json || '[]'); } catch {}
          const co = SAUDI_SHIPPING[o.shipping_company];
          const trackingUrl = getTrackingUrl(o.shipping_company, o.tracking_number);

          return (
            <div key={o.id} className="glass-card" style={{ padding: '14px 16px' }}>
              <div style={{ display: 'flex', alignItems: 'flex-start', justifyContent: 'space-between', flexWrap: 'wrap', gap: 10 }}>
                <div style={{ flex: 1, minWidth: 0 }}>
                  <div style={{ display: 'flex', alignItems: 'center', gap: 10, flexWrap: 'wrap', marginBottom: 6 }}>
                    <span style={{ color: 'var(--accent)', fontWeight: 700, fontSize: '0.9rem' }}>#{o.id}</span>
                    <span style={{ fontWeight: 700, fontFamily: 'Tajawal,sans-serif' }}>{o.customer_name || 'غير محدد'}</span>
                    {o.customer_phone && (
                      <a href={`tel:${o.customer_phone}`} style={{ color: 'var(--text-muted)', fontSize: '0.8rem', textDecoration: 'none', display: 'flex', alignItems: 'center', gap: 3 }}>
                        <Phone size={12} />{o.customer_phone}
                      </a>
                    )}
                    <span style={{ background: `${STATUS_COLORS[o.status]||'#666'}20`, color: STATUS_COLORS[o.status]||'#666', border: `1px solid ${STATUS_COLORS[o.status]||'#666'}40`, padding: '3px 10px', borderRadius: 20, fontSize: '0.72rem', fontWeight: 700 }}>
                      {o.status}
                    </span>
                  </div>

                  <div style={{ display: 'flex', alignItems: 'center', gap: 16, flexWrap: 'wrap' }}>
                    <span style={{ color: 'var(--accent)', fontWeight: 900, fontSize: '1.1rem' }}>{o.total} ﷼</span>
                    <span style={{ color: 'var(--text-muted)', fontSize: '0.8rem' }}>{items.length} منتج</span>
                    <span style={{ color: 'var(--text-dim)', fontSize: '0.78rem' }}>{o.created_at?.split('T')[0]}</span>

                    {/* Shipping info */}
                    {o.shipping_company && (
                      <span style={{ display: 'flex', alignItems: 'center', gap: 4, fontSize: '0.8rem', color: co?.color || 'var(--text-muted)' }}>
                        {co?.logo} {o.shipping_company}
                      </span>
                    )}

                    {/* Tracking */}
                    {o.tracking_number && (
                      <div style={{ display: 'flex', alignItems: 'center', gap: 4 }}>
                        <span style={{ fontSize: '0.78rem', color: 'var(--text-muted)', fontFamily: 'monospace' }}>
                          {o.tracking_number}
                        </span>
                        <button onClick={() => copyTracking(o.tracking_number)}
                          style={{ background: 'none', border: 'none', cursor: 'pointer', color: 'var(--text-dim)', padding: 2 }}>
                          {copied ? <Check size={12} color="#4CAF50" /> : <Copy size={12} />}
                        </button>
                        {trackingUrl && (
                          <a href={trackingUrl} target="_blank" rel="noreferrer"
                            style={{ color: 'var(--accent)', display: 'flex', alignItems: 'center', gap: 2, fontSize: '0.75rem', textDecoration: 'none' }}>
                            <ExternalLink size={11} /> تتبع
                          </a>
                        )}
                      </div>
                    )}
                  </div>
                </div>

                <div style={{ display: 'flex', gap: 8, alignItems: 'center', flexShrink: 0 }}>
                  <button onClick={() => { setSelected(o); setTracking(o.tracking_number || ''); setShippingCo(o.shipping_company || ''); }}
                    style={{ display: 'flex', alignItems: 'center', gap: 5, padding: '7px 12px', borderRadius: 10, background: 'rgba(0,188,212,0.15)', color: '#00BCD4', border: 'none', cursor: 'pointer', fontSize: '0.82rem', fontFamily: 'Tajawal,sans-serif', fontWeight: 600 }}>
                    <Eye size={14} /> تفاصيل
                  </button>
                  <select value={o.status} onChange={e => updateStatus(o.id, e.target.value)}
                    style={{ fontSize: '0.8rem', padding: '6px 10px', borderRadius: 10, cursor: 'pointer', minWidth: 120 }}>
                    {['جديد', 'قيد التنفيذ', 'تم الشحن', 'مكتمل', 'ملغي'].map(s => <option key={s}>{s}</option>)}
                  </select>
                </div>
              </div>
            </div>
          );
        })}
      </div>

      {/* Order Detail Modal */}
      {selected && (
        <div className="modal-overlay" onClick={e => e.target === e.currentTarget && setSelected(null)}>
          <div className="modal-box" style={{ maxWidth: 580 }}>
            <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginBottom: 20 }}>
              <h2 style={{ fontFamily: '"El Messiri",serif', fontSize: '1.3rem', fontWeight: 700, margin: 0 }}>
                طلب #{selected.id}
              </h2>
              <button onClick={() => setSelected(null)} style={{ background: 'var(--glass2)', border: '1px solid var(--border-soft)', borderRadius: '50%', width: 32, height: 32, display: 'flex', alignItems: 'center', justifyContent: 'center', cursor: 'pointer', color: 'var(--text-muted)' }}>
                <X size={15} />
              </button>
            </div>

            {/* Customer info */}
            <div className="glass-sm" style={{ padding: 14, borderRadius: 12, marginBottom: 14 }}>
              <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: 10, fontFamily: 'Tajawal,sans-serif', fontSize: '0.875rem' }}>
                <div><span style={{ color: 'var(--text-muted)', fontSize: '0.78rem' }}>العميل</span><p style={{ fontWeight: 700, margin: '2px 0 0' }}>{selected.customer_name || '—'}</p></div>
                <div><span style={{ color: 'var(--text-muted)', fontSize: '0.78rem' }}>الهاتف</span><p style={{ fontWeight: 700, margin: '2px 0 0' }}>{selected.customer_phone || '—'}</p></div>
                <div><span style={{ color: 'var(--text-muted)', fontSize: '0.78rem' }}>المدينة</span><p style={{ fontWeight: 700, margin: '2px 0 0' }}>{selected.city || '—'}</p></div>
                <div><span style={{ color: 'var(--text-muted)', fontSize: '0.78rem' }}>طريقة الدفع</span><p style={{ fontWeight: 700, margin: '2px 0 0' }}>{selected.payment_method || 'cod'}</p></div>
                {selected.address && <div style={{ gridColumn: '1/-1' }}><span style={{ color: 'var(--text-muted)', fontSize: '0.78rem' }}>العنوان</span><p style={{ fontWeight: 600, margin: '2px 0 0', fontSize: '0.85rem' }}>{selected.address}</p></div>}
              </div>
            </div>

            {/* Items */}
            <div style={{ marginBottom: 14 }}>
              <h3 style={{ fontFamily: '"El Messiri",serif', fontWeight: 700, marginBottom: 10, fontSize: '0.95rem' }}>المنتجات</h3>
              <div style={{ display: 'flex', flexDirection: 'column', gap: 8 }}>
                {(() => { try { return JSON.parse(selected.items_json || '[]'); } catch { return []; } })().map((item: any, i: number) => (
                  <div key={i} className="glass-sm" style={{ padding: 10, borderRadius: 10, display: 'flex', alignItems: 'center', gap: 10 }}>
                    <img src={item.image_path} alt={item.name_ar} style={{ width: 44, height: 44, borderRadius: 8, objectFit: 'cover', flexShrink: 0 }}
                      onError={e => { (e.target as HTMLImageElement).src = 'https://picsum.photos/100/100?random=1'; }} />
                    <div style={{ flex: 1, minWidth: 0 }}>
                      <p style={{ fontWeight: 700, fontSize: '0.875rem', margin: 0, fontFamily: 'Tajawal,sans-serif', overflow: 'hidden', textOverflow: 'ellipsis', whiteSpace: 'nowrap' }}>{item.name_ar}</p>
                      <p style={{ color: 'var(--text-muted)', fontSize: '0.78rem', margin: '2px 0 0', fontFamily: 'Tajawal,sans-serif' }}>الكمية: {item.qty}</p>
                    </div>
                    <span style={{ fontWeight: 900, color: 'var(--accent)', fontFamily: '"El Messiri",serif', flexShrink: 0 }}>{(item.price * item.qty).toFixed(0)} ﷼</span>
                  </div>
                ))}
              </div>
            </div>

            {/* Total */}
            <div className="glass-sm" style={{ padding: '12px 16px', borderRadius: 12, display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginBottom: 16 }}>
              <span style={{ fontWeight: 700, fontFamily: 'Tajawal,sans-serif' }}>الإجمالي</span>
              <span style={{ fontFamily: '"El Messiri",serif', fontSize: '1.4rem', fontWeight: 900, color: 'var(--accent)' }}>{selected.total} ﷼</span>
            </div>

            {/* ── SHIPPING SECTION ── */}
            <div style={{ background: 'var(--glass)', border: '1px solid var(--border)', borderRadius: 14, padding: 16, marginBottom: 14 }}>
              <h3 style={{ fontFamily: '"El Messiri",serif', fontWeight: 700, marginBottom: 14, fontSize: '0.95rem', display: 'flex', alignItems: 'center', gap: 6 }}>
                <Truck size={16} color="var(--accent)" /> إدارة الشحن
              </h3>

              {/* Shipping company */}
              <div style={{ marginBottom: 10 }}>
                <label style={{ display: 'block', fontSize: 11, color: 'var(--text-muted)', marginBottom: 6, fontFamily: 'Tajawal,sans-serif' }}>شركة الشحن</label>
                <div style={{ display: 'grid', gridTemplateColumns: 'repeat(3,1fr)', gap: 6 }}>
                  {Object.entries(SAUDI_SHIPPING).map(([name, info]: [string, any]) => (
                    <button key={name} onClick={() => setShippingCo(name)} style={{
                      padding: '8px 6px', borderRadius: 8, border: `1.5px solid ${shippingCo === name ? info.color : 'var(--border-soft)'}`,
                      background: shippingCo === name ? `${info.color}20` : 'var(--glass2)',
                      cursor: 'pointer', fontFamily: 'Tajawal,sans-serif', fontSize: '0.78rem', fontWeight: shippingCo === name ? 700 : 500,
                      color: shippingCo === name ? info.color : 'var(--text-muted)',
                      transition: 'all 0.2s',
                    }}>
                      {info.logo} {name}
                    </button>
                  ))}
                </div>
              </div>

              {/* Tracking number */}
              <div style={{ marginBottom: 12 }}>
                <label style={{ display: 'block', fontSize: 11, color: 'var(--text-muted)', marginBottom: 6, fontFamily: 'Tajawal,sans-serif' }}>رقم التتبع</label>
                <div style={{ display: 'flex', gap: 8 }}>
                  <input placeholder="أدخل رقم التتبع..." value={tracking} onChange={e => setTracking(e.target.value)}
                    style={{ flex: 1, fontFamily: 'monospace', fontSize: '0.9rem' }} />
                  {tracking && (
                    <button onClick={() => copyTracking(tracking)} style={{ padding: '0 12px', borderRadius: 10, background: 'var(--glass2)', border: '1px solid var(--border)', cursor: 'pointer', color: 'var(--text-muted)' }}>
                      {copied ? <Check size={15} color="#4CAF50" /> : <Copy size={15} />}
                    </button>
                  )}
                </div>
              </div>

              {/* Track button */}
              {tracking && shippingCo && SAUDI_SHIPPING[shippingCo]?.url && (
                <a href={SAUDI_SHIPPING[shippingCo].url + tracking} target="_blank" rel="noreferrer"
                  style={{ display: 'flex', alignItems: 'center', gap: 6, padding: '8px 14px', borderRadius: 10, background: `${SAUDI_SHIPPING[shippingCo].color}20`, color: SAUDI_SHIPPING[shippingCo].color, border: `1px solid ${SAUDI_SHIPPING[shippingCo].color}40`, fontSize: '0.82rem', fontWeight: 700, textDecoration: 'none', marginBottom: 12, width: 'fit-content', fontFamily: 'Tajawal,sans-serif' }}>
                  <ExternalLink size={13} /> تتبع الشحنة الآن ←
                </a>
              )}

              <button onClick={saveTracking} className="accent-btn" style={{ width: '100%', justifyContent: 'center', fontSize: '0.9rem' }}>
                <Truck size={15} /> حفظ وتحديث حالة الشحن
              </button>
            </div>

            {/* Status update */}
            <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: 8 }}>
              {['قيد التنفيذ', 'مكتمل', 'ملغي'].map(s => (
                <button key={s} onClick={() => updateStatus(selected.id, s)} style={{
                  padding: '10px', borderRadius: 10, border: `1px solid ${STATUS_COLORS[s]}40`,
                  background: `${STATUS_COLORS[s]}15`, color: STATUS_COLORS[s],
                  cursor: 'pointer', fontSize: '0.85rem', fontWeight: 700, fontFamily: 'Tajawal,sans-serif',
                }}>
                  {s}
                </button>
              ))}
              {selected.customer_phone && (
                <a href={`https://wa.me/${selected.customer_phone}`} target="_blank" rel="noreferrer"
                  style={{ padding: '10px', borderRadius: 10, background: 'rgba(37,211,102,0.15)', color: '#25D366', border: '1px solid rgba(37,211,102,0.3)', fontSize: '0.85rem', fontWeight: 700, textDecoration: 'none', textAlign: 'center', fontFamily: 'Tajawal,sans-serif' }}>
                  📱 واتساب
                </a>
              )}
            </div>
          </div>
        </div>
      )}
    </AdminLayout>
  );
}
ORDERS

# ============================================================
# 6. UPDATE OTHER ADMIN PAGES to use AdminLayout
# ============================================================

# AdminProducts
sed -i 's/import AdminSidebar from .\/AdminSidebar.;/import AdminLayout from ".\/AdminLayout";/' $CLIENT/pages/admin/AdminProducts.tsx 2>/dev/null || true
sed -i 's/<div className="admin-wrap">.*<AdminSidebar \/>/<AdminLayout>/' $CLIENT/pages/admin/AdminProducts.tsx 2>/dev/null || true

# Quick fix — wrap all admin pages
for page in AdminCategories AdminBanners AdminMessages AdminSettings AdminTheme AdminShipping AdminCoupons AdminCustomers AdminReports; do
  FILE="$CLIENT/pages/admin/${page}.tsx"
  if [ -f "$FILE" ]; then
    # Replace old layout with AdminLayout
    sed -i "s/import AdminSidebar from '.\/AdminSidebar';//g" $FILE
    sed -i "s/from '.\/AdminSidebar';$//g" $FILE
    sed -i "s/<div className=\"admin-wrap\">/<>/" $FILE
    sed -i "s/<AdminSidebar \/>//" $FILE
    sed -i "s/<main className=\"admin-main\">//" $FILE
    sed -i "s/<\/main>/<\/>" $FILE
    sed -i "s/<\/div>$/<\/>/" $FILE
  fi
done

echo "✅ تم!"
echo ""
echo "شغّل:"
echo "cd /var/www/halawa-store/client && npm run build && cd .. && pm2 restart halawa-api"
