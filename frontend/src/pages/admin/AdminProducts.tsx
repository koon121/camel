import { useEffect, useState, useRef } from 'react';
import { motion, AnimatePresence } from 'framer-motion';
import { Plus, Edit2, Trash2, X, Upload } from 'lucide-react';
import { adminApi } from '../../api';
import { Product, Category } from '../../types';
import { useThemeStore } from '../../store/themeStore';
import LoadingSpinner from '../../components/ui/LoadingSpinner';

const BADGES = ['', 'جديد', 'مميز', 'نفاد'];

const emptyForm = {
  name_ar: '', name_en: '', description_ar: '', description_en: '',
  price: '', category_id: '', image_path: '', badge: '', in_stock: true, featured: false,
};

export default function AdminProducts() {
  const [products, setProducts] = useState<Product[]>([]);
  const [categories, setCategories] = useState<Category[]>([]);
  const [loading, setLoading] = useState(true);
  const [modalOpen, setModalOpen] = useState(false);
  const [editing, setEditing] = useState<Product | null>(null);
  const [form, setForm] = useState(emptyForm);
  const [saving, setSaving] = useState(false);
  const [deleteId, setDeleteId] = useState<number | null>(null);
  const [uploading, setUploading] = useState(false);
  const fileRef = useRef<HTMLInputElement>(null);

  const { theme } = useThemeStore();
  const accentColor = theme === 'gold' ? '#D4AF37' : theme === 'turquoise' ? '#00BCD4' : '#E91E63';

  const load = async () => {
    const [pRes, cRes] = await Promise.all([adminApi.getProducts(), adminApi.getCategories()]);
    setProducts(pRes.data);
    setCategories(cRes.data);
    setLoading(false);
  };

  useEffect(() => { load(); }, []);

  const openAdd = () => {
    setEditing(null);
    setForm(emptyForm);
    setModalOpen(true);
  };

  const openEdit = (p: Product) => {
    setEditing(p);
    setForm({
      name_ar: p.name_ar,
      name_en: p.name_en || '',
      description_ar: p.description_ar || '',
      description_en: p.description_en || '',
      price: String(p.price),
      category_id: String(p.category_id || ''),
      image_path: p.image_path || '',
      badge: p.badge || '',
      in_stock: !!p.in_stock,
      featured: !!p.featured,
    });
    setModalOpen(true);
  };

  const handleImageUpload = async (e: React.ChangeEvent<HTMLInputElement>) => {
    const file = e.target.files?.[0];
    if (!file) return;
    setUploading(true);
    try {
      const res = await adminApi.uploadImage(file);
      setForm((f) => ({ ...f, image_path: res.data.url }));
    } finally {
      setUploading(false);
    }
  };

  const handleSave = async () => {
    if (!form.name_ar || !form.price) return;
    setSaving(true);
    try {
      const data = {
        ...form,
        price: parseFloat(form.price),
        category_id: form.category_id ? parseInt(form.category_id) : null,
        in_stock: form.in_stock,
        featured: form.featured,
      };
      if (editing) {
        await adminApi.updateProduct(editing.id, data);
      } else {
        await adminApi.createProduct(data);
      }
      setModalOpen(false);
      load();
    } finally {
      setSaving(false);
    }
  };

  const handleDelete = async () => {
    if (!deleteId) return;
    await adminApi.deleteProduct(deleteId);
    setDeleteId(null);
    load();
  };

  if (loading) return <LoadingSpinner />;

  return (
    <div>
      {/* Header */}
      <div className="flex items-center justify-between mb-6">
        <h2 className="text-xl font-black" style={{ color: 'var(--theme-text)' }}>
          المنتجات ({products.length})
        </h2>
        <button onClick={openAdd} className="btn-primary flex items-center gap-2 text-sm py-2.5 px-5">
          <Plus size={18} />
          إضافة منتج
        </button>
      </div>

      {/* Table */}
      <div className="glass-card overflow-hidden">
        <div className="overflow-x-auto">
          <table className="admin-table">
            <thead>
              <tr>
                <th>الصورة</th>
                <th>الاسم</th>
                <th>الفئة</th>
                <th>السعر</th>
                <th>الحالة</th>
                <th>الشارة</th>
                <th>الإجراءات</th>
              </tr>
            </thead>
            <tbody>
              {products.map((p) => (
                <tr key={p.id}>
                  <td>
                    <img
                      src={p.image_path || `https://picsum.photos/seed/${p.id}/60/60`}
                      alt={p.name_ar}
                      className="w-12 h-12 rounded-lg object-cover"
                    />
                  </td>
                  <td>
                    <div className="font-semibold" style={{ color: 'var(--theme-text)' }}>{p.name_ar}</div>
                    <div className="text-xs opacity-40">{p.name_en}</div>
                  </td>
                  <td className="opacity-70" style={{ color: 'var(--theme-text)' }}>{p.category_name_ar || '-'}</td>
                  <td style={{ color: accentColor }} className="font-bold">{p.price} ﷼</td>
                  <td>
                    <span className={`badge ${p.in_stock ? 'badge-new' : 'badge-soldout'}`}>
                      {p.in_stock ? 'متاح' : 'نافد'}
                    </span>
                  </td>
                  <td>{p.badge ? <span className="badge badge-featured">{p.badge}</span> : '-'}</td>
                  <td>
                    <div className="flex gap-2">
                      <button onClick={() => openEdit(p)} className="p-1.5 rounded-lg hover:bg-blue-500/10 text-blue-400">
                        <Edit2 size={15} />
                      </button>
                      <button onClick={() => setDeleteId(p.id)} className="p-1.5 rounded-lg hover:bg-red-500/10 text-red-400">
                        <Trash2 size={15} />
                      </button>
                    </div>
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      </div>

      {/* Modal */}
      <AnimatePresence>
        {modalOpen && (
          <>
            <motion.div
              initial={{ opacity: 0 }}
              animate={{ opacity: 1 }}
              exit={{ opacity: 0 }}
              className="fixed inset-0 z-50 bg-black/60"
              onClick={() => setModalOpen(false)}
            />
            <motion.div
              initial={{ opacity: 0, scale: 0.95, y: 20 }}
              animate={{ opacity: 1, scale: 1, y: 0 }}
              exit={{ opacity: 0, scale: 0.95, y: 20 }}
              className="fixed inset-0 z-50 flex items-center justify-center p-4 pointer-events-none"
            >
              <div
                className="glass-card w-full max-w-2xl max-h-[90vh] overflow-y-auto pointer-events-auto"
                style={{ boxShadow: `0 0 60px ${accentColor}20` }}
              >
                <div className="flex items-center justify-between p-6 border-b" style={{ borderColor: 'var(--theme-border)' }}>
                  <h3 className="font-black text-lg" style={{ color: 'var(--theme-text)' }}>
                    {editing ? 'تعديل المنتج' : 'إضافة منتج جديد'}
                  </h3>
                  <button onClick={() => setModalOpen(false)} className="opacity-60 hover:opacity-100" style={{ color: 'var(--theme-text)' }}>
                    <X size={20} />
                  </button>
                </div>

                <div className="p-6 space-y-4">
                  {/* Image */}
                  <div>
                    <label className="block text-sm font-medium mb-2 opacity-70" style={{ color: 'var(--theme-text)' }}>الصورة</label>
                    <div className="flex gap-3">
                      {form.image_path && (
                        <img src={form.image_path} alt="" className="w-16 h-16 rounded-xl object-cover" />
                      )}
                      <div className="flex-1 space-y-2">
                        <input
                          type="text"
                          value={form.image_path}
                          onChange={(e) => setForm({ ...form, image_path: e.target.value })}
                          placeholder="رابط الصورة أو ارفع ملف"
                          className="theme-input text-sm"
                        />
                        <button
                          type="button"
                          onClick={() => fileRef.current?.click()}
                          className="btn-ghost text-xs flex items-center gap-2 py-2"
                          disabled={uploading}
                        >
                          <Upload size={14} />
                          {uploading ? 'جاري الرفع...' : 'رفع صورة'}
                        </button>
                        <input type="file" ref={fileRef} className="hidden" accept="image/*" onChange={handleImageUpload} />
                      </div>
                    </div>
                  </div>

                  <div className="grid grid-cols-2 gap-4">
                    <div>
                      <label className="block text-sm font-medium mb-1.5 opacity-70" style={{ color: 'var(--theme-text)' }}>الاسم بالعربية *</label>
                      <input type="text" value={form.name_ar} onChange={(e) => setForm({ ...form, name_ar: e.target.value })} className="theme-input" />
                    </div>
                    <div>
                      <label className="block text-sm font-medium mb-1.5 opacity-70" style={{ color: 'var(--theme-text)' }}>الاسم بالإنجليزية</label>
                      <input type="text" value={form.name_en} onChange={(e) => setForm({ ...form, name_en: e.target.value })} className="theme-input" dir="ltr" />
                    </div>
                  </div>

                  <div>
                    <label className="block text-sm font-medium mb-1.5 opacity-70" style={{ color: 'var(--theme-text)' }}>الوصف بالعربية</label>
                    <textarea value={form.description_ar} onChange={(e) => setForm({ ...form, description_ar: e.target.value })} className="theme-input resize-none" rows={3} />
                  </div>

                  <div className="grid grid-cols-2 gap-4">
                    <div>
                      <label className="block text-sm font-medium mb-1.5 opacity-70" style={{ color: 'var(--theme-text)' }}>السعر (﷼) *</label>
                      <input type="number" value={form.price} onChange={(e) => setForm({ ...form, price: e.target.value })} className="theme-input" dir="ltr" min="0" step="0.5" />
                    </div>
                    <div>
                      <label className="block text-sm font-medium mb-1.5 opacity-70" style={{ color: 'var(--theme-text)' }}>الفئة</label>
                      <select value={form.category_id} onChange={(e) => setForm({ ...form, category_id: e.target.value })} className="theme-input">
                        <option value="">-- اختر الفئة --</option>
                        {categories.map((c) => <option key={c.id} value={c.id}>{c.name_ar}</option>)}
                      </select>
                    </div>
                  </div>

                  <div className="grid grid-cols-3 gap-4">
                    <div>
                      <label className="block text-sm font-medium mb-1.5 opacity-70" style={{ color: 'var(--theme-text)' }}>الشارة</label>
                      <select value={form.badge} onChange={(e) => setForm({ ...form, badge: e.target.value })} className="theme-input">
                        {BADGES.map((b) => <option key={b} value={b}>{b || 'بدون'}</option>)}
                      </select>
                    </div>
                    <div className="flex items-end gap-3">
                      <label className="flex items-center gap-2 cursor-pointer">
                        <input type="checkbox" checked={form.in_stock} onChange={(e) => setForm({ ...form, in_stock: e.target.checked })} className="w-4 h-4" />
                        <span className="text-sm font-medium opacity-70" style={{ color: 'var(--theme-text)' }}>متاح</span>
                      </label>
                    </div>
                    <div className="flex items-end gap-3">
                      <label className="flex items-center gap-2 cursor-pointer">
                        <input type="checkbox" checked={form.featured} onChange={(e) => setForm({ ...form, featured: e.target.checked })} className="w-4 h-4" />
                        <span className="text-sm font-medium opacity-70" style={{ color: 'var(--theme-text)' }}>مميز</span>
                      </label>
                    </div>
                  </div>
                </div>

                <div className="flex gap-3 p-6 border-t" style={{ borderColor: 'var(--theme-border)' }}>
                  <button onClick={handleSave} disabled={saving} className="btn-primary flex-1 py-3">
                    {saving ? 'جاري الحفظ...' : (editing ? 'حفظ التعديلات' : 'إضافة المنتج')}
                  </button>
                  <button onClick={() => setModalOpen(false)} className="btn-ghost px-6">إلغاء</button>
                </div>
              </div>
            </motion.div>
          </>
        )}
      </AnimatePresence>

      {/* Delete Confirm */}
      <AnimatePresence>
        {deleteId && (
          <>
            <motion.div initial={{ opacity: 0 }} animate={{ opacity: 1 }} exit={{ opacity: 0 }} className="fixed inset-0 z-50 bg-black/60" onClick={() => setDeleteId(null)} />
            <motion.div initial={{ opacity: 0, scale: 0.9 }} animate={{ opacity: 1, scale: 1 }} exit={{ opacity: 0, scale: 0.9 }} className="fixed inset-0 z-50 flex items-center justify-center p-4 pointer-events-none">
              <div className="glass-card p-8 text-center max-w-sm pointer-events-auto">
                <Trash2 size={40} className="mx-auto mb-4 text-red-400" />
                <h3 className="font-black text-lg mb-2" style={{ color: 'var(--theme-text)' }}>هل أنت متأكد؟</h3>
                <p className="opacity-60 text-sm mb-6" style={{ color: 'var(--theme-text)' }}>سيتم حذف المنتج نهائياً</p>
                <div className="flex gap-3">
                  <button onClick={handleDelete} className="flex-1 py-2.5 rounded-xl font-bold text-white bg-red-500 hover:bg-red-600 transition-colors">حذف</button>
                  <button onClick={() => setDeleteId(null)} className="btn-ghost flex-1 py-2.5">إلغاء</button>
                </div>
              </div>
            </motion.div>
          </>
        )}
      </AnimatePresence>
    </div>
  );
}
