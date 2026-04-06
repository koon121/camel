import { useEffect, useState } from 'react';
import { motion, AnimatePresence } from 'framer-motion';
import { Plus, Edit2, Trash2, X } from 'lucide-react';
import { adminApi } from '../../api';
import { Category } from '../../types';
import { useThemeStore } from '../../store/themeStore';
import LoadingSpinner from '../../components/ui/LoadingSpinner';

const ICONS = ['🎂', '🥜', '🍮', '🍫', '🌴', '🍬', '🍰', '🧁', '🍩', '🥐', '☕', '🫖'];

const emptyForm = { name_ar: '', name_en: '', icon: '🍬', sort_order: '0' };

export default function AdminCategories() {
  const [categories, setCategories] = useState<Category[]>([]);
  const [loading, setLoading] = useState(true);
  const [modalOpen, setModalOpen] = useState(false);
  const [editing, setEditing] = useState<Category | null>(null);
  const [form, setForm] = useState(emptyForm);
  const [saving, setSaving] = useState(false);
  const [deleteId, setDeleteId] = useState<number | null>(null);
  const { theme } = useThemeStore();
  const accentColor = theme === 'gold' ? '#D4AF37' : theme === 'turquoise' ? '#00BCD4' : '#E91E63';

  const load = async () => {
    const res = await adminApi.getCategories();
    setCategories(res.data);
    setLoading(false);
  };

  useEffect(() => { load(); }, []);

  const openAdd = () => { setEditing(null); setForm(emptyForm); setModalOpen(true); };
  const openEdit = (c: Category) => {
    setEditing(c);
    setForm({ name_ar: c.name_ar, name_en: c.name_en, icon: c.icon, sort_order: String(c.sort_order) });
    setModalOpen(true);
  };

  const handleSave = async () => {
    setSaving(true);
    try {
      const data = { ...form, sort_order: parseInt(form.sort_order) || 0 };
      if (editing) await adminApi.updateCategory(editing.id, data);
      else await adminApi.createCategory(data);
      setModalOpen(false);
      load();
    } finally {
      setSaving(false);
    }
  };

  const handleDelete = async () => {
    if (!deleteId) return;
    await adminApi.deleteCategory(deleteId);
    setDeleteId(null);
    load();
  };

  if (loading) return <LoadingSpinner />;

  return (
    <div>
      <div className="flex items-center justify-between mb-6">
        <h2 className="text-xl font-black" style={{ color: 'var(--theme-text)' }}>الفئات ({categories.length})</h2>
        <button onClick={openAdd} className="btn-primary flex items-center gap-2 text-sm py-2.5 px-5">
          <Plus size={18} /> إضافة فئة
        </button>
      </div>

      <div className="grid grid-cols-2 md:grid-cols-3 lg:grid-cols-4 gap-4">
        {categories.map((cat, i) => (
          <motion.div
            key={cat.id}
            initial={{ opacity: 0, y: 10 }}
            animate={{ opacity: 1, y: 0 }}
            transition={{ delay: i * 0.05 }}
            className="glass-card p-5 text-center relative group"
          >
            <div className="text-4xl mb-3">{cat.icon}</div>
            <div className="font-bold text-sm mb-1" style={{ color: 'var(--theme-text)' }}>{cat.name_ar}</div>
            <div className="text-xs opacity-40 mb-3" style={{ color: 'var(--theme-text)' }}>{cat.name_en}</div>
            <div className="absolute top-3 left-3 flex gap-1 opacity-0 group-hover:opacity-100 transition-opacity">
              <button onClick={() => openEdit(cat)} className="p-1 rounded-lg bg-blue-500/20 text-blue-400 hover:bg-blue-500/30">
                <Edit2 size={13} />
              </button>
              <button onClick={() => setDeleteId(cat.id)} className="p-1 rounded-lg bg-red-500/20 text-red-400 hover:bg-red-500/30">
                <Trash2 size={13} />
              </button>
            </div>
          </motion.div>
        ))}
      </div>

      {/* Modal */}
      <AnimatePresence>
        {modalOpen && (
          <>
            <motion.div initial={{ opacity: 0 }} animate={{ opacity: 1 }} exit={{ opacity: 0 }} className="fixed inset-0 z-50 bg-black/60" onClick={() => setModalOpen(false)} />
            <motion.div initial={{ opacity: 0, scale: 0.95 }} animate={{ opacity: 1, scale: 1 }} exit={{ opacity: 0, scale: 0.95 }} className="fixed inset-0 z-50 flex items-center justify-center p-4 pointer-events-none">
              <div className="glass-card w-full max-w-md pointer-events-auto">
                <div className="flex items-center justify-between p-6 border-b" style={{ borderColor: 'var(--theme-border)' }}>
                  <h3 className="font-black text-lg" style={{ color: 'var(--theme-text)' }}>
                    {editing ? 'تعديل الفئة' : 'إضافة فئة جديدة'}
                  </h3>
                  <button onClick={() => setModalOpen(false)} className="opacity-60" style={{ color: 'var(--theme-text)' }}><X size={20} /></button>
                </div>
                <div className="p-6 space-y-4">
                  <div>
                    <label className="block text-sm font-medium mb-1.5 opacity-70" style={{ color: 'var(--theme-text)' }}>الأيقونة</label>
                    <div className="flex flex-wrap gap-2">
                      {ICONS.map((icon) => (
                        <button
                          key={icon}
                          type="button"
                          onClick={() => setForm({ ...form, icon })}
                          className="text-2xl p-2 rounded-xl transition-all"
                          style={{ background: form.icon === icon ? `${accentColor}30` : 'var(--theme-card)', border: `1px solid ${form.icon === icon ? accentColor : 'transparent'}` }}
                        >
                          {icon}
                        </button>
                      ))}
                    </div>
                  </div>
                  <div>
                    <label className="block text-sm font-medium mb-1.5 opacity-70" style={{ color: 'var(--theme-text)' }}>الاسم بالعربية *</label>
                    <input type="text" value={form.name_ar} onChange={(e) => setForm({ ...form, name_ar: e.target.value })} className="theme-input" />
                  </div>
                  <div>
                    <label className="block text-sm font-medium mb-1.5 opacity-70" style={{ color: 'var(--theme-text)' }}>الاسم بالإنجليزية</label>
                    <input type="text" value={form.name_en} onChange={(e) => setForm({ ...form, name_en: e.target.value })} className="theme-input" dir="ltr" />
                  </div>
                  <div>
                    <label className="block text-sm font-medium mb-1.5 opacity-70" style={{ color: 'var(--theme-text)' }}>ترتيب العرض</label>
                    <input type="number" value={form.sort_order} onChange={(e) => setForm({ ...form, sort_order: e.target.value })} className="theme-input" dir="ltr" />
                  </div>
                </div>
                <div className="flex gap-3 p-6 border-t" style={{ borderColor: 'var(--theme-border)' }}>
                  <button onClick={handleSave} disabled={saving} className="btn-primary flex-1 py-3">
                    {saving ? 'جاري الحفظ...' : (editing ? 'حفظ' : 'إضافة')}
                  </button>
                  <button onClick={() => setModalOpen(false)} className="btn-ghost px-6">إلغاء</button>
                </div>
              </div>
            </motion.div>
          </>
        )}
      </AnimatePresence>

      {/* Delete */}
      <AnimatePresence>
        {deleteId && (
          <>
            <motion.div initial={{ opacity: 0 }} animate={{ opacity: 1 }} exit={{ opacity: 0 }} className="fixed inset-0 z-50 bg-black/60" onClick={() => setDeleteId(null)} />
            <motion.div initial={{ opacity: 0, scale: 0.9 }} animate={{ opacity: 1, scale: 1 }} exit={{ opacity: 0, scale: 0.9 }} className="fixed inset-0 z-50 flex items-center justify-center p-4 pointer-events-none">
              <div className="glass-card p-8 text-center max-w-sm pointer-events-auto">
                <Trash2 size={40} className="mx-auto mb-4 text-red-400" />
                <h3 className="font-black text-lg mb-2" style={{ color: 'var(--theme-text)' }}>حذف الفئة؟</h3>
                <p className="opacity-60 text-sm mb-6" style={{ color: 'var(--theme-text)' }}>سيتم حذف الفئة نهائياً</p>
                <div className="flex gap-3">
                  <button onClick={handleDelete} className="flex-1 py-2.5 rounded-xl font-bold text-white bg-red-500">حذف</button>
                  <button onClick={() => setDeleteId(null)} className="btn-ghost flex-1">إلغاء</button>
                </div>
              </div>
            </motion.div>
          </>
        )}
      </AnimatePresence>
    </div>
  );
}
