#!/bin/bash
set -e
echo "🔧 تحديث لوحة التحكم الكاملة..."

BASE="/var/www/halawa-store"

# ============================================================
# ADMIN LOGIN PAGE
# ============================================================
cat > $BASE/client/src/pages/admin/Login.tsx << 'EOF'
import { useState } from 'react';
import { useNavigate } from 'react-router-dom';
import { motion } from 'framer-motion';
import { Lock, User, Eye, EyeOff } from 'lucide-react';
import toast from 'react-hot-toast';
import api from '../../lib/api';

export default function Login() {
  const [form, setForm] = useState({ username: '', password: '' });
  const [loading, setLoading] = useState(false);
  const [showPass, setShowPass] = useState(false);
  const navigate = useNavigate();

  const login = async () => {
    if (!form.username || !form.password) { toast.error('يرجى تعبئة جميع الحقول'); return; }
    setLoading(true);
    try {
      const r = await api.post('/admin/login', form);
      localStorage.setItem('admin_token', r.data.token);
      localStorage.setItem('admin_username', r.data.username);
      toast.success('مرحباً بك في لوحة التحكم 👋');
      navigate('/admin/dashboard');
    } catch {
      toast.error('اسم المستخدم أو كلمة المرور خاطئة');
    }
    setLoading(false);
  };

  return (
    <div className="min-h-screen flex items-center justify-center p-4" style={{ background: 'var(--bg-deep)' }}>
      {/* Background glow */}
      <div className="fixed inset-0 pointer-events-none" style={{
        background: 'radial-gradient(ellipse at 50% 50%, var(--glow) 0%, transparent 70%)'
      }} />
      <motion.div className="glass-card w-full max-w-md p-8 relative z-10"
        initial={{ scale: 0.9, opacity: 0, y: 20 }} animate={{ scale: 1, opacity: 1, y: 0 }}
        transition={{ duration: 0.5 }}>
        {/* Logo */}
        <div className="text-center mb-8">
          <div className="text-6xl mb-4">🍰</div>
          <h1 className="display-font text-2xl font-bold text-accent">حلويات الأصيل</h1>
          <p className="text-muted text-sm mt-2">لوحة تحكم المتجر</p>
        </div>
        {/* Form */}
        <div className="space-y-4">
          <div className="relative">
            <User className="absolute right-3 top-1/2 -translate-y-1/2 w-4 h-4 text-muted" />
            <input
              placeholder="اسم المستخدم"
              value={form.username}
              onChange={e => setForm({ ...form, username: e.target.value })}
              onKeyDown={e => e.key === 'Enter' && login()}
              style={{ paddingRight: '40px' }}
            />
          </div>
          <div className="relative">
            <Lock className="absolute right-3 top-1/2 -translate-y-1/2 w-4 h-4 text-muted" />
            <input
              type={showPass ? 'text' : 'password'}
              placeholder="كلمة المرور"
              value={form.password}
              onChange={e => setForm({ ...form, password: e.target.value })}
              onKeyDown={e => e.key === 'Enter' && login()}
              style={{ paddingRight: '40px', paddingLeft: '40px' }}
            />
            <button onClick={() => setShowPass(!showPass)}
              className="absolute left-3 top-1/2 -translate-y-1/2 text-muted hover:text-accent">
              {showPass ? <EyeOff className="w-4 h-4" /> : <Eye className="w-4 h-4" />}
            </button>
          </div>
          <button onClick={login} disabled={loading} className="accent-btn w-full justify-center text-base py-3">
            {loading ? (
              <span className="flex items-center gap-2 justify-center">
                <svg className="animate-spin w-4 h-4" viewBox="0 0 24 24" fill="none">
                  <circle className="opacity-25" cx="12" cy="12" r="10" stroke="currentColor" strokeWidth="4"/>
                  <path className="opacity-75" fill="currentColor" d="M4 12a8 8 0 018-8v8z"/>
                </svg>
                جاري الدخول...
              </span>
            ) : 'تسجيل الدخول'}
          </button>
        </div>
        <p className="text-center text-muted text-xs mt-6">
          © {new Date().getFullYear()} حلويات الأصيل — جميع الحقوق محفوظة
        </p>
      </motion.div>
    </div>
  );
}
EOF

# ============================================================
# ADMIN DASHBOARD
# ============================================================
cat > $BASE/client/src/pages/admin/Dashboard.tsx << 'EOF'
import { useEffect, useState } from 'react';
import { Package, ShoppingBag, MessageSquare, AlertTriangle, TrendingUp, Clock } from 'lucide-react';
import { motion } from 'framer-motion';
import { Link } from 'react-router-dom';
import AdminSidebar from './AdminSidebar';
import api from '../../lib/api';

export default function Dashboard() {
  const [stats, setStats] = useState<any>({});
  const username = localStorage.getItem('admin_username') || 'admin';

  useEffect(() => { api.get('/admin/stats').then(r => setStats(r.data)); }, []);

  const cards = [
    { label: 'إجمالي المنتجات', val: stats.productsCount || 0, icon: <Package className="w-6 h-6" />, color: 'var(--accent)', link: '/admin/products' },
    { label: 'إجمالي الطلبات', val: stats.ordersCount || 0, icon: <ShoppingBag className="w-6 h-6" />, color: '#00BCD4', link: '/admin/orders' },
    { label: 'رسائل جديدة', val: stats.messagesCount || 0, icon: <MessageSquare className="w-6 h-6" />, color: '#E91E63', link: '/admin/messages' },
    { label: 'منتجات نافدة', val: stats.outOfStock || 0, icon: <AlertTriangle className="w-6 h-6" />, color: '#FF5722', link: '/admin/products' },
  ];

  const statusColor: any = { 'جديد': '#00BCD4', 'قيد التجهيز': '#FF9800', 'تم التوصيل': '#4CAF50' };

  return (
    <div className="flex">
      <AdminSidebar />
      <main className="flex-1 me-60 p-8 min-h-screen">
        {/* Header */}
        <div className="mb-8">
          <h1 className="display-font text-3xl font-bold">مرحباً، {username} 👋</h1>
          <p className="text-muted mt-1 flex items-center gap-2">
            <Clock className="w-4 h-4" />
            {new Date().toLocaleDateString('ar-SA', { weekday: 'long', year: 'numeric', month: 'long', day: 'numeric' })}
          </p>
        </div>

        {/* Stats Cards */}
        <div className="grid grid-cols-2 lg:grid-cols-4 gap-4 mb-8">
          {cards.map((c, i) => (
            <motion.div key={i} initial={{ opacity: 0, y: 20 }} animate={{ opacity: 1, y: 0 }} transition={{ delay: i * 0.1 }}>
              <Link to={c.link} className="glass-card p-5 block hover:scale-105 transition-transform">
                <div className="flex items-center justify-between mb-3">
                  <div style={{ color: c.color }}>{c.icon}</div>
                  <div className="text-3xl font-black" style={{ color: c.color }}>{c.val}</div>
                </div>
                <div className="text-muted text-sm">{c.label}</div>
              </Link>
            </motion.div>
          ))}
        </div>

        {/* Quick Actions */}
        <div className="glass-card p-6 mb-6">
          <h2 className="display-font text-lg font-bold mb-4 flex items-center gap-2">
            <TrendingUp className="w-5 h-5 text-accent" /> إجراءات سريعة
          </h2>
          <div className="flex flex-wrap gap-3">
            <Link to="/admin/products" className="accent-btn text-sm py-2 px-4">➕ إضافة منتج</Link>
            <Link to="/admin/banners" className="outline-btn text-sm py-2 px-4">🖼️ تعديل البنرات</Link>
            <Link to="/admin/orders" className="outline-btn text-sm py-2 px-4">📦 الطلبات الجديدة</Link>
            <Link to="/admin/settings" className="outline-btn text-sm py-2 px-4">⚙️ إعدادات المتجر</Link>
          </div>
        </div>

        {/* Recent Orders */}
        <div className="glass-card p-6">
          <div className="flex items-center justify-between mb-4">
            <h2 className="display-font text-lg font-bold">آخر الطلبات</h2>
            <Link to="/admin/orders" className="text-accent text-sm hover:underline">عرض الكل ←</Link>
          </div>
          {(stats.recentOrders || []).length === 0 ? (
            <p className="text-muted text-center py-8">لا توجد طلبات بعد</p>
          ) : (
            <div className="overflow-x-auto">
              <table className="w-full text-sm">
                <thead>
                  <tr className="text-muted border-b" style={{ borderColor: 'var(--border)' }}>
                    <th className="pb-3 text-right">#</th>
                    <th className="pb-3 text-right">العميل</th>
                    <th className="pb-3 text-right">الإجمالي</th>
                    <th className="pb-3 text-right">الحالة</th>
                    <th className="pb-3 text-right">التاريخ</th>
                  </tr>
                </thead>
                <tbody>
                  {(stats.recentOrders || []).map((o: any) => (
                    <tr key={o.id} className="border-b hover:bg-white/5 transition-colors" style={{ borderColor: 'var(--border)' }}>
                      <td className="py-3 text-muted">#{o.id}</td>
                      <td className="py-3 font-bold">{o.customer_name || 'غير محدد'}</td>
                      <td className="py-3 font-bold text-accent">{o.total} ﷼</td>
                      <td className="py-3">
                        <span className="px-2 py-1 rounded-full text-xs font-bold text-white"
                          style={{ background: statusColor[o.status] || '#666' }}>
                          {o.status}
                        </span>
                      </td>
                      <td className="py-3 text-muted text-xs">{o.created_at?.split('T')[0]}</td>
                    </tr>
                  ))}
                </tbody>
              </table>
            </div>
          )}
        </div>
      </main>
    </div>
  );
}
EOF

# ============================================================
# ADMIN SETTINGS — COMPLETE
# ============================================================
cat > $BASE/client/src/pages/admin/AdminSettings.tsx << 'EOF'
import { useEffect, useState } from 'react';
import { Save, Store, Phone, MapPin, Clock, Share2, Lock } from 'lucide-react';
import toast from 'react-hot-toast';
import AdminSidebar from './AdminSidebar';
import api from '../../lib/api';

export default function AdminSettings() {
  const [form, setForm] = useState<any>({});
  const [passwords, setPasswords] = useState({ current: '', newPass: '', confirm: '' });
  const [saving, setSaving] = useState(false);
  const [savingPass, setSavingPass] = useState(false);

  useEffect(() => { api.get('/admin/settings').then(r => setForm(r.data)); }, []);

  const save = async () => {
    setSaving(true);
    await api.put('/admin/settings', form);
    toast.success('تم حفظ الإعدادات ✓');
    setSaving(false);
  };

  const changePassword = async () => {
    if (!passwords.newPass || passwords.newPass !== passwords.confirm) {
      toast.error('كلمة المرور الجديدة غير متطابقة'); return;
    }
    if (passwords.newPass.length < 6) { toast.error('كلمة المرور يجب أن تكون 6 أحرف على الأقل'); return; }
    setSavingPass(true);
    try {
      await api.post('/admin/change-password', { current: passwords.current, newPass: passwords.newPass });
      toast.success('تم تغيير كلمة المرور ✓');
      setPasswords({ current: '', newPass: '', confirm: '' });
    } catch { toast.error('كلمة المرور الحالية غير صحيحة'); }
    setSavingPass(false);
  };

  const f = (k: string) => ({
    value: form[k] || '',
    onChange: (e: any) => setForm({ ...form, [k]: e.target.value })
  });

  return (
    <div className="flex">
      <AdminSidebar />
      <main className="flex-1 me-60 p-8">
        <h1 className="display-font text-3xl font-bold mb-2">إعدادات المتجر</h1>
        <p className="text-muted mb-8">تحكم في جميع بيانات ومعلومات متجرك</p>

        <div className="space-y-6 max-w-3xl">
          {/* Store Identity */}
          <div className="glass-card p-6">
            <h2 className="display-font text-lg font-bold mb-4 flex items-center gap-2">
              <Store className="w-5 h-5 text-accent" /> هوية المتجر
            </h2>
            <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
              <div>
                <label className="block text-muted text-xs mb-1.5">اسم المتجر (عربي) *</label>
                <input placeholder="حلويات الأصيل" {...f('store_name_ar')} />
              </div>
              <div>
                <label className="block text-muted text-xs mb-1.5">اسم المتجر (إنجليزي)</label>
                <input placeholder="Al-Aseel Sweets" {...f('store_name_en')} />
              </div>
              <div className="md:col-span-2">
                <label className="block text-muted text-xs mb-1.5">الشعار / الوصف</label>
                <input placeholder="أرقى حلويات الجزيرة العربية" {...f('tagline_ar')} />
              </div>
            </div>
          </div>

          {/* Contact Info */}
          <div className="glass-card p-6">
            <h2 className="display-font text-lg font-bold mb-4 flex items-center gap-2">
              <Phone className="w-5 h-5 text-accent" /> معلومات التواصل
            </h2>
            <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
              <div>
                <label className="block text-muted text-xs mb-1.5">رقم واتساب (مع رمز الدولة)</label>
                <input placeholder="966500000000" {...f('whatsapp')} />
              </div>
              <div>
                <label className="block text-muted text-xs mb-1.5">رقم الهاتف</label>
                <input placeholder="0500000000" {...f('phone')} />
              </div>
              <div>
                <label className="block text-muted text-xs mb-1.5">حساب إنستغرام</label>
                <input placeholder="alaseel_sweets" {...f('instagram')} />
              </div>
              <div>
                <label className="block text-muted text-xs mb-1.5">حساب سناب شات</label>
                <input placeholder="alaseel" {...f('snapchat')} />
              </div>
            </div>
          </div>

          {/* Location */}
          <div className="glass-card p-6">
            <h2 className="display-font text-lg font-bold mb-4 flex items-center gap-2">
              <MapPin className="w-5 h-5 text-accent" /> الموقع وأوقات العمل
            </h2>
            <div className="space-y-4">
              <div>
                <label className="block text-muted text-xs mb-1.5">العنوان</label>
                <input placeholder="الرياض - حي النزهة - شارع الأمير سلطان" {...f('address')} />
              </div>
              <div>
                <label className="block text-muted text-xs mb-1.5 flex items-center gap-1">
                  <Clock className="w-3 h-3" /> ساعات العمل
                </label>
                <input placeholder="السبت - الخميس: 9 صباحاً - 11 مساءً" {...f('working_hours')} />
              </div>
              <div>
                <label className="block text-muted text-xs mb-1.5">رابط Google Maps</label>
                <input placeholder="https://maps.google.com/..." {...f('maps_url')} />
              </div>
            </div>
          </div>

          {/* Social */}
          <div className="glass-card p-6">
            <h2 className="display-font text-lg font-bold mb-4 flex items-center gap-2">
              <Share2 className="w-5 h-5 text-accent" /> روابط التواصل الاجتماعي
            </h2>
            <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
              <div>
                <label className="block text-muted text-xs mb-1.5">رابط تيك توك</label>
                <input placeholder="@alaseel" {...f('tiktok')} />
              </div>
              <div>
                <label className="block text-muted text-xs mb-1.5">رابط تويتر / X</label>
                <input placeholder="@alaseel_sweets" {...f('twitter')} />
              </div>
            </div>
          </div>

          {/* Save Button */}
          <button onClick={save} disabled={saving} className="accent-btn flex items-center gap-2 text-base px-8 py-3">
            <Save className="w-5 h-5" />
            {saving ? 'جاري الحفظ...' : 'حفظ جميع الإعدادات'}
          </button>

          {/* Change Password */}
          <div className="glass-card p-6">
            <h2 className="display-font text-lg font-bold mb-4 flex items-center gap-2">
              <Lock className="w-5 h-5 text-accent" /> تغيير كلمة المرور
            </h2>
            <div className="space-y-3 max-w-sm">
              <div>
                <label className="block text-muted text-xs mb-1.5">كلمة المرور الحالية</label>
                <input type="password" placeholder="••••••••"
                  value={passwords.current} onChange={e => setPasswords({ ...passwords, current: e.target.value })} />
              </div>
              <div>
                <label className="block text-muted text-xs mb-1.5">كلمة المرور الجديدة</label>
                <input type="password" placeholder="••••••••"
                  value={passwords.newPass} onChange={e => setPasswords({ ...passwords, newPass: e.target.value })} />
              </div>
              <div>
                <label className="block text-muted text-xs mb-1.5">تأكيد كلمة المرور</label>
                <input type="password" placeholder="••••••••"
                  value={passwords.confirm} onChange={e => setPasswords({ ...passwords, confirm: e.target.value })} />
              </div>
              <button onClick={changePassword} disabled={savingPass} className="accent-btn text-sm py-2 px-5">
                {savingPass ? 'جاري التغيير...' : 'تغيير كلمة المرور'}
              </button>
            </div>
          </div>
        </div>
      </main>
    </div>
  );
}
EOF

# ============================================================
# ADMIN ORDERS — COMPLETE
# ============================================================
cat > $BASE/client/src/pages/admin/AdminOrders.tsx << 'EOF'
import { useEffect, useState } from 'react';
import { ShoppingBag, Phone, Eye, X } from 'lucide-react';
import AdminSidebar from './AdminSidebar';
import api from '../../lib/api';
import toast from 'react-hot-toast';

const statusColors: any = {
  'جديد': { bg: '#00BCD4', text: '#fff' },
  'قيد التجهيز': { bg: '#FF9800', text: '#fff' },
  'تم التوصيل': { bg: '#4CAF50', text: '#fff' },
  'ملغي': { bg: '#f44336', text: '#fff' },
};

export default function AdminOrders() {
  const [orders, setOrders] = useState<any[]>([]);
  const [filter, setFilter] = useState('الكل');
  const [selected, setSelected] = useState<any>(null);

  const load = () => api.get('/admin/orders').then(r => setOrders(r.data));
  useEffect(() => { load(); }, []);

  const updateStatus = async (id: number, status: string) => {
    await api.patch(`/admin/orders/${id}`, { status });
    toast.success('تم تحديث الحالة ✓');
    load();
    if (selected?.id === id) setSelected({ ...selected, status });
  };

  const filtered = filter === 'الكل' ? orders : orders.filter(o => o.status === filter);

  return (
    <div className="flex">
      <AdminSidebar />
      <main className="flex-1 me-60 p-8">
        <div className="flex items-center justify-between mb-6">
          <div>
            <h1 className="display-font text-3xl font-bold">إدارة الطلبات</h1>
            <p className="text-muted text-sm mt-1">{orders.length} طلب إجمالي</p>
          </div>
          <ShoppingBag className="w-8 h-8 text-accent" />
        </div>

        {/* Filter tabs */}
        <div className="flex gap-2 mb-6 flex-wrap">
          {['الكل', 'جديد', 'قيد التجهيز', 'تم التوصيل', 'ملغي'].map(s => (
            <button key={s} onClick={() => setFilter(s)}
              className={`px-4 py-2 rounded-full text-sm font-bold transition-all ${filter === s ? 'text-white' : 'glass-card hover:border-accent'}`}
              style={filter === s ? { background: 'var(--accent)' } : {}}>
              {s}
              {s !== 'الكل' && <span className="mr-1 opacity-70">({orders.filter(o => o.status === s).length})</span>}
            </button>
          ))}
        </div>

        {/* Orders */}
        <div className="space-y-3">
          {filtered.length === 0 && (
            <div className="glass-card p-12 text-center text-muted">لا توجد طلبات</div>
          )}
          {filtered.map(o => {
            let items = [];
            try { items = JSON.parse(o.items_json || '[]'); } catch {}
            return (
              <div key={o.id} className="glass-card p-5">
                <div className="flex items-start justify-between gap-4">
                  <div className="flex-1">
                    <div className="flex items-center gap-3 mb-2 flex-wrap">
                      <span className="font-black text-accent">#{o.id}</span>
                      <span className="font-bold">{o.customer_name || 'غير محدد'}</span>
                      {o.customer_phone && (
                        <a href={`tel:${o.customer_phone}`} className="flex items-center gap-1 text-muted text-sm hover:text-accent">
                          <Phone className="w-3 h-3" />{o.customer_phone}
                        </a>
                      )}
                      <span className="px-2 py-0.5 rounded-full text-xs font-bold"
                        style={{ background: statusColors[o.status]?.bg || '#666', color: '#fff' }}>
                        {o.status}
                      </span>
                    </div>
                    <p className="text-muted text-xs mb-3">{o.created_at?.replace('T', ' ').split('.')[0]}</p>
                    <div className="flex items-center gap-4">
                      <span className="text-accent font-black text-lg">{o.total} ﷼</span>
                      <span className="text-muted text-sm">{items.length} منتج</span>
                    </div>
                  </div>
                  <div className="flex gap-2 flex-col sm:flex-row">
                    <button onClick={() => setSelected(o)}
                      className="flex items-center gap-1.5 px-3 py-2 rounded-xl bg-blue-500/20 text-blue-400 hover:bg-blue-500/30 text-sm font-medium">
                      <Eye className="w-3.5 h-3.5" />تفاصيل
                    </button>
                    <select value={o.status} onChange={e => updateStatus(o.id, e.target.value)}
                      className="text-xs py-2 px-3 rounded-xl cursor-pointer">
                      <option>جديد</option>
                      <option>قيد التجهيز</option>
                      <option>تم التوصيل</option>
                      <option>ملغي</option>
                    </select>
                  </div>
                </div>
              </div>
            );
          })}
        </div>
      </main>

      {/* Order Detail Modal */}
      {selected && (
        <div className="fixed inset-0 bg-black/75 z-50 flex items-center justify-center p-4"
          onClick={e => e.target === e.currentTarget && setSelected(null)}>
          <div className="glass-card w-full max-w-lg p-6 max-h-[90vh] overflow-y-auto">
            <div className="flex justify-between items-center mb-5">
              <h2 className="display-font text-xl font-bold">طلب #{selected.id}</h2>
              <button onClick={() => setSelected(null)} className="p-2 hover:bg-white/10 rounded-lg">
                <X className="w-4 h-4" />
              </button>
            </div>
            <div className="space-y-4">
              <div className="glass-card p-4 space-y-2">
                <p><span className="text-muted text-sm">العميل: </span><span className="font-bold">{selected.customer_name || '—'}</span></p>
                <p><span className="text-muted text-sm">الهاتف: </span><span className="font-bold">{selected.customer_phone || '—'}</span></p>
                <p><span className="text-muted text-sm">التاريخ: </span><span className="font-bold">{selected.created_at?.split('T')[0]}</span></p>
                <p><span className="text-muted text-sm">الحالة: </span>
                  <span className="px-2 py-0.5 rounded-full text-xs font-bold mr-1"
                    style={{ background: statusColors[selected.status]?.bg || '#666', color: '#fff' }}>
                    {selected.status}
                  </span>
                </p>
              </div>
              <div>
                <h3 className="font-bold mb-3">المنتجات المطلوبة:</h3>
                <div className="space-y-2">
                  {(() => { try { return JSON.parse(selected.items_json || '[]'); } catch { return []; } })().map((item: any, i: number) => (
                    <div key={i} className="glass-card p-3 flex items-center gap-3">
                      <img src={item.image_path} alt={item.name_ar} className="w-12 h-12 rounded-lg object-cover" />
                      <div className="flex-1">
                        <p className="font-bold text-sm">{item.name_ar}</p>
                        <p className="text-muted text-xs">الكمية: {item.qty}</p>
                      </div>
                      <p className="font-black text-accent">{item.price * item.qty} ﷼</p>
                    </div>
                  ))}
                </div>
              </div>
              <div className="flex justify-between items-center p-4 glass-card">
                <span className="font-bold text-lg">الإجمالي</span>
                <span className="font-black text-2xl text-accent">{selected.total} ﷼</span>
              </div>
              {selected.customer_phone && (
                <a href={`https://wa.me/${selected.customer_phone}`} target="_blank" rel="noreferrer"
                  className="accent-btn w-full justify-center">
                  📱 تواصل مع العميل عبر واتساب
                </a>
              )}
            </div>
          </div>
        </div>
      )}
    </div>
  );
}
EOF

# ============================================================
# ADMIN PRODUCTS — with image upload
# ============================================================
cat > $BASE/client/src/pages/admin/AdminProducts.tsx << 'EOF'
import { useEffect, useState } from 'react';
import { Plus, Edit2, Trash2, X, Upload, Search } from 'lucide-react';
import toast from 'react-hot-toast';
import AdminSidebar from './AdminSidebar';
import api from '../../lib/api';

const EMPTY = { name_ar: '', name_en: '', description_ar: '', price: '', category_id: '', image_path: '', badge: '', in_stock: true, featured: false };

export default function AdminProducts() {
  const [products, setProducts] = useState<any[]>([]);
  const [categories, setCategories] = useState<any[]>([]);
  const [modal, setModal] = useState(false);
  const [form, setForm] = useState<any>(EMPTY);
  const [editing, setEditing] = useState<number | null>(null);
  const [delConfirm, setDelConfirm] = useState<number | null>(null);
  const [uploading, setUploading] = useState(false);
  const [search, setSearch] = useState('');

  const load = () => api.get('/admin/products').then(r => setProducts(r.data));
  useEffect(() => { load(); api.get('/categories').then(r => setCategories(r.data)); }, []);

  const save = async () => {
    if (!form.name_ar || !form.price) { toast.error('الاسم العربي والسعر مطلوبان'); return; }
    if (editing) await api.put(`/admin/products/${editing}`, form);
    else await api.post('/admin/products', form);
    toast.success(editing ? 'تم التحديث ✓' : 'تم الإضافة ✓');
    setModal(false); load();
  };

  const del = async (id: number) => {
    await api.delete(`/admin/products/${id}`);
    toast.success('تم الحذف'); setDelConfirm(null); load();
  };

  const uploadImage = async (file: File) => {
    setUploading(true);
    const fd = new FormData(); fd.append('image', file);
    const r = await api.post('/admin/upload', fd, { headers: { 'Content-Type': 'multipart/form-data' } });
    setForm((f: any) => ({ ...f, image_path: r.data.path }));
    setUploading(false);
    toast.success('تم رفع الصورة ✓');
  };

  const filtered = products.filter(p => p.name_ar?.includes(search) || p.name_en?.includes(search));

  return (
    <div className="flex">
      <AdminSidebar />
      <main className="flex-1 me-60 p-8">
        <div className="flex items-center justify-between mb-6">
          <div>
            <h1 className="display-font text-3xl font-bold">إدارة المنتجات</h1>
            <p className="text-muted text-sm mt-1">{products.length} منتج</p>
          </div>
          <button onClick={() => { setForm(EMPTY); setEditing(null); setModal(true); }} className="accent-btn">
            <Plus className="w-4 h-4" /> إضافة منتج
          </button>
        </div>

        {/* Search */}
        <div className="relative mb-5">
          <Search className="absolute right-3 top-1/2 -translate-y-1/2 w-4 h-4 text-muted" />
          <input placeholder="ابحث عن منتج..." value={search} onChange={e => setSearch(e.target.value)}
            style={{ paddingRight: '40px' }} />
        </div>

        {/* Products Grid */}
        <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-4">
          {filtered.map(p => (
            <div key={p.id} className="glass-card overflow-hidden">
              <div className="relative h-40">
                <img src={p.image_path} alt={p.name_ar} className="w-full h-full object-cover"
                  onError={e => { (e.target as HTMLImageElement).src = 'https://picsum.photos/400/400?random=1'; }} />
                {p.badge && (
                  <span className="absolute top-2 right-2 px-2 py-0.5 rounded-full text-xs font-bold text-white"
                    style={{ background: 'var(--accent)' }}>{p.badge}</span>
                )}
                {!p.in_stock && (
                  <div className="absolute inset-0 bg-black/60 flex items-center justify-center">
                    <span className="text-red-400 font-bold">نافد</span>
                  </div>
                )}
              </div>
              <div className="p-4">
                <h3 className="font-bold mb-1 line-clamp-1">{p.name_ar}</h3>
                <p className="text-muted text-xs mb-2">{p.category_name || '—'}</p>
                <div className="flex items-center justify-between">
                  <span className="font-black text-accent">{p.price} ﷼</span>
                  <div className="flex gap-2">
                    <button onClick={() => { setForm({ ...p }); setEditing(p.id); setModal(true); }}
                      className="p-2 rounded-lg bg-blue-500/20 text-blue-400 hover:bg-blue-500/30">
                      <Edit2 className="w-3.5 h-3.5" />
                    </button>
                    <button onClick={() => setDelConfirm(p.id)}
                      className="p-2 rounded-lg bg-red-500/20 text-red-400 hover:bg-red-500/30">
                      <Trash2 className="w-3.5 h-3.5" />
                    </button>
                  </div>
                </div>
              </div>
            </div>
          ))}
        </div>
      </main>

      {/* ADD/EDIT MODAL */}
      {modal && (
        <div className="fixed inset-0 bg-black/75 z-50 flex items-center justify-center p-4 overflow-y-auto"
          onClick={e => e.target === e.currentTarget && setModal(false)}>
          <div className="glass-card w-full max-w-lg p-6 my-4">
            <div className="flex justify-between items-center mb-6">
              <h2 className="display-font text-xl font-bold">{editing ? 'تعديل منتج' : 'إضافة منتج جديد'}</h2>
              <button onClick={() => setModal(false)} className="p-2 hover:bg-white/10 rounded-lg"><X className="w-4 h-4" /></button>
            </div>
            <div className="space-y-3">
              <div className="grid grid-cols-2 gap-3">
                <div>
                  <label className="block text-muted text-xs mb-1">الاسم بالعربية *</label>
                  <input placeholder="اسم المنتج" value={form.name_ar} onChange={e => setForm({ ...form, name_ar: e.target.value })} />
                </div>
                <div>
                  <label className="block text-muted text-xs mb-1">الاسم بالإنجليزية</label>
                  <input placeholder="Product name" value={form.name_en} onChange={e => setForm({ ...form, name_en: e.target.value })} />
                </div>
              </div>
              <div>
                <label className="block text-muted text-xs mb-1">الوصف</label>
                <textarea rows={3} placeholder="وصف المنتج..." value={form.description_ar} onChange={e => setForm({ ...form, description_ar: e.target.value })} />
              </div>
              <div className="grid grid-cols-2 gap-3">
                <div>
                  <label className="block text-muted text-xs mb-1">السعر (ريال) *</label>
                  <input type="number" placeholder="0" value={form.price} onChange={e => setForm({ ...form, price: e.target.value })} />
                </div>
                <div>
                  <label className="block text-muted text-xs mb-1">الفئة</label>
                  <select value={form.category_id} onChange={e => setForm({ ...form, category_id: e.target.value })}>
                    <option value="">اختر الفئة</option>
                    {categories.map(c => <option key={c.id} value={c.id}>{c.icon} {c.name_ar}</option>)}
                  </select>
                </div>
              </div>

              {/* Image Upload */}
              <div>
                <label className="block text-muted text-xs mb-1">صورة المنتج</label>
                <input placeholder="رابط الصورة https://..." value={form.image_path || ''} onChange={e => setForm({ ...form, image_path: e.target.value })} />
                <div className="mt-2">
                  <label className="cursor-pointer inline-flex items-center gap-2 glass-card px-3 py-2 text-sm font-medium hover:border-accent transition-colors">
                    <Upload className="w-4 h-4 text-accent" />
                    {uploading ? 'جاري الرفع...' : 'رفع صورة من الجهاز'}
                    <input type="file" className="hidden" accept="image/*"
                      onChange={e => e.target.files?.[0] && uploadImage(e.target.files[0])} />
                  </label>
                </div>
                {form.image_path && (
                  <img src={form.image_path} alt="preview" className="mt-3 w-full h-36 object-cover rounded-xl"
                    onError={e => { (e.target as HTMLImageElement).style.display = 'none'; }} />
                )}
              </div>

              <div>
                <label className="block text-muted text-xs mb-1">الشارة</label>
                <select value={form.badge} onChange={e => setForm({ ...form, badge: e.target.value })}>
                  <option value="">بدون شارة</option>
                  <option value="جديد">🆕 جديد</option>
                  <option value="مميز">⭐ مميز</option>
                  <option value="نفاد">🔴 نفاد</option>
                </select>
              </div>

              <div className="flex gap-6">
                <label className="flex items-center gap-2 cursor-pointer">
                  <input type="checkbox" checked={!!form.in_stock} onChange={e => setForm({ ...form, in_stock: e.target.checked })} className="w-auto" />
                  <span className="text-sm">متوفر في المخزون</span>
                </label>
                <label className="flex items-center gap-2 cursor-pointer">
                  <input type="checkbox" checked={!!form.featured} onChange={e => setForm({ ...form, featured: e.target.checked })} className="w-auto" />
                  <span className="text-sm">منتج مميز</span>
                </label>
              </div>

              <button onClick={save} className="accent-btn w-full justify-center py-3">
                {editing ? '💾 حفظ التعديلات' : '✨ إضافة المنتج'}
              </button>
            </div>
          </div>
        </div>
      )}

      {/* DELETE CONFIRM */}
      {delConfirm && (
        <div className="fixed inset-0 bg-black/75 z-50 flex items-center justify-center p-4">
          <div className="glass-card p-6 max-w-sm w-full text-center">
            <div className="text-5xl mb-4">⚠️</div>
            <h3 className="display-font text-xl font-bold mb-2">تأكيد الحذف</h3>
            <p className="text-muted mb-6 text-sm">هل أنت متأكد؟ لا يمكن التراجع عن هذا الإجراء.</p>
            <div className="flex gap-3">
              <button onClick={() => del(delConfirm)} className="flex-1 py-3 rounded-xl font-bold text-white" style={{ background: '#f44336' }}>
                حذف نهائياً
              </button>
              <button onClick={() => setDelConfirm(null)} className="flex-1 py-3 glass-card font-bold">
                إلغاء
              </button>
            </div>
          </div>
        </div>
      )}
    </div>
  );
}
EOF

# ============================================================
# Add change-password endpoint to server
# ============================================================
cat >> $BASE/server/src/routes/admin.ts << 'PASSROUTE'

// Change Password
router.post('/change-password', async (req: any, res: any) => {
  const { current, newPass } = req.body;
  const db = getDb();
  const admin = db.prepare(`SELECT * FROM admins WHERE id=?`).get(req.admin.id) as any;
  if (!admin || !bcrypt.compareSync(current, admin.password_hash)) {
    db.close(); return res.status(400).json({ error: 'كلمة المرور الحالية غير صحيحة' });
  }
  const hash = bcrypt.hashSync(newPass, 10);
  db.prepare(`UPDATE admins SET password_hash=? WHERE id=?`).run(hash, req.admin.id);
  db.close();
  res.json({ success: true });
});
PASSROUTE

echo "✅ تم تحديث جميع الملفات!"
echo ""
echo "الآن شغّل على السيرفر:"
echo "cd /var/www/halawa-store/client && npm run build"
echo "pm2 restart halawa-api"
