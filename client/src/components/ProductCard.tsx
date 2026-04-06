import { Link } from 'react-router-dom';
import { ShoppingCart } from 'lucide-react';
import { motion } from 'framer-motion';
import { useCartStore } from '../store/cartStore';
import toast from 'react-hot-toast';

interface Props { product: any; index?: number; }

export default function ProductCard({ product, index = 0 }: Props) {
  const addItem = useCartStore(s => s.addItem);
  const hasDiscount = product.sale_price && product.sale_price > 0 && product.sale_price < product.price;
  const displayPrice = hasDiscount ? product.sale_price : product.price;
  const isSale = hasDiscount || product.badge === 'تخفيض';
  const isExpress = product.badge === 'سريع';

  const handleAdd = (e: React.MouseEvent) => {
    e.preventDefault();
    if (!product.in_stock) return;
    addItem({ id: product.id, name_ar: product.name_ar, price: displayPrice, image_path: product.image_path });
    toast.success('أُضيف إلى السلة 🛒', { className: 'liquid-toast' });
  };

  return (
    <motion.div
      initial={{ opacity: 0, y: 16 }}
      whileInView={{ opacity: 1, y: 0 }}
      transition={{ delay: index * 0.05, duration: 0.4 }}
      viewport={{ once: true }}>
      <Link to={`/products/${product.id}`} style={{ textDecoration: 'none', color: 'inherit', display: 'block', borderRadius: 16, overflow: 'hidden', background: 'var(--glass)', border: '1px solid var(--border)', transition: 'all 0.35s ease' }} className="product-card-link">
        {/* Image */}
        <div style={{ position: 'relative', aspectRatio: '1', overflow: 'hidden', background: 'var(--glass2)' }}>
          <img src={product.image_path} alt={product.name_ar}
            style={{ width: '100%', height: '100%', objectFit: 'cover', display: 'block', transition: 'transform 0.5s ease' }}
            onError={e => { (e.target as HTMLImageElement).src = `https://picsum.photos/seed/${product.id}/400/400`; }} />

          {/* Badges */}
          <div style={{ position: 'absolute', top: 10, right: 10, left: 10, display: 'flex', justifyContent: 'space-between' }}>
            {isSale && (
              <span style={{ background: 'rgba(255,255,255,0.92)', backdropFilter: 'blur(8px)', color: '#6B5B45', padding: '5px 14px', borderRadius: 50, fontSize: '0.75rem', fontWeight: 600, fontFamily: 'Tajawal,sans-serif' }}>
                Sale
              </span>
            )}
            {isExpress && (
              <div style={{ background: 'rgba(255,255,255,0.95)', backdropFilter: 'blur(8px)', borderRadius: 8, padding: '4px 8px', border: '1.5px solid #EE2200', display: 'flex', flexDirection: 'column', alignItems: 'center' }}>
                <span style={{ color: '#EE2200', fontSize: '0.6rem', fontWeight: 800 }}>EXPRESS</span>
                <span style={{ color: '#EE2200', fontSize: '0.58rem', fontWeight: 700 }}>DELIVERY</span>
                <div style={{ background: '#EE2200', borderRadius: 4, padding: '1px 6px', marginTop: 1 }}>
                  <span style={{ color: '#fff', fontSize: '0.65rem', fontWeight: 900 }}>60 min</span>
                </div>
              </div>
            )}
            {!isSale && !isExpress && product.badge && (
              <span style={{ background: 'rgba(255,255,255,0.92)', backdropFilter: 'blur(8px)', color: '#6B5B45', padding: '5px 14px', borderRadius: 50, fontSize: '0.72rem', fontWeight: 600, fontFamily: 'Tajawal,sans-serif' }}>
                {product.badge}
              </span>
            )}
          </div>

          {!product.in_stock && (
            <div style={{ position: 'absolute', inset: 0, background: 'rgba(0,0,0,0.4)', display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
              <span style={{ color: '#fff', fontWeight: 700, fontFamily: 'Tajawal,sans-serif' }}>نفد المخزون</span>
            </div>
          )}
        </div>

        {/* Info */}
        <div style={{ padding: '14px 14px 16px' }}>
          {product.category_name && (
            <p style={{ color: 'var(--text-dim)', fontSize: '0.72rem', margin: '0 0 4px', fontFamily: 'Tajawal,sans-serif' }}>
              {product.category_name}
            </p>
          )}
          <h3 style={{ fontFamily: 'Tajawal,sans-serif', fontWeight: 500, fontSize: '0.9rem', margin: '0 0 10px', lineHeight: 1.45, color: 'var(--text)', display: '-webkit-box', WebkitLineClamp: 2, WebkitBoxOrient: 'vertical', overflow: 'hidden' }}>
            {product.name_ar}
          </h3>
          <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'space-between', gap: 8 }}>
            <div>
              {hasDiscount && (
                <p style={{ margin: '0 0 1px', color: 'var(--text-dim)', fontSize: '0.78rem', textDecoration: 'line-through', fontFamily: 'Tajawal,sans-serif' }}>
                  {product.price.toFixed(2)} ﷼
                </p>
              )}
              <p style={{ margin: 0, fontFamily: '"El Messiri",serif', fontWeight: 900, fontSize: '1.1rem', color: 'var(--text)' }}>
                {displayPrice.toFixed(2)} <span style={{ fontSize: '0.7em', fontWeight: 500, color: 'var(--text-muted)' }}>﷼</span>
              </p>
            </div>
            <button onClick={handleAdd} disabled={!product.in_stock} style={{ width: 38, height: 38, borderRadius: 10, background: 'var(--accent)', color: '#fff', border: 'none', cursor: product.in_stock ? 'pointer' : 'not-allowed', display: 'flex', alignItems: 'center', justifyContent: 'center', flexShrink: 0, opacity: product.in_stock ? 1 : 0.4, transition: 'all 0.2s' }}>
              <ShoppingCart size={16} />
            </button>
          </div>
        </div>
      </Link>
    </motion.div>
  );
}
