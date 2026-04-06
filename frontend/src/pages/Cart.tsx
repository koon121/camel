import { useState } from 'react';
import { Link } from 'react-router-dom';
import { motion, AnimatePresence } from 'framer-motion';
import { Trash2, Plus, Minus, ShoppingBag, ChevronRight } from 'lucide-react';
import { useCartStore } from '../store/cartStore';
import { useThemeStore } from '../store/themeStore';
import { publicApi } from '../api';

export default function Cart() {
  const { items, removeItem, updateQuantity, clearCart, total, count } = useCartStore();
  const { theme } = useThemeStore();
  const accentColor = theme === 'gold' ? '#D4AF37' : theme === 'turquoise' ? '#00BCD4' : '#E91E63';

  const [name, setName] = useState('');
  const [phone, setPhone] = useState('');
  const [ordering, setOrdering] = useState(false);
  const [ordered, setOrdered] = useState(false);

  const cartTotal = total();
  const itemCount = count();

  const handleWhatsAppOrder = async () => {
    if (items.length === 0) return;
    setOrdering(true);

    try {
      // Save order to DB
      await publicApi.createOrder({
        customer_name: name,
        customer_phone: phone,
        items: items.map((i) => ({ id: i.product.id, name: i.product.name_ar, qty: i.quantity, price: i.product.price })),
        total: cartTotal,
      });

      // Build WhatsApp message
      const lines = items.map((i) =>
        `• ${i.product.name_ar} × ${i.quantity} = ${(i.product.price * i.quantity).toFixed(0)} ﷼`
      );
      const msg = [
        '🍬 *طلب جديد من حلويات الأصيل*',
        '',
        name ? `👤 الاسم: ${name}` : '',
        phone ? `📱 الهاتف: ${phone}` : '',
        '',
        '*تفاصيل الطلب:*',
        ...lines,
        '',
        `💰 *الإجمالي: ${cartTotal.toFixed(0)} ﷼*`,
        '',
        'شكراً لثقتكم بحلويات الأصيل 🌟',
      ].filter(Boolean).join('\n');

      const encoded = encodeURIComponent(msg);
      window.open(`https://wa.me/966501234567?text=${encoded}`, '_blank');

      clearCart();
      setOrdered(true);
    } finally {
      setOrdering(false);
    }
  };

  if (ordered) {
    return (
      <div className="min-h-screen pt-24 flex items-center justify-center" style={{ background: 'var(--theme-bg)' }}>
        <motion.div
          initial={{ scale: 0.8, opacity: 0 }}
          animate={{ scale: 1, opacity: 1 }}
          className="glass-card p-12 text-center max-w-md mx-4"
        >
          <div className="text-6xl mb-4">🎉</div>
          <h2 className="text-2xl font-black mb-2" style={{ color: accentColor }}>تم إرسال طلبك!</h2>
          <p className="opacity-60 mb-6" style={{ color: 'var(--theme-text)' }}>
            سيتواصل معك فريقنا في أقرب وقت عبر واتساب
          </p>
          <Link to="/products">
            <button className="btn-primary">تسوق مجدداً</button>
          </Link>
        </motion.div>
      </div>
    );
  }

  return (
    <div className="min-h-screen pt-24 pb-16" style={{ background: 'var(--theme-bg)' }}>
      <div className="grain-overlay" />
      <div className="relative z-10 max-w-6xl mx-auto px-4">

        {/* Header */}
        <div className="flex items-center gap-3 mb-8">
          <ShoppingBag size={28} style={{ color: accentColor }} />
          <h1 className="text-2xl font-black" style={{ color: 'var(--theme-text)' }}>
            سلة التسوق
          </h1>
          {itemCount > 0 && (
            <span className="px-3 py-1 rounded-full text-sm font-bold" style={{ background: `${accentColor}20`, color: accentColor }}>
              {itemCount} منتج
            </span>
          )}
        </div>

        {items.length === 0 ? (
          <motion.div
            initial={{ opacity: 0 }}
            animate={{ opacity: 1 }}
            className="text-center py-24"
          >
            <div className="text-7xl mb-6">🛒</div>
            <h2 className="text-xl font-bold mb-3" style={{ color: 'var(--theme-text)' }}>سلتك فارغة</h2>
            <p className="opacity-50 mb-8" style={{ color: 'var(--theme-text)' }}>أضف بعض المنتجات الشهية!</p>
            <Link to="/products">
              <button className="btn-primary">تصفح المنتجات</button>
            </Link>
          </motion.div>
        ) : (
          <div className="grid grid-cols-1 lg:grid-cols-3 gap-8">
            {/* Items */}
            <div className="lg:col-span-2 space-y-4">
              <AnimatePresence>
                {items.map((item) => (
                  <motion.div
                    key={item.product.id}
                    layout
                    initial={{ opacity: 0, x: -20 }}
                    animate={{ opacity: 1, x: 0 }}
                    exit={{ opacity: 0, x: 20 }}
                    className="glass-card p-4 flex gap-4 items-center"
                  >
                    <img
                      src={item.product.image_path || `https://picsum.photos/seed/${item.product.id}/200/200`}
                      alt={item.product.name_ar}
                      className="w-20 h-20 rounded-xl object-cover flex-shrink-0"
                    />
                    <div className="flex-1 min-w-0">
                      <h3 className="font-bold mb-1 truncate" style={{ color: 'var(--theme-text)' }}>
                        {item.product.name_ar}
                      </h3>
                      <div className="text-sm opacity-50 mb-2" style={{ color: 'var(--theme-text)' }}>
                        {item.product.category_name_ar}
                      </div>
                      <div className="font-bold" style={{ color: accentColor }}>
                        {item.product.price.toFixed(0)} ﷼
                      </div>
                    </div>

                    {/* Qty controls */}
                    <div className="flex items-center gap-2">
                      <button
                        onClick={() => updateQuantity(item.product.id, item.quantity - 1)}
                        className="w-8 h-8 rounded-lg flex items-center justify-center glass-card"
                        style={{ color: accentColor }}
                      >
                        <Minus size={14} />
                      </button>
                      <span className="w-8 text-center font-bold" style={{ color: 'var(--theme-text)' }}>
                        {item.quantity}
                      </span>
                      <button
                        onClick={() => updateQuantity(item.product.id, item.quantity + 1)}
                        className="w-8 h-8 rounded-lg flex items-center justify-center glass-card"
                        style={{ color: accentColor }}
                      >
                        <Plus size={14} />
                      </button>
                    </div>

                    {/* Subtotal */}
                    <div className="text-right min-w-16">
                      <div className="font-black" style={{ color: accentColor }}>
                        {(item.product.price * item.quantity).toFixed(0)} ﷼
                      </div>
                    </div>

                    <button
                      onClick={() => removeItem(item.product.id)}
                      className="p-2 rounded-lg transition-colors hover:bg-red-500/10 text-red-400"
                    >
                      <Trash2 size={16} />
                    </button>
                  </motion.div>
                ))}
              </AnimatePresence>
            </div>

            {/* Order Summary */}
            <div className="lg:col-span-1">
              <div className="glass-card p-6 sticky top-24">
                <h2 className="font-black text-lg mb-6" style={{ color: 'var(--theme-text)' }}>ملخص الطلب</h2>

                {/* Customer Info */}
                <div className="space-y-3 mb-6">
                  <div>
                    <label className="block text-sm font-medium mb-1.5 opacity-70" style={{ color: 'var(--theme-text)' }}>
                      اسمك (اختياري)
                    </label>
                    <input
                      type="text"
                      value={name}
                      onChange={(e) => setName(e.target.value)}
                      placeholder="محمد أحمد"
                      className="theme-input"
                    />
                  </div>
                  <div>
                    <label className="block text-sm font-medium mb-1.5 opacity-70" style={{ color: 'var(--theme-text)' }}>
                      رقم الهاتف (اختياري)
                    </label>
                    <input
                      type="tel"
                      value={phone}
                      onChange={(e) => setPhone(e.target.value)}
                      placeholder="05xxxxxxxx"
                      className="theme-input"
                      dir="ltr"
                    />
                  </div>
                </div>

                {/* Totals */}
                <div className="space-y-3 pb-4 border-b mb-4" style={{ borderColor: 'var(--theme-border)' }}>
                  <div className="flex justify-between text-sm opacity-70" style={{ color: 'var(--theme-text)' }}>
                    <span>المجموع الفرعي</span>
                    <span>{cartTotal.toFixed(0)} ﷼</span>
                  </div>
                  <div className="flex justify-between text-sm opacity-70" style={{ color: 'var(--theme-text)' }}>
                    <span>الشحن</span>
                    <span className="text-green-400">مجاني</span>
                  </div>
                </div>

                <div className="flex justify-between font-black text-xl mb-6" style={{ color: 'var(--theme-text)' }}>
                  <span>الإجمالي</span>
                  <span style={{ color: accentColor }}>{cartTotal.toFixed(0)} ﷼</span>
                </div>

                <motion.button
                  onClick={handleWhatsAppOrder}
                  disabled={ordering}
                  whileHover={{ scale: 1.02 }}
                  whileTap={{ scale: 0.98 }}
                  className="btn-primary w-full flex items-center justify-center gap-2 text-base py-4"
                  style={{ background: 'linear-gradient(135deg, #25D366, #128C7E)', boxShadow: '0 4px 20px rgba(37,211,102,0.4)' }}
                >
                  {ordering ? '⌛ جاري الإرسال...' : '💬 اطلب عبر واتساب'}
                </motion.button>

                <Link to="/products">
                  <button className="btn-ghost w-full mt-3 text-sm flex items-center justify-center gap-2">
                    <ChevronRight size={16} />
                    متابعة التسوق
                  </button>
                </Link>
              </div>
            </div>
          </div>
        )}
      </div>
    </div>
  );
}
