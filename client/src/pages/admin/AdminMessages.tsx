import { useEffect, useState } from 'react';
import { Trash2, Eye } from 'lucide-react';
import toast from 'react-hot-toast';
import AdminSidebar from './AdminSidebar';
import api from '../../lib/api';

export default function AdminMessages() {
  const [msgs, setMsgs] = useState<any[]>([]);
  const load = () => api.get('/admin/messages').then(r => setMsgs(r.data));
  useEffect(() => { load(); }, []);
  const markRead = async (id: number) => { await api.patch(`/admin/messages/${id}`); load(); };
  const del = async (id: number) => { await api.delete(`/admin/messages/${id}`); toast.success('تم الحذف'); load(); };

  return (
    <div className="flex">
      <AdminSidebar />
      <main className="flex-1 me-64 p-8">
        <h1 className="text-3xl font-black mb-8">الرسائل الواردة</h1>
        <div className="space-y-4">
          {msgs.length === 0 && <div className="glass-card p-8 text-center text-white/40">لا توجد رسائل بعد</div>}
          {msgs.map(m => (
            <div key={m.id} className={`glass-card p-5 ${!m.read ? 'border-accent' : ''}`}>
              <div className="flex items-start justify-between gap-4">
                <div className="flex-1">
                  <div className="flex items-center gap-3 mb-2">
                    <span className="font-bold">{m.name}</span>
                    {!m.read && <span className="text-xs px-2 py-0.5 rounded-full font-bold text-black" style={{ background: 'var(--accent)' }}>جديد</span>}
                    <span className="text-white/40 text-xs">{m.phone}</span>
                  </div>
                  <p className="text-white/70 text-sm">{m.message}</p>
                  <p className="text-white/30 text-xs mt-2">{m.created_at}</p>
                </div>
                <div className="flex gap-2">
                  {!m.read && <button onClick={() => markRead(m.id)} className="p-2 rounded-lg bg-green-500/20 text-green-400"><Eye className="w-4 h-4" /></button>}
                  <button onClick={() => del(m.id)} className="p-2 rounded-lg bg-red-500/20 text-red-400"><Trash2 className="w-4 h-4" /></button>
                </div>
              </div>
            </div>
          ))}
        </div>
      </main>
    </div>
  );
}
