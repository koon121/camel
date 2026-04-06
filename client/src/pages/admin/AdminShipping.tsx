import { useEffect, useState } from 'react';
import { Plus, Edit2, Trash2, X, Truck } from 'lucide-react';
import toast from 'react-hot-toast';
import AdminLayout from './AdminLayout';
import api from '../../lib/api';

const EMPTY = { name_ar:'', name_en:'', logo:'🚚', cost:25, free_above:200, delivery_days:'2-5 أيام', active:true };

const PRESETS = [
  { name_ar:'أرامكس', name_en:'Aramex', logo:'🟠', cost:30, free_above:300, delivery_days:'2-3 أيام' },
  { name_ar:'SMSA Express', name_en:'SMSA', logo:'🔴', cost:25, free_above:250, delivery_days:'2-4 أيام' },
  { name_ar:'DHL Express', name_en:'DHL', logo:'🟡', cost:45, free_above:500, delivery_days:'1-2 أيام' },
  { name_ar:'FedEx', name_en:'FedEx', logo:'🟣', cost:40, free_above:400, delivery_days:'1-3 أيام' },
  { name_ar:'J&T Express', name_en:'J&T', logo:'📦', cost:20, free_above:200, delivery_days:'3-5 أيام' },
  { name_ar:'ناقل', name_en:'Naqel', logo:'🔵', cost:22, free_above:220, delivery_days:'2-4 أيام' },
  { name_ar:'سبل', name_en:'Sabeel', logo:'🟢', cost:18, free_above:180, delivery_days:'3-5 أيام' },
  { name_ar:'توصيل خاص', name_en:'Private', logo:'🏍️', cost:15, free_above:150, delivery_days:'نفس اليوم' },
];

export default function AdminShipping() {
  const [companies, setCompanies] = useState<any[]>([]);
  const [modal, setModal] = useState(false);
  const [form, setForm] = useState<any>(EMPTY);
  const [editing, setEditing] = useState<number|null>(null);

  const load = () => api.get('/admin/shipping').then(r => setCompanies(r.data)).catch(() => setCompanies([]));
  useEffect(() => { load(); }, []);

  const save = async () => {
    if (!form.name_ar) { toast.error('اسم الشركة مطلوب'); return; }
    try {
      if (editing) await api.put(`/admin/shipping/${editing}`, form);
      else await api.post('/admin/shipping', form);
      toast.success('تم الحفظ ✓', { className: 'liquid-toast' });
      setModal(false); load();
    } catch { toast.error('حدث خطأ'); }
  };

  const del = async (id: number) => {
    if (!confirm('حذف شركة الشحن؟')) return;
    await api.delete(`/admin/shipping/${id}`);
    toast.success('تم الحذف'); load();
  };

  const addPreset = async (p: any) => {
    await api.post('/admin/shipping', { ...p, active: true });
    toast.success(`تم إضافة ${p.name_ar} ✓`, { className: 'liquid-toast' });
    load();
  };

  return (
    <AdminLayout title="الشحن والتوصيل 🚚">
      {/* Quick add presets */}
      <div className="glass-card" style={{ padding: 16, marginBottom: 20 }}>
        <p style={{ fontFamily: 'Tajawal,sans-serif', fontSize: '0.85rem', color: 'var(--text-muted)', marginBottom: 12 }}>
          إضافة سريعة لشركات الشحن السعودية:
        </p>
        <div style={{ display: 'flex', flexWrap: 'wrap', gap: 8 }}>
          {PRESETS.map(p => (
            <button key={p.name_en} onClick={() => addPreset(p)} style={{
              display: 'flex', alignItems: 'center', gap: 6,
              padding: '7px 14px', borderRadius: 50, border: '1px solid var(--border)',
              background: 'var(--glass2)', cursor: 'pointer',
              fontFamily: 'Tajawal,sans-serif', fontSize: '0.82rem', color: 'var(--text)',
              transition: 'all 0.2s',
            }}>
              <span>{p.logo}</span> {p.name_ar}
            </button>
          ))}
        </div>
      </div>

      {/* Companies list */}
      <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginBottom: 16 }}>
        <p style={{ color: 'var(--text-muted)', fontSize: '0.85rem', fontFamily: 'Tajawal,sans-serif' }}>{companies.length} شركة مضافة</p>
        <button onClick={() => { setForm(EMPTY); setEditing(null); setModal(true); }} className="accent-btn" style={{ fontSize: '0.85rem', padding: '8px 16px' }}>
          <Plus size={14} /> إضافة يدوية
        </button>
      </div>

      <div style={{ display: 'grid', gridTemplateColumns: 'repeat(auto-fill,minmax(280px,1fr))', gap: 14 }}>
        {companies.length === 0 && (
          <div className="glass-card" style={{ padding: 32, textAlign: 'center', color: 'var(--text-muted)', gridColumn: '1/-1', fontFamily: 'Tajawal,sans-serif' }}>
            لا توجد شركات شحن — أضف من الأزرار أعلاه
          </div>
        )}
        {companies.map(c => (
          <div key={c.id} className="glass-card" style={{ padding: 16, opacity: c.active ? 1 : 0.5 }}>
            <div style={{ display: 'flex', alignItems: 'center', gap: 12, marginBottom: 12 }}>
              <span style={{ fontSize: 28 }}>{c.logo}</span>
              <div>
                <p style={{ fontWeight: 700, margin: 0, fontFamily: 'Tajawal,sans-serif' }}>{c.name_ar}</p>
                <p style={{ color: 'var(--text-muted)', fontSize: '0.75rem', margin: '2px 0 0', fontFamily: 'Tajawal,sans-serif' }}>{c.name_en}</p>
              </div>
              <span style={{ marginRight: 'auto', fontSize: '0.72rem', fontWeight: 700, padding: '3px 8px', borderRadius: 20, background: c.active ? 'rgba(16,185,129,0.15)' : 'rgba(239,68,68,0.15)', color: c.active ? '#10B981' : '#EF4444', fontFamily: 'Tajawal,sans-serif' }}>
                {c.active ? 'مفعّل' : 'معطّل'}
              </span>
            </div>
            <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: 8, marginBottom: 12, fontFamily: 'Tajawal,sans-serif', fontSize: '0.82rem' }}>
              <div style={{ background: 'var(--glass2)', padding: '8px 10px', borderRadius: 8 }}>
                <p style={{ color: 'var(--text-muted)', fontSize: '0.72rem', margin: '0 0 2px' }}>تكلفة الشحن</p>
                <p style={{ fontWeight: 700, margin: 0, color: 'var(--accent)' }}>{c.cost} ﷼</p>
              </div>
              <div style={{ background: 'var(--glass2)', padding: '8px 10px', borderRadius: 8 }}>
                <p style={{ color: 'var(--text-muted)', fontSize: '0.72rem', margin: '0 0 2px' }}>شحن مجاني فوق</p>
                <p style={{ fontWeight: 700, margin: 0 }}>{c.free_above} ﷼</p>
              </div>
              <div style={{ background: 'var(--glass2)', padding: '8px 10px', borderRadius: 8, gridColumn: '1/-1' }}>
                <p style={{ color: 'var(--text-muted)', fontSize: '0.72rem', margin: '0 0 2px' }}>مدة التوصيل</p>
                <p style={{ fontWeight: 600, margin: 0 }}>{c.delivery_days}</p>
              </div>
            </div>
            <div style={{ display: 'flex', gap: 8 }}>
              <button onClick={() => { setForm({ ...c, active: !!c.active }); setEditing(c.id); setModal(true); }}
                style={{ flex: 1, padding: '8px', borderRadius: 10, background: 'rgba(0,188,212,0.15)', color: '#00BCD4', border: 'none', cursor: 'pointer', fontSize: '0.82rem', fontWeight: 600, display: 'flex', alignItems: 'center', justifyContent: 'center', gap: 4, fontFamily: 'Tajawal,sans-serif' }}>
                <Edit2 size={13} /> تعديل
              </button>
              <button onClick={() => del(c.id)}
                style={{ padding: '8px 12px', borderRadius: 10, background: 'rgba(239,68,68,0.15)', color: '#EF4444', border: 'none', cursor: 'pointer' }}>
                <Trash2 size={13} />
              </button>
            </div>
          </div>
        ))}
      </div>

      {/* Modal */}
      {modal && (
        <div className="modal-overlay" onClick={e => e.target === e.currentTarget && setModal(false)}>
          <div className="modal-box">
            <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginBottom: 20 }}>
              <h2 style={{ fontFamily: '"El Messiri",serif', fontSize: '1.2rem', fontWeight: 700, margin: 0 }}>
                {editing ? 'تعديل شركة الشحن' : 'إضافة شركة شحن'}
              </h2>
              <button onClick={() => setModal(false)} style={{ background: 'var(--glass2)', border: '1px solid var(--border-soft)', borderRadius: '50%', width: 32, height: 32, display: 'flex', alignItems: 'center', justifyContent: 'center', cursor: 'pointer', color: 'var(--text-muted)' }}>
                <X size={15} />
              </button>
            </div>
            <div style={{ display: 'flex', flexDirection: 'column', gap: 14 }}>
              <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: 12 }}>
                <div>
                  <label style={{ display: 'block', fontSize: 11, color: 'var(--text-muted)', marginBottom: 6, fontFamily: 'Tajawal,sans-serif' }}>الاسم بالعربية *</label>
                  <input placeholder="أرامكس" value={form.name_ar} onChange={e => setForm({ ...form, name_ar: e.target.value })} />
                </div>
                <div>
                  <label style={{ display: 'block', fontSize: 11, color: 'var(--text-muted)', marginBottom: 6, fontFamily: 'Tajawal,sans-serif' }}>الاسم بالإنجليزية</label>
                  <input placeholder="Aramex" value={form.name_en || ''} onChange={e => setForm({ ...form, name_en: e.target.value })} />
                </div>
              </div>
              <div>
                <label style={{ display: 'block', fontSize: 11, color: 'var(--text-muted)', marginBottom: 6, fontFamily: 'Tajawal,sans-serif' }}>الأيقونة (إيموجي)</label>
                <input placeholder="🚚" value={form.logo} onChange={e => setForm({ ...form, logo: e.target.value })} />
              </div>
              <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: 12 }}>
                <div>
                  <label style={{ display: 'block', fontSize: 11, color: 'var(--text-muted)', marginBottom: 6, fontFamily: 'Tajawal,sans-serif' }}>تكلفة الشحن (﷼)</label>
                  <input type="number" value={form.cost} onChange={e => setForm({ ...form, cost: Number(e.target.value) })} />
                </div>
                <div>
                  <label style={{ display: 'block', fontSize: 11, color: 'var(--text-muted)', marginBottom: 6, fontFamily: 'Tajawal,sans-serif' }}>شحن مجاني فوق (﷼)</label>
                  <input type="number" value={form.free_above} onChange={e => setForm({ ...form, free_above: Number(e.target.value) })} />
                </div>
              </div>
              <div>
                <label style={{ display: 'block', fontSize: 11, color: 'var(--text-muted)', marginBottom: 6, fontFamily: 'Tajawal,sans-serif' }}>مدة التوصيل</label>
                <input placeholder="2-5 أيام" value={form.delivery_days} onChange={e => setForm({ ...form, delivery_days: e.target.value })} />
              </div>
              <label style={{ display: 'flex', alignItems: 'center', gap: 8, cursor: 'pointer', fontFamily: 'Tajawal,sans-serif', fontSize: '0.875rem' }}>
                <input type="checkbox" checked={!!form.active} onChange={e => setForm({ ...form, active: e.target.checked })} style={{ width: 'auto', accentColor: 'var(--accent)' }} />
                تفعيل شركة الشحن
              </label>
              <button onClick={save} className="accent-btn" style={{ width: '100%', justifyContent: 'center' }}>
                <Truck size={15} /> {editing ? 'حفظ التعديلات' : 'إضافة الشركة'}
              </button>
            </div>
          </div>
        </div>
      )}
    </AdminLayout>
  );
}
