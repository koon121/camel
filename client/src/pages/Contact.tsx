import { useState, useEffect } from 'react';
import { Phone, MapPin, Clock, Instagram, MessageCircle } from 'lucide-react';
import { motion } from 'framer-motion';
import toast from 'react-hot-toast';
import api from '../lib/api';

export default function Contact() {
  const [s, setS] = useState<any>({});
  const [form, setForm] = useState({ name: '', phone: '', message: '' });
  const [sending, setSending] = useState(false);

  useEffect(() => { api.get('/settings/public').then(r => setS(r.data)); }, []);

  const submit = async () => {
    if (!form.name || !form.message) { toast.error('يرجى تعبئة الحقول المطلوبة'); return; }
    setSending(true);
    await api.post('/messages', form);
    toast.success('تم إرسال رسالتك بنجاح ✓');
    setForm({ name: '', phone: '', message: '' });
    setSending(false);
  };

  return (
    <motion.div className="max-w-5xl mx-auto px-4 pt-28 pb-16" initial={{ opacity: 0 }} animate={{ opacity: 1 }}>
      <h1 className="text-4xl font-black text-center mb-4">تواصل معنا</h1>
      <p className="text-white/50 text-center mb-12">نحن هنا لخدمتكم على مدار الساعة</p>
      <div className="grid grid-cols-1 md:grid-cols-2 gap-8">
        <div className="space-y-4">
          {[
            { icon: <Phone className="w-5 h-5" />, label: 'الهاتف', val: s.phone },
            { icon: <MessageCircle className="w-5 h-5" />, label: 'واتساب', val: s.whatsapp },
            { icon: <Instagram className="w-5 h-5" />, label: 'إنستغرام', val: s.instagram ? `@${s.instagram}` : '' },
            { icon: <MapPin className="w-5 h-5" />, label: 'العنوان', val: s.address },
            { icon: <Clock className="w-5 h-5" />, label: 'ساعات العمل', val: s.working_hours },
          ].filter(i => i.val).map((item, i) => (
            <div key={i} className="glass-card p-4 flex items-center gap-4">
              <div className="text-accent">{item.icon}</div>
              <div>
                <div className="text-white/50 text-xs mb-1">{item.label}</div>
                <div className="font-bold">{item.val}</div>
              </div>
            </div>
          ))}
        </div>
        <div className="glass-card p-6 space-y-4">
          <h3 className="text-xl font-black mb-6">أرسل رسالة</h3>
          <input placeholder="الاسم *" value={form.name} onChange={e => setForm({...form, name: e.target.value})} />
          <input placeholder="رقم الهاتف" value={form.phone} onChange={e => setForm({...form, phone: e.target.value})} />
          <textarea rows={4} placeholder="رسالتك *" value={form.message} onChange={e => setForm({...form, message: e.target.value})} />
          <button onClick={submit} disabled={sending} className="accent-btn w-full">
            {sending ? 'جاري الإرسال...' : 'إرسال الرسالة'}
          </button>
        </div>
      </div>
    </motion.div>
  );
}
