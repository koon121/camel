#!/bin/bash
set -e
echo "📱 Bottom Nav + Shipping Integration..."

BASE="/var/www/halawa-store"
CLIENT="$BASE/client/src"

# ============================================================
# 1. BOTTOM NAVIGATION — Mobile
# ============================================================
cat > $CLIENT/components/BottomNav.tsx << 'EOF'
import { Link, useLocation } from 'react-router-dom';
import { Home, ShoppingBag, Grid3x3, ShoppingCart, User } from 'lucide-react';
import { useCartStore } from '../store/cartStore';
import { useAuthStore } from '../store/authStore';
import { useUIStore } from '../store/uiStore';

export default function BottomNav() {
  const location = useLocation();
  const cartCount = useCartStore(s => s.items).reduce((a, i) => a + i.qty, 0);
  const { isLoggedIn } = useAuthStore();
  const { openLogin } = useUIStore();

  const tabs = [
    { to: '/',         icon: <Home size={22}/>,        label: 'الرئيسية' },
    { to: '/products', icon: <Grid3x3 size={22}/>,      label: 'المنتجات' },
    { to: '/cart',     icon: <ShoppingBag size={22}/>,  label: 'السلة', badge: cartCount },
    { to: '/about',    icon: <ShoppingCart size={22}/>, label: 'من نحن' },
    { to: '/profile',  icon: <User size={22}/>,         label: 'حسابي', authRequired: true },
  ];

  return (
    <nav style={{
      position: 'fixed',
      bottom: 0, left: 0, right: 0,
      zIndex: 90,
      background: 'rgba(8,3,8,0.92)',
      backdropFilter: 'blur(24px)',
      WebkitBackdropFilter: 'blur(24px)',
      borderTop: '1px solid var(--border-soft)',
      display: 'flex',
      padding: '8px 0 max(8px, env(safe-area-inset-bottom))',
    }}>
      {tabs.map(tab => {
        const isActive = location.pathname === tab.to;
        const handleClick = (e: React.MouseEvent) => {
          if ((tab as any).authRequired && !isLoggedIn()) {
            e.preventDefault();
            openLogin();
          }
        };

        return (
          <Link
            key={tab.to}
            to={tab.to}
            onClick={handleClick}
            style={{
              flex: 1,
              display: 'flex',
              flexDirection: 'column',
              alignItems: 'center',
              gap: 3,
              textDecoration: 'none',
              color: isActive ? 'var(--accent)' : 'var(--text-dim)',
              position: 'relative',
              transition: 'all 0.2s',
              padding: '4px 0',
            }}
          >
            <div style={{ position: 'relative' }}>
              {tab.icon}
              {(tab as any).badge > 0 && (
                <span style={{
                  position: 'absolute',
                  top: -6, left: -6,
                  width: 16, height: 16,
                  borderRadius: '50%',
                  background: 'var(--accent)',
                  color: '#1A0C08',
                  fontSize: 9,
                  fontWeight: 900,
                  display: 'flex',
                  alignItems: 'center',
                  justifyContent: 'center',
                  fontFamily: 'Tajawal,sans-serif',
                }}>
                  {(tab as any).badge}
                </span>
              )}
            </div>
            <span style={{
              fontSize: 10,
              fontFamily: 'Tajawal,sans-serif',
              fontWeight: isActive ? 700 : 400,
            }}>
              {tab.label}
            </span>
            {isActive && (
              <span style={{
                position: 'absolute',
                top: 0,
                left: '50%',
                transform: 'translateX(-50%)',
                width: 24,
                height: 2,
                borderRadius: 2,
                background: 'var(--accent)',
              }}/>
            )}
          </Link>
        );
      })}
    </nav>
  );
}
EOF

# ============================================================
# 2. UPDATE APP.TSX — Add BottomNav + padding for mobile
# ============================================================
cat > $CLIENT/App.tsx << 'EOF'
import { Routes, Route, Navigate, useLocation } from 'react-router-dom';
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
  const token = localStorage.getItem('admin_token');
  return token ? <>{children}</> : <Navigate to="/admin/login" replace />;
}
const A = ({ c }: { c: React.ReactNode }) => <AdminRoute>{c}</AdminRoute>;

function StoreLayout({ children }: { children: React.ReactNode }) {
  return (
    <>
      <Navbar />
      <div style={{ paddingBottom: 72 }}>{children}</div>
      <Footer />
      <WhatsAppButton />
      <BottomNav />
    </>
  );
}

export default function App() {
  const { authModalOpen, authModalTab, closeAuth } = useUIStore();

  return (
    <>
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
          <Route path="/"            element={<StoreLayout><Home /></StoreLayout>} />
          <Route path="/products"    element={<StoreLayout><Products /></StoreLayout>} />
          <Route path="/products/:id" element={<StoreLayout><ProductDetail /></StoreLayout>} />
          <Route path="/cart"        element={<StoreLayout><Cart /></StoreLayout>} />
          <Route path="/about"       element={<StoreLayout><About /></StoreLayout>} />
          <Route path="/contact"     element={<StoreLayout><Contact /></StoreLayout>} />
          <Route path="/login"       element={<Navigate to="/" replace />} />
          <Route path="/register"    element={<Navigate to="/" replace />} />
          <Route path="/profile"     element={<StoreLayout><div style={{minHeight:'80vh',paddingTop:96,textAlign:'center',padding:24}}><h2>الملف الشخصي قريباً</h2></div></StoreLayout>} />
          <Route path="*"            element={<NotFound />} />
        </Routes>
      </AnimatePresence>
    </>
  );
}
EOF

# ============================================================
# 3. HIDE BOTTOM NAV on desktop + hide navbar on mobile bottom
# ============================================================
cat >> $CLIENT/index.css << 'BOTTOMCSS'

/* Bottom Nav — show only mobile */
@media (min-width: 768px) {
  nav[data-bottom-nav] { display: none !important; }
}

/* Hide desktop footer padding on mobile */
@media (max-width: 767px) {
  /* Navbar links hidden on mobile — bottom nav handles it */
  .nav-links { display: none !important; }
}
BOTTOMCSS

# ============================================================
# 4. ADMIN ORDERS — Saudi shipping full integration
# ============================================================
cat > $CLIENT/pages/admin/AdminOrders.tsx << 'ORDERSEOF'
import { useEffect, useState } from 'react';
import { Eye, X, Truck, ExternalLink, Copy, Check, Phone, Package } from 'lucide-react';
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

const SHIPPING_COS = [
  { id: 'aramex',  name: 'Aramex',     logo: '🟠', color: '#FF6B00', track: 'https://www.aramex.com/track/results?ShipmentNumber=' },
  { id: 'smsa',    name: 'SMSA',       logo: '🔴', color: '#CC0000', track: 'https://www.smsaexpress.com/track?trackingnumber=' },
  { id: 'dhl',     name: 'DHL',        logo: '🟡', color: '#FFCC00', track: 'https://www.dhl.com/sa-ar/home/tracking.html?tracking-id=' },
  { id: 'fedex',   name: 'FedEx',      logo: '🟣', color: '#4D148C', track: 'https://www.fedex.com/fedextrack/?tracknumbers=' },
  { id: 'jt',      name: 'J&T',        logo: '📦', color: '#CC0000', track: 'https://www.jtexpress.sa/index/query/gps.html?bills=' },
  { id: 'naqel',   name: 'ناقل',        logo: '🔵', color: '#0066CC', track: 'https://naqel.com.sa/track/?awb=' },
  { id: 'sabeel',  name: 'سبل',         logo: '🟢', color: '#28A745', track: 'https://www.sabeel.sa/track?trackingNumber=' },
  { id: 'zajil',   name: 'زاجل',        logo: '⚫', color: '#333',    track: 'https://www.zajil.com/tracking?trackid=' },
  { id: 'private', name: 'توصيل خاص',  logo: '🏍️', color: '#888',    track: '' },
];

export default function AdminOrders() {
  const [orders, setOrders] = useState<any[]>([]);
  const [filter, setFilter] = useState('الكل');
  const [search, setSearch] = useState('');
  const [selected, setSelected] = useState<any>(null);
  const [tracking, setTracking] = useState('');
  const [selCo, setSelCo] = useState('');
  const [copied, setCopied] = useState(false);
  const [saving, setSaving] = useState(false);

  const load = () => api.get('/admin/orders').then(r => {
    const data = r.data;
    setOrders(Array.isArray(data) ? data : (data.orders || []));
  });
  useEffect(() => { load(); }, []);

  const updateStatus = async (id: number, status: string) => {
    await api.patch(`/admin/orders/${id}`, { status });
    toast.success('تم تحديث الحالة ✓', { className: 'liquid-toast' });
    load();
    if (selected?.id === id) setSelected((s: any) => ({ ...s, status }));
  };

  const saveShipping = async () => {
    if (!selected || !tracking || !selCo) { toast.error('اختر الشركة وأدخل رقم التتبع'); return; }
    setSaving(true);
    const co = SHIPPING_COS.find(c => c.id === selCo);
    await api.patch(`/admin/orders/${selected.id}`, {
      tracking_number: tracking,
      shipping_company: co?.name,
      status: 'تم الشحن',
    });
    // Send WhatsApp notification to customer
    try {
      const settingsRes = await api.get('/settings/public');
      const trackUrl = co?.track ? co.track + tracking : '';
      if (selected.customer_phone) {
        const msg = `مرحباً ${selected.customer_name}،\n\nتم شحن طلبك رقم #${selected.id} 🎉\n\nشركة الشحن: ${co?.name}\nرقم التتبع: ${tracking}${trackUrl ? `\n\nتابع طلبك: ${trackUrl}` : ''}\n\nشكراً لتسوقك من Velvet Crumbs 🧁`;
        window.open(`https://wa.me/${selected.customer_phone}?text=${encodeURIComponent(msg)}`, '_blank');
      }
    } catch {}
    toast.success('تم حفظ الشحن وإرسال إشعار للعميل ✓', { className: 'liquid-toast' });
    setSelected((s: any) => ({ ...s, tracking_number: tracking, shipping_company: co?.name, status: 'تم الشحن' }));
    setSaving(false);
    load();
  };

  const copyText = (text: string) => {
    navigator.clipboard.writeText(text);
    setCopied(true);
    setTimeout(() => setCopied(false), 2000);
    toast.success('تم النسخ', { className: 'liquid-toast' });
  };

  const statuses = ['الكل', 'جديد', 'قيد التنفيذ', 'تم الشحن', 'مكتمل', 'ملغي'];

  const filtered = orders.filter(o => {
    const ms = filter === 'الكل' || o.status === filter;
    const mq = !search || [o.customer_name, o.customer_phone, String(o.id), o.tracking_number].some(v => v?.includes(search));
    return ms && mq;
  });

  const getCoInfo = (name: string) => SHIPPING_COS.find(c => c.name === name);

  return (
    <AdminLayout title="إدارة الطلبات 📦">
      {/* Status filters */}
      <div style={{ display: 'flex', gap: 8, flexWrap: 'wrap', marginBottom: 14 }}>
        {statuses.map(s => (
          <button key={s} onClick={() => setFilter(s)} style={{
            padding: '7px 14px', borderRadius: 50, fontSize: '0.82rem', fontWeight: 600,
            border: 'none', cursor: 'pointer', fontFamily: 'Tajawal,sans-serif', transition: 'all 0.2s',
            background: filter === s ? 'var(--accent)' : 'var(--glass)',
            color: filter === s ? '#fff' : 'var(--text-muted)',
          }}>
            {s}
            {s !== 'الكل' && <span style={{ marginRight: 4, opacity: 0.65, fontSize: '0.78rem' }}>({orders.filter(o => o.status === s).length})</span>}
          </button>
        ))}
      </div>

      {/* Search */}
      <input placeholder="🔍 ابحث بالاسم أو الهاتف أو رقم الطلب أو رقم التتبع..."
        value={search} onChange={e => setSearch(e.target.value)}
        style={{ marginBottom: 16, width: '100%', maxWidth: 480 }} />

      {/* Summary */}
      <div style={{ display: 'grid', gridTemplateColumns: 'repeat(auto-fit,minmax(120px,1fr))', gap: 10, marginBottom: 20 }}>
        {statuses.filter(s => s !== 'الكل').map(s => (
          <div key={s} onClick={() => setFilter(s)} style={{
            padding: '12px 14px', borderRadius: 12, cursor: 'pointer',
            background: `${STATUS_COLORS[s]}15`, border: `1px solid ${STATUS_COLORS[s]}30`,
            textAlign: 'center',
          }}>
            <div style={{ color: STATUS_COLORS[s], fontWeight: 900, fontSize: '1.4rem', fontFamily: '"El Messiri",serif' }}>
              {orders.filter(o => o.status === s).length}
            </div>
            <div style={{ color: STATUS_COLORS[s], fontSize: '0.75rem', fontWeight: 600, fontFamily: 'Tajawal,sans-serif' }}>{s}</div>
          </div>
        ))}
      </div>

      {/* Orders list */}
      <div style={{ display: 'flex', flexDirection: 'column', gap: 10 }}>
        {filtered.length === 0 && (
          <div className="glass-card" style={{ padding: 48, textAlign: 'center', color: 'var(--text-muted)', fontFamily: 'Tajawal,sans-serif' }}>
            لا توجد طلبات
          </div>
        )}
        {filtered.map(o => {
          let items: any[] = [];
          try { items = JSON.parse(o.items_json || '[]'); } catch {}
          const co = getCoInfo(o.shipping_company);

          return (
            <div key={o.id} className="glass-card" style={{ padding: '14px 16px' }}>
              <div style={{ display: 'flex', alignItems: 'flex-start', justifyContent: 'space-between', flexWrap: 'wrap', gap: 10 }}>
                <div style={{ flex: 1, minWidth: 200 }}>
                  {/* Row 1: ID + name + phone + status */}
                  <div style={{ display: 'flex', alignItems: 'center', gap: 8, flexWrap: 'wrap', marginBottom: 6 }}>
                    <span style={{ color: 'var(--accent)', fontWeight: 700 }}>#{o.id}</span>
                    <span style={{ fontWeight: 700, fontFamily: 'Tajawal,sans-serif' }}>{o.customer_name || '—'}</span>
                    {o.customer_phone && (
                      <a href={`https://wa.me/${o.customer_phone}`} target="_blank" rel="noreferrer"
                        style={{ color: '#25D366', fontSize: '0.78rem', textDecoration: 'none', display: 'flex', alignItems: 'center', gap: 2 }}>
                        <Phone size={11} />{o.customer_phone}
                      </a>
                    )}
                    <span style={{ background: `${STATUS_COLORS[o.status]||'#666'}20`, color: STATUS_COLORS[o.status]||'#666', border: `1px solid ${STATUS_COLORS[o.status]||'#666'}35`, padding: '3px 10px', borderRadius: 20, fontSize: '0.7rem', fontWeight: 700, whiteSpace: 'nowrap' }}>
                      {o.status}
                    </span>
                  </div>

                  {/* Row 2: total + items + date + shipping */}
                  <div style={{ display: 'flex', alignItems: 'center', gap: 12, flexWrap: 'wrap' }}>
                    <span style={{ color: 'var(--accent)', fontWeight: 900, fontFamily: '"El Messiri",serif', fontSize: '1.05rem' }}>{o.total} ﷼</span>
                    <span style={{ color: 'var(--text-muted)', fontSize: '0.78rem', fontFamily: 'Tajawal,sans-serif' }}>{items.length} منتج</span>
                    <span style={{ color: 'var(--text-dim)', fontSize: '0.75rem' }}>{o.created_at?.split('T')[0]}</span>

                    {/* Shipping company */}
                    {o.shipping_company && (
                      <span style={{ display: 'flex', alignItems: 'center', gap: 3, fontSize: '0.78rem', color: co?.color || 'var(--text-muted)', fontWeight: 600 }}>
                        {co?.logo} {o.shipping_company}
                      </span>
                    )}

                    {/* Tracking number */}
                    {o.tracking_number && (
                      <div style={{ display: 'flex', alignItems: 'center', gap: 5 }}>
                        <span style={{ fontSize: '0.75rem', color: 'var(--text-muted)', fontFamily: 'monospace' }}>
                          {o.tracking_number}
                        </span>
                        <button onClick={() => copyText(o.tracking_number)}
                          style={{ background: 'none', border: 'none', cursor: 'pointer', color: 'var(--text-dim)', padding: 2 }}>
                          {copied ? <Check size={11} color="#4CAF50" /> : <Copy size={11} />}
                        </button>
                        {co?.track && (
                          <a href={co.track + o.tracking_number} target="_blank" rel="noreferrer"
                            style={{ color: co.color, fontSize: '0.72rem', textDecoration: 'none', display: 'flex', alignItems: 'center', gap: 2, fontWeight: 700, fontFamily: 'Tajawal,sans-serif' }}>
                            <ExternalLink size={10} /> تتبع
                          </a>
                        )}
                      </div>
                    )}
                  </div>
                </div>

                {/* Actions */}
                <div style={{ display: 'flex', gap: 8, flexShrink: 0, alignItems: 'center' }}>
                  <button onClick={() => { setSelected(o); setTracking(o.tracking_number || ''); const c = SHIPPING_COS.find(x => x.name === o.shipping_company); setSelCo(c?.id || ''); }}
                    style={{ display: 'flex', alignItems: 'center', gap: 5, padding: '7px 12px', borderRadius: 10, background: 'rgba(0,188,212,0.15)', color: '#00BCD4', border: '1px solid rgba(0,188,212,0.25)', cursor: 'pointer', fontSize: '0.82rem', fontFamily: 'Tajawal,sans-serif', fontWeight: 600, whiteSpace: 'nowrap' }}>
                    <Eye size={13} /> تفاصيل
                  </button>
                  <select value={o.status} onChange={e => updateStatus(o.id, e.target.value)}
                    style={{ fontSize: '0.8rem', padding: '6px 10px', borderRadius: 10, cursor: 'pointer', minWidth: 110 }}>
                    {['جديد','قيد التنفيذ','تم الشحن','مكتمل','ملغي'].map(s => <option key={s}>{s}</option>)}
                  </select>
                </div>
              </div>
            </div>
          );
        })}
      </div>

      {/* ── ORDER DETAIL MODAL ── */}
      {selected && (
        <div className="modal-overlay" onClick={e => e.target === e.currentTarget && setSelected(null)}>
          <div className="modal-box" style={{ maxWidth: 600 }}>
            {/* Header */}
            <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginBottom: 20 }}>
              <h2 style={{ fontFamily: '"El Messiri",serif', fontSize: '1.2rem', fontWeight: 700, margin: 0 }}>
                طلب #{selected.id}
                <span style={{ marginRight: 10, background: `${STATUS_COLORS[selected.status]||'#666'}20`, color: STATUS_COLORS[selected.status]||'#666', padding: '3px 10px', borderRadius: 20, fontSize: '0.72rem', fontWeight: 700 }}>
                  {selected.status}
                </span>
              </h2>
              <button onClick={() => setSelected(null)} style={{ background: 'var(--glass2)', border: '1px solid var(--border-soft)', borderRadius: '50%', width: 32, height: 32, display: 'flex', alignItems: 'center', justifyContent: 'center', cursor: 'pointer', color: 'var(--text-muted)' }}>
                <X size={15} />
              </button>
            </div>

            {/* Customer */}
            <div style={{ background: 'var(--glass2)', border: '1px solid var(--border-soft)', borderRadius: 12, padding: 14, marginBottom: 14 }}>
              <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: 10, fontFamily: 'Tajawal,sans-serif', fontSize: '0.875rem' }}>
                {[
                  ['العميل', selected.customer_name],
                  ['الهاتف', selected.customer_phone],
                  ['المدينة', selected.city],
                  ['الدفع', selected.payment_method || 'cod'],
                ].map(([label, val]) => (
                  <div key={label}>
                    <span style={{ color: 'var(--text-muted)', fontSize: '0.75rem' }}>{label}</span>
                    <p style={{ fontWeight: 700, margin: '2px 0 0' }}>{val || '—'}</p>
                  </div>
                ))}
                {selected.address && (
                  <div style={{ gridColumn: '1/-1' }}>
                    <span style={{ color: 'var(--text-muted)', fontSize: '0.75rem' }}>العنوان</span>
                    <p style={{ fontWeight: 600, margin: '2px 0 0', fontSize: '0.85rem' }}>{selected.address}</p>
                  </div>
                )}
              </div>
            </div>

            {/* Items */}
            <div style={{ marginBottom: 14 }}>
              <h3 style={{ fontFamily: '"El Messiri",serif', fontWeight: 700, marginBottom: 8, fontSize: '0.9rem' }}>المنتجات المطلوبة</h3>
              <div style={{ display: 'flex', flexDirection: 'column', gap: 6, maxHeight: 200, overflowY: 'auto' }}>
                {(() => { try { return JSON.parse(selected.items_json || '[]'); } catch { return []; } })().map((item: any, i: number) => (
                  <div key={i} style={{ background: 'var(--glass2)', border: '1px solid var(--border-soft)', borderRadius: 10, padding: 10, display: 'flex', alignItems: 'center', gap: 10 }}>
                    <img src={item.image_path} alt={item.name_ar} style={{ width: 40, height: 40, borderRadius: 8, objectFit: 'cover', flexShrink: 0 }}
                      onError={e => { (e.target as HTMLImageElement).src = 'https://picsum.photos/80/80?random=1'; }} />
                    <div style={{ flex: 1, minWidth: 0, fontFamily: 'Tajawal,sans-serif' }}>
                      <p style={{ fontWeight: 700, fontSize: '0.85rem', margin: 0, overflow: 'hidden', textOverflow: 'ellipsis', whiteSpace: 'nowrap' }}>{item.name_ar}</p>
                      <p style={{ color: 'var(--text-muted)', fontSize: '0.75rem', margin: '2px 0 0' }}>x{item.qty}</p>
                    </div>
                    <span style={{ fontWeight: 900, color: 'var(--accent)', fontFamily: '"El Messiri",serif', flexShrink: 0 }}>{(item.price * item.qty).toFixed(0)} ﷼</span>
                  </div>
                ))}
              </div>
            </div>

            {/* Total */}
            <div style={{ background: 'var(--glass)', border: '1px solid var(--border)', borderRadius: 12, padding: '12px 16px', display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginBottom: 16 }}>
              <span style={{ fontWeight: 700, fontFamily: 'Tajawal,sans-serif' }}>الإجمالي</span>
              <span style={{ fontFamily: '"El Messiri",serif', fontSize: '1.5rem', fontWeight: 900, color: 'var(--accent)' }}>{selected.total} ﷼</span>
            </div>

            {/* ── SHIPPING SECTION ── */}
            <div style={{ background: 'var(--glass)', border: '1px solid var(--border)', borderRadius: 14, padding: 16, marginBottom: 14 }}>
              <h3 style={{ fontFamily: '"El Messiri",serif', fontWeight: 700, marginBottom: 14, fontSize: '0.95rem', display: 'flex', alignItems: 'center', gap: 6 }}>
                <Truck size={16} color="var(--accent)" /> شراء الشحن وتتبع الطلب
              </h3>

              {/* Company selection */}
              <p style={{ fontSize: '0.78rem', color: 'var(--text-muted)', marginBottom: 8, fontFamily: 'Tajawal,sans-serif' }}>اختر شركة الشحن</p>
              <div style={{ display: 'grid', gridTemplateColumns: 'repeat(3,1fr)', gap: 6, marginBottom: 14 }}>
                {SHIPPING_COS.map(co => (
                  <button key={co.id} onClick={() => setSelCo(co.id)} style={{
                    padding: '8px 6px', borderRadius: 10, cursor: 'pointer', fontFamily: 'Tajawal,sans-serif',
                    fontSize: '0.78rem', fontWeight: selCo === co.id ? 700 : 500, transition: 'all 0.2s',
                    border: `1.5px solid ${selCo === co.id ? co.color : 'var(--border-soft)'}`,
                    background: selCo === co.id ? `${co.color}18` : 'var(--glass2)',
                    color: selCo === co.id ? co.color : 'var(--text-muted)',
                    display: 'flex', flexDirection: 'column', alignItems: 'center', gap: 2,
                  }}>
                    <span style={{ fontSize: 16 }}>{co.logo}</span>
                    <span>{co.name}</span>
                  </button>
                ))}
              </div>

              {/* Purchase link */}
              {selCo && selCo !== 'private' && (
                <div style={{ marginBottom: 12 }}>
                  <p style={{ fontSize: '0.78rem', color: 'var(--text-muted)', marginBottom: 6, fontFamily: 'Tajawal,sans-serif' }}>شراء شحنة جديدة</p>
                  <div style={{ display: 'flex', gap: 6, flexWrap: 'wrap' }}>
                    {selCo === 'aramex' && <a href="https://www.aramex.com/sa/ar/create-shipment" target="_blank" rel="noreferrer" style={{ padding: '7px 14px', borderRadius: 10, background: '#FF6B0020', color: '#FF6B00', border: '1px solid #FF6B0040', fontSize: '0.8rem', fontWeight: 700, textDecoration: 'none', display: 'flex', alignItems: 'center', gap: 4, fontFamily: 'Tajawal,sans-serif' }}><ExternalLink size={12}/> شراء شحنة Aramex</a>}
                    {selCo === 'smsa'   && <a href="https://www.smsaexpress.com/sa/ar/shipping" target="_blank" rel="noreferrer" style={{ padding: '7px 14px', borderRadius: 10, background: '#CC000020', color: '#CC0000', border: '1px solid #CC000040', fontSize: '0.8rem', fontWeight: 700, textDecoration: 'none', display: 'flex', alignItems: 'center', gap: 4, fontFamily: 'Tajawal,sans-serif' }}><ExternalLink size={12}/> شراء شحنة SMSA</a>}
                    {selCo === 'dhl'    && <a href="https://www.dhl.com/sa-ar/home/express/shipping.html" target="_blank" rel="noreferrer" style={{ padding: '7px 14px', borderRadius: 10, background: '#FFCC0020', color: '#997700', border: '1px solid #FFCC0040', fontSize: '0.8rem', fontWeight: 700, textDecoration: 'none', display: 'flex', alignItems: 'center', gap: 4, fontFamily: 'Tajawal,sans-serif' }}><ExternalLink size={12}/> شراء شحنة DHL</a>}
                    {selCo === 'fedex'  && <a href="https://www.fedex.com/ar-sa/shipping.html" target="_blank" rel="noreferrer" style={{ padding: '7px 14px', borderRadius: 10, background: '#4D148C20', color: '#4D148C', border: '1px solid #4D148C40', fontSize: '0.8rem', fontWeight: 700, textDecoration: 'none', display: 'flex', alignItems: 'center', gap: 4, fontFamily: 'Tajawal,sans-serif' }}><ExternalLink size={12}/> شراء شحنة FedEx</a>}
                    {selCo === 'naqel'  && <a href="https://naqel.com.sa/sa/en/create-shipment" target="_blank" rel="noreferrer" style={{ padding: '7px 14px', borderRadius: 10, background: '#0066CC20', color: '#0066CC', border: '1px solid #0066CC40', fontSize: '0.8rem', fontWeight: 700, textDecoration: 'none', display: 'flex', alignItems: 'center', gap: 4, fontFamily: 'Tajawal,sans-serif' }}><ExternalLink size={12}/> شراء شحنة ناقل</a>}
                    {selCo === 'jt'     && <a href="https://www.jtexpress.sa" target="_blank" rel="noreferrer" style={{ padding: '7px 14px', borderRadius: 10, background: '#CC000020', color: '#CC0000', border: '1px solid #CC000040', fontSize: '0.8rem', fontWeight: 700, textDecoration: 'none', display: 'flex', alignItems: 'center', gap: 4, fontFamily: 'Tajawal,sans-serif' }}><ExternalLink size={12}/> شراء شحنة J&T</a>}
                  </div>
                  <p style={{ fontSize: '0.72rem', color: 'var(--text-dim)', marginTop: 6, fontFamily: 'Tajawal,sans-serif' }}>
                    💡 بعد شراء الشحنة، أدخل رقم التتبع أدناه
                  </p>
                </div>
              )}

              {/* Tracking number input */}
              <div style={{ marginBottom: 12 }}>
                <p style={{ fontSize: '0.78rem', color: 'var(--text-muted)', marginBottom: 6, fontFamily: 'Tajawal,sans-serif' }}>رقم التتبع</p>
                <div style={{ display: 'flex', gap: 8 }}>
                  <input
                    placeholder="أدخل رقم التتبع من شركة الشحن..."
                    value={tracking}
                    onChange={e => setTracking(e.target.value)}
                    style={{ flex: 1, fontFamily: 'monospace', fontSize: '0.9rem' }}
                  />
                  {tracking && (
                    <button onClick={() => copyText(tracking)} style={{ padding: '0 12px', borderRadius: 10, background: 'var(--glass2)', border: '1px solid var(--border)', cursor: 'pointer', color: 'var(--text-muted)' }}>
                      {copied ? <Check size={14} color="#4CAF50" /> : <Copy size={14} />}
                    </button>
                  )}
                </div>
              </div>

              {/* Track now button */}
              {tracking && selCo && selCo !== 'private' && (
                <a href={SHIPPING_COS.find(c => c.id === selCo)?.track + tracking} target="_blank" rel="noreferrer"
                  style={{ display: 'inline-flex', alignItems: 'center', gap: 6, padding: '8px 14px', borderRadius: 10, fontSize: '0.82rem', fontWeight: 700, textDecoration: 'none', marginBottom: 12, fontFamily: 'Tajawal,sans-serif', background: `${SHIPPING_COS.find(c=>c.id===selCo)?.color}18`, color: SHIPPING_COS.find(c=>c.id===selCo)?.color, border: `1px solid ${SHIPPING_COS.find(c=>c.id===selCo)?.color}35` }}>
                  <Package size={13} /> تتبع الشحنة الآن ←
                </a>
              )}

              {/* Save button */}
              <button onClick={saveShipping} disabled={saving || !tracking || !selCo}
                className="accent-btn" style={{ width: '100%', justifyContent: 'center', fontSize: '0.9rem' }}>
                <Truck size={15} />
                {saving ? 'جاري الحفظ...' : 'حفظ الشحن + إشعار العميل واتساب 📱'}
              </button>
            </div>

            {/* Status quick actions */}
            <div style={{ display: 'grid', gridTemplateColumns: 'repeat(2,1fr)', gap: 8 }}>
              {['قيد التنفيذ','مكتمل','ملغي'].map(s => (
                <button key={s} onClick={() => updateStatus(selected.id, s)} style={{
                  padding: '10px', borderRadius: 10, cursor: 'pointer', fontSize: '0.85rem', fontWeight: 700, fontFamily: 'Tajawal,sans-serif',
                  background: `${STATUS_COLORS[s]}15`, color: STATUS_COLORS[s], border: `1px solid ${STATUS_COLORS[s]}35`,
                }}>
                  {s}
                </button>
              ))}
              {selected.customer_phone && (
                <a href={`https://wa.me/${selected.customer_phone}`} target="_blank" rel="noreferrer"
                  style={{ padding: '10px', borderRadius: 10, background: 'rgba(37,211,102,0.15)', color: '#25D366', border: '1px solid rgba(37,211,102,0.3)', fontSize: '0.85rem', fontWeight: 700, textDecoration: 'none', textAlign: 'center', fontFamily: 'Tajawal,sans-serif' }}>
                  📱 تواصل واتساب
                </a>
              )}
            </div>
          </div>
        </div>
      )}
    </AdminLayout>
  );
}
ORDERSEOF

echo "✅ تم!"
echo ""
echo "شغّل:"
echo "cd /var/www/halawa-store/client && npm run build && cd .. && pm2 restart halawa-api"
