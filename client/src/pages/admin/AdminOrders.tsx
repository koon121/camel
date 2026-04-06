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
