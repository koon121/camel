import { useEffect, useState } from 'react';
import { useParams, Link } from 'react-router-dom';
import { ShoppingCart, ArrowRight } from 'lucide-react';
import { motion } from 'framer-motion';
import { useCartStore } from '../store/cartStore';
import ProductCard from '../components/ProductCard';
import toast from 'react-hot-toast';
import api from '../lib/api';

export default function ProductDetail() {
  const { id } = useParams();
  const [product, setProduct] = useState<any>(null);
  const [related, setRelated] = useState<any[]>([]);
  const [qty, setQty] = useState(1);
  const addItem = useCartStore(s => s.addItem);

  useEffect(() => {
    api.get(`/products/${id}`).then(r => { setProduct(r.data.product); setRelated(r.data.related || []); });
  }, [id]);

  if (!product) return <div className="pt-32 text-center text-white/50">جاري التحميل...</div>;

  return (
    <motion.div className="max-w-7xl mx-auto px-4 pt-28 pb-16" initial={{ opacity: 0 }} animate={{ opacity: 1 }}>
      <Link to="/products" className="flex items-center gap-2 text-accent mb-8 hover:underline">
        <ArrowRight className="w-4 h-4" /> العودة للمنتجات
      </Link>
      <div className="grid grid-cols-1 md:grid-cols-2 gap-12 mb-16">
        <div className="glass-card overflow-hidden">
          <img src={product.image_path} alt={product.name_ar} className="w-full h-96 object-cover hover:scale-105 transition-transform duration-500" />
        </div>
        <div>
          {product.badge && <span className="inline-block px-3 py-1 text-sm font-bold text-black rounded-full mb-4" style={{ background: 'var(--accent)' }}>{product.badge}</span>}
          <h1 className="text-3xl font-black mb-2">{product.name_ar}</h1>
          <p className="text-white/50 text-sm mb-4">{product.name_en}</p>
          <p className="text-4xl font-black text-accent mb-6">{product.price} ﷼</p>
          <p className="text-white/70 leading-relaxed mb-8">{product.description_ar}</p>
          <div className="flex items-center gap-4 mb-6">
            <label className="text-sm text-white/60">الكمية:</label>
            <div className="flex items-center glass-card">
              <button onClick={() => setQty(Math.max(1, qty-1))} className="px-4 py-2 text-xl hover:text-accent">-</button>
              <span className="px-4 py-2 font-bold">{qty}</span>
              <button onClick={() => setQty(qty+1)} className="px-4 py-2 text-xl hover:text-accent">+</button>
            </div>
          </div>
          <button disabled={!product.in_stock}
            onClick={() => { for(let i=0;i<qty;i++) addItem({id:product.id,name_ar:product.name_ar,price:product.price,image_path:product.image_path}); toast.success(`تمت إضافة ${qty} للسلة 🛒`); }}
            className="accent-btn w-full flex items-center justify-center gap-2 disabled:opacity-40">
            <ShoppingCart className="w-5 h-5" />
            {product.in_stock ? 'أضف إلى السلة' : 'نفد المخزون'}
          </button>
        </div>
      </div>
      {related.length > 0 && (
        <div>
          <h2 className="text-2xl font-black mb-6">منتجات مشابهة</h2>
          <div className="grid grid-cols-2 md:grid-cols-4 gap-4">
            {related.map(p => <ProductCard key={p.id} product={p} />)}
          </div>
        </div>
      )}
    </motion.div>
  );
}
