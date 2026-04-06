import { useEffect, useState } from 'react';
import { Plus, Edit2, Trash2, X } from 'lucide-react';
import toast from 'react-hot-toast';

import api from '../../lib/api';

const EMPTY = { name_ar: '', name_en: '', icon: '🍰', sort_order: 0 };

export default function AdminCategories() {
  const [cats, setCats] = useState<any[]>([]);
  const [modal, setModal] = useState(false);
  const [form, setForm] = useState<any>(EMPTY);
  const [editing, setEditing] = useState<number | null>(null);

  const load = () => api.get('/admin/categories').then(r => setCats(r.data));
  useEffect(() => { load(); }, []);

  const save = async () => {
    if (!form.name_ar) { toast.error('الاسم مطلوب'); return; }
    if (editing) await api.put(`/admin/categories/${editing}`, form);
    else await api.post('/admin/categories', form);
    toast.success('تم الحفظ'); setModal(false); load();
  };

  const del = async (id: number) => { await api.delete(`/admin/categories/${id}`); toast.success('تم الحذف'); load(); };

  return (
    <div className="flex">
      
      <main className="flex-1 me-64 p-8">
        <div className="flex items-center justify-between mb-8">
          <h1 className="text-3xl font-black">إدارة الفئات</h1>
          <button onClick={() => { setForm(EMPTY); setEditing(null); setModal(true); }} className="accent-btn flex items-center gap-2"><Plus className="w-4 h-4" />إضافة فئة</button>
        </div>
        <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-4">
          {cats.map(c => (
            <div key={c.id} className="glass-card p-4 flex items-center justify-between">
              <div className="flex items-center gap-3">
                <span className="text-3xl">{c.icon}</span>
                <div><div className="font-bold">{c.name_ar}</div><div className="text-white/40 text-xs">{c.name_en}</div></div>
              </div>
              <div className="flex gap-2">
                <button onClick={() => { setForm({...c}); setEditing(c.id); setModal(true); }} className="p-2 rounded-lg bg-blue-500/20 text-blue-400"><Edit2 className="w-4 h-4" /></button>
                <button onClick={() => del(c.id)} className="p-2 rounded-lg bg-red-500/20 text-red-400"><Trash2 className="w-4 h-4" /></button>
              </div>
            </div>
          ))}
        </div>
      </main>
      {modal && (
        <div className="fixed inset-0 bg-black/70 z-50 flex items-center justify-center p-4" onClick={e => e.target === e.currentTarget && setModal(false)}>
          <div className="glass-card w-full max-w-md p-6">
            <div className="flex justify-between items-center mb-6">
              <h2 className="text-xl font-black">{editing ? 'تعديل فئة' : 'إضافة فئة'}</h2>
              <button onClick={() => setModal(false)}><X className="w-5 h-5" /></button>
            </div>
            <div className="space-y-3">
              <input placeholder="الاسم بالعربية *" value={form.name_ar} onChange={e => setForm({...form, name_ar: e.target.value})} />
              <input placeholder="الاسم بالإنجليزية" value={form.name_en} onChange={e => setForm({...form, name_en: e.target.value})} />
              <input placeholder="الأيقونة (إيموجي)" value={form.icon} onChange={e => setForm({...form, icon: e.target.value})} />
              <input type="number" placeholder="الترتيب" value={form.sort_order} onChange={e => setForm({...form, sort_order: Number(e.target.value)})} />
              <button onClick={save} className="accent-btn w-full">حفظ</button>
            </div>
          </div>
        </div>
      )}
    </div>
  );
}
