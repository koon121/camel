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
