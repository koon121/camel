import { useEffect, useState } from 'react';
import { Plus, Edit2, Trash2, X, Eye, EyeOff } from 'lucide-react';
import toast from 'react-hot-toast';
import AdminSidebar from './AdminSidebar';
import api from '../../lib/api';

const EMPTY = { title_ar: '', subtitle_ar: '', image_path: '', link: '/products', text_position: 'start', sort_order: 0, active: true };

export default function AdminBanners() {
  const [banners, setBanners] = useState<any[]>([]);
  const [modal, setModal] = useState(false);
  const [form, setForm] = useState<any>(EMPTY);
  const [editing, setEditing] = useState<number | null>(null);
  const [uploading, setUploading] = useState(false);

  const load = () => api.get('/admin/banners').then(r => setBanners(r.data));
  useEffect(() => { load(); }, []);

  const save = async () => {
    if (!form.title_ar) { toast.error('العنوان مطلوب'); return; }
    if (editing) await api.put(`/admin/banners/${editing}`, form);
    else await api.post('/admin/banners', form);
    toast.success('تم الحفظ ✓'); setModal(false); load();
  };

  const del = async (id: number) => {
    if (!confirm('حذف هذا البنر؟')) return;
    await api.delete(`/admin/banners/${id}`); toast.success('تم الحذف'); load();
  };

  const toggleActive = async (b: any) => {
    await api.put(`/admin/banners/${b.id}`, { ...b, active: !b.active });
    toast.success(b.active ? 'تم الإخفاء' : 'تم الإظهار'); load();
  };

  const uploadFile = async (file: File) => {
    setUploading(true);
    const fd = new FormData(); fd.append('image', file);
    const r = await api.post('/admin/upload', fd, { headers: { 'Content-Type': 'multipart/form-data' } });
    setForm((f: any) => ({ ...f, image_path: r.data.path }));
    setUploading(false);
    toast.success('تم رفع الصورة');
  };

  return (
    <div className="flex">
      <AdminSidebar />
      <main className="flex-1 me-64 p-8">
        <div className="flex items-center justify-between mb-8">
          <div>
            <h1 className="display-font text-3xl font-bold">إدارة البنرات</h1>
            <p className="text-muted text-sm mt-1">تحكم في بنرات الصفحة الرئيسية — النص والصورة والرابط</p>
          </div>
          <button onClick={() => { setForm(EMPTY); setEditing(null); setModal(true); }} className="accent-btn">
            <Plus className="w-4 h-4" /> إضافة بنر
          </button>
        </div>

        {/* Banners list */}
        <div className="space-y-4">
          {banners.map((b) => (
            <div key={b.id} className={`glass-card overflow-hidden flex flex-col md:flex-row ${!b.active ? 'opacity-50' : ''}`}>
              {/* Preview */}
              <div className="relative w-full md:w-72 h-40 flex-shrink-0">
                <img src={b.image_path} alt={b.title_ar} className="w-full h-full object-cover"
                  onError={e => { (e.target as HTMLImageElement).src = `https://picsum.photos/seed/bnn${b.id}/400/200`; }} />
                <div className="absolute inset-0 bg-black/40 flex items-center p-4">
                  <div>
                    <p className="display-font font-bold text-white text-lg leading-tight">{b.title_ar}</p>
                    {b.subtitle_ar && <p className="text-white/70 text-xs mt-1">{b.subtitle_ar}</p>}
                  </div>
                </div>
                <span className="absolute top-2 right-2 text-xs px-2 py-0.5 rounded-full font-bold"
                  style={{ background: b.active ? 'var(--accent)' : '#666', color: '#fff' }}>
                  {b.active ? 'مفعّل' : 'مخفي'}
                </span>
              </div>
              {/* Info + Actions */}
              <div className="flex-1 p-5 flex flex-col justify-between">
                <div className="grid grid-cols-3 gap-3 text-sm">
                  <div><p className="text-muted text-xs mb-1">الرابط</p><p className="font-medium truncate">{b.link}</p></div>
                  <div><p className="text-muted text-xs mb-1">موضع النص</p><p className="font-medium">{{ start:'يمين', end:'يسار', center:'وسط' }[b.text_position] || b.text_position}</p></div>
                  <div><p className="text-muted text-xs mb-1">الترتيب</p><p className="font-medium">#{b.sort_order}</p></div>
                </div>
                <div className="flex gap-2 mt-4">
                  <button onClick={() => { setForm({...b, active: !!b.active}); setEditing(b.id); setModal(true); }}
                    className="flex items-center gap-1.5 px-3 py-2 rounded-xl bg-blue-500/20 text-blue-400 hover:bg-blue-500/30 text-sm font-medium">
                    <Edit2 className="w-3.5 h-3.5"/>تعديل
                  </button>
                  <button onClick={() => toggleActive(b)}
                    className="flex items-center gap-1.5 px-3 py-2 rounded-xl bg-yellow-500/20 text-yellow-400 hover:bg-yellow-500/30 text-sm font-medium">
                    {b.active ? <><EyeOff className="w-3.5 h-3.5"/>إخفاء</> : <><Eye className="w-3.5 h-3.5"/>إظهار</>}
                  </button>
                  <button onClick={() => del(b.id)}
                    className="flex items-center gap-1.5 px-3 py-2 rounded-xl bg-red-500/20 text-red-400 hover:bg-red-500/30 text-sm font-medium">
                    <Trash2 className="w-3.5 h-3.5"/>حذف
                  </button>
                </div>
              </div>
            </div>
          ))}
          {banners.length === 0 && (
            <div className="glass-card p-12 text-center text-muted">لا توجد بنرات بعد — أضف بنرك الأول!</div>
          )}
        </div>
      </main>

      {/* MODAL */}
      {modal && (
        <div className="fixed inset-0 bg-black/75 z-50 flex items-center justify-center p-4 overflow-y-auto"
          onClick={e => e.target === e.currentTarget && setModal(false)}>
          <div className="glass-card w-full max-w-xl p-6 my-4">
            <div className="flex justify-between items-center mb-6">
              <h2 className="display-font text-xl font-bold">{editing ? 'تعديل البنر' : 'إضافة بنر جديد'}</h2>
              <button onClick={() => setModal(false)} className="p-2 hover:bg-white/10 rounded-lg"><X className="w-4 h-4"/></button>
            </div>
            <div className="space-y-4">
              <div>
                <label className="block text-muted text-xs mb-1.5">العنوان الرئيسي *</label>
                <input placeholder="مثال: الهدايا الفاخرة" value={form.title_ar} onChange={e => setForm({...form, title_ar: e.target.value})} />
              </div>
              <div>
                <label className="block text-muted text-xs mb-1.5">العنوان الفرعي</label>
                <input placeholder="مثال: اكتشف تشكيلتنا الحصرية" value={form.subtitle_ar||''} onChange={e => setForm({...form, subtitle_ar: e.target.value})} />
              </div>

              {/* Image URL or Upload */}
              <div>
                <label className="block text-muted text-xs mb-1.5">صورة البنر</label>
                <input placeholder="رابط الصورة https://..." value={form.image_path||''} onChange={e => setForm({...form, image_path: e.target.value})} />
                <div className="mt-2 flex items-center gap-2">
                  <label className="cursor-pointer glass-card px-3 py-2 text-xs font-bold hover:border-accent transition-colors">
                    {uploading ? 'جاري الرفع...' : '📁 رفع صورة'}
                    <input type="file" className="hidden" accept="image/*" onChange={e => e.target.files?.[0] && uploadFile(e.target.files[0])} />
                  </label>
                  <span className="text-muted text-xs">أو الصق رابط صورة من الإنترنت</span>
                </div>
                {form.image_path && (
                  <img src={form.image_path} alt="preview" className="mt-3 w-full h-32 object-cover rounded-xl"
                    onError={e => { (e.target as HTMLImageElement).style.display='none'; }} />
                )}
              </div>

              <div className="grid grid-cols-2 gap-3">
                <div>
                  <label className="block text-muted text-xs mb-1.5">موضع النص</label>
                  <select value={form.text_position} onChange={e => setForm({...form, text_position: e.target.value})}>
                    <option value="start">يمين</option>
                    <option value="end">يسار</option>
                    <option value="center">وسط</option>
                  </select>
                </div>
                <div>
                  <label className="block text-muted text-xs mb-1.5">الترتيب</label>
                  <input type="number" value={form.sort_order||0} onChange={e => setForm({...form, sort_order: Number(e.target.value)})} />
                </div>
              </div>
              <div>
                <label className="block text-muted text-xs mb-1.5">الرابط عند الضغط</label>
                <input placeholder="/products" value={form.link||''} onChange={e => setForm({...form, link: e.target.value})} />
              </div>
              <label className="flex items-center gap-2 cursor-pointer">
                <input type="checkbox" checked={!!form.active} onChange={e => setForm({...form, active: e.target.checked})} className="w-auto" />
                <span className="text-sm">إظهار هذا البنر في الموقع</span>
              </label>
              <button onClick={save} className="accent-btn w-full justify-center mt-2">
                {editing ? 'حفظ التعديلات' : 'إضافة البنر'}
              </button>
            </div>
          </div>
        </div>
      )}
    </div>
  );
}
