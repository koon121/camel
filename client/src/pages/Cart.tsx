import { Trash2, ShoppingBag } from 'lucide-react';
import { Link } from 'react-router-dom';
import { motion } from 'framer-motion';
import { useCartStore } from '../store/cartStore';
import { useEffect, useState } from 'react';
import api from '../lib/api';
import toast from 'react-hot-toast';

export default function Cart() {
  const { items, removeItem, updateQty, clearCart, total } = useCartStore();
  const [settings, setSettings] = useState<any>({});
  const [name, setName] = useState('');
  const [phone, setPhone] = useState('');

  useEffect(() => { api.get('/settings/public').then(r => setSettings(r.data)); }, []);

  const orderViaWhatsApp = () => {
    if (!name || !phone) { toast.error('يرجى إدخال الاسم والهاتف'); return; }
    const itemsText = items.map(i => `${i.name_ar} x${i.qty} = ${i.price * i.qty} ﷼`).join('\n');
    const msg = `مرحباً، أريد طلب:\n\n${itemsText}\n\nالمجموع: ${total().toFixed(2)} ﷼\n\nالاسم: ${name}\nالهاتف: ${phone}`;
    api.post('/orders', { customer_name: name, customer_phone: phone, items_json: JSON.stringify(items), total: total() });
    window.open(`https://wa.me/${settings.whatsapp}?text=${encodeURIComponent(msg)}`, '_blank');
    toast.success('تم إرسال الطلب!');
    clearCart();
  };

  if (items.length === 0) return (
    <div className="min-h-screen flex flex-col items-center justify-center gap-6 pt-20">
      <div className="text-8xl">🛒</div>
      <h2 className="text-2xl font-bold text-white/60">السلة فارغة</h2>
      <Link to="/products" className="accent-btn">تسوق الآن</Link>
    </div>
  );

  return (
    <motion.div className="max-w-5xl mx-auto px-4 pt-28 pb-16" initial={{ opacity: 0 }} animate={{ opacity: 1 }}>
      <h1 className="text-3xl font-black mb-8">سلة التسوق 🛒</h1>
      <div className="grid grid-cols-1 lg:grid-cols-3 gap-8">
        <div className="lg:col-span-2 space-y-4">
          {items.map(item => (
            <div key={item.id} className="glass-card p-4 flex items-center gap-4">
              <img src={item.image_path} alt={item.name_ar} className="w-16 h-16 rounded-xl object-cover" />
              <div className="flex-1">
                <h3 className="font-bold">{item.name_ar}</h3>
                <p className="text-accent font-bold">{item.price} ﷼</p>
              </div>
              <div className="flex items-center glass-card text-sm">
                <button onClick={() => updateQty(item.id, item.qty - 1)} className="px-3 py-2 hover:text-accent">-</button>
                <span className="px-3 py-2 font-bold">{item.qty}</span>
                <button onClick={() => updateQty(item.id, item.qty + 1)} className="px-3 py-2 hover:text-accent">+</button>
              </div>
              <p className="font-black text-accent w-20 text-center">{(item.price * item.qty).toFixed(0)} ﷼</p>
              <button onClick={() => removeItem(item.id)} className="text-red-400 hover:text-red-300 p-2"><Trash2 className="w-4 h-4" /></button>
            </div>
          ))}
        </div>
        <div className="glass-card p-6 h-fit space-y-4">
          <h3 className="text-xl font-black border-b pb-4" style={{ borderColor: 'var(--border)' }}>ملخص الطلب</h3>
          {items.map(i => <div key={i.id} className="flex justify-between text-sm text-white/70"><span>{i.name_ar} x{i.qty}</span><span>{(i.price*i.qty).toFixed(0)} ﷼</span></div>)}
          <div className="border-t pt-4 flex justify-between font-black text-xl" style={{ borderColor: 'var(--border)' }}>
            <span>الإجمالي</span><span className="text-accent">{total().toFixed(2)} ﷼</span>
          </div>
          <input placeholder="اسمك الكريم" value={name} onChange={e => setName(e.target.value)} />
          <input placeholder="رقم الهاتف" value={phone} onChange={e => setPhone(e.target.value)} />
          <button onClick={orderViaWhatsApp} className="accent-btn w-full flex items-center justify-center gap-2">
            <ShoppingBag className="w-5 h-5" /> اطلب عبر واتساب
          </button>
        </div>
      </div>
    </motion.div>
  );
}
