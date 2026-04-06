import { useEffect, useState } from 'react';
import { useParams, Link } from 'react-router-dom';
import { motion } from 'framer-motion';
import { ShoppingCart, ChevronRight, Plus, Minus, Star } from 'lucide-react';
import { publicApi } from '../api';
import { Product } from '../types';
import { useCartStore } from '../store/cartStore';
import { useThemeStore } from '../store/themeStore';
import ProductCard from '../components/ui/ProductCard';
import LoadingSpinner from '../components/ui/LoadingSpinner';
import SectionTitle from '../components/ui/SectionTitle';

export default function ProductDetail() {
  const { id } = useParams<{ id: string }>();
  const [product, setProduct] = useState<Product | null>(null);
  const [related, setRelated] = useState<Product[]>([]);
  const [quantity, setQuantity] = useState(1);
  const [added, setAdded] = useState(false);
  const [loading, setLoading] = useState(true);
  const [zoom, setZoom] = useState(false);

  const addItem = useCartStore((s) => s.addItem);
  const { theme } = useThemeStore();
  const accentColor = theme === 'gold' ? '#D4AF37' : theme === 'turquoise' ? '#00BCD4' : '#E91E63';

  useEffect(() => {
    if (!id) return;
    setLoading(true);
    publicApi.getProduct(parseInt(id)).then((res) => {
      setProduct(res.data.product);
      setRelated(res.data.related);
    }).finally(() => setLoading(false));
  }, [id]);

  const handleAdd = () => {
    if (!product) return;
    addItem(product, quantity);
    setAdded(true);
    setTimeout(() => setAdded(false), 2000);
  };

  if (loading) return <div className="pt-24"><LoadingSpinner /></div>;
  if (!product) return <div className="pt-24 text-center py-20 opacity-50" style={{ color: 'var(--theme-text)' }}>المنتج غير موجود</div>;

  return (
    <div className="min-h-screen pt-24 pb-16" style={{ background: 'var(--theme-bg)' }}>
      <div className="grain-overlay" />
      <div className="relative z-10 max-w-7xl mx-auto px-4">

        {/* Breadcrumb */}
        <nav className="flex items-center gap-2 text-sm mb-8 opacity-60" style={{ color: 'var(--theme-text)' }}>
          <Link to="/">الرئيسية</Link>
          <ChevronRight size={14} />
          <Link to="/products">المنتجات</Link>
          <ChevronRight size={14} />
          <span style={{ color: accentColor }}>{product.name_ar}</span>
        </nav>

        <div className="grid grid-cols-1 lg:grid-cols-2 gap-12 mb-20">
          {/* Image */}
          <motion.div
            initial={{ opacity: 0, x: 20 }}
            animate={{ opacity: 1, x: 0 }}
            className="glass-card overflow-hidden cursor-zoom-in"
            onClick={() => setZoom(!zoom)}
          >
            <motion.img
              src={product.image_path || `https://picsum.photos/seed/${product.id}/800/600`}
              alt={product.name_ar}
              className="w-full h-80 lg:h-96 object-cover"
              animate={{ scale: zoom ? 1.3 : 1 }}
              transition={{ duration: 0.4 }}
            />
          </motion.div>

          {/* Details */}
          <motion.div
            initial={{ opacity: 0, x: -20 }}
            animate={{ opacity: 1, x: 0 }}
            className="flex flex-col justify-center"
          >
            <div className="text-sm opacity-50 mb-2" style={{ color: 'var(--theme-text)' }}>
              {product.category_name_ar} {product.category_icon}
            </div>

            <h1 className="text-3xl font-black mb-2" style={{ color: 'var(--theme-text)' }}>
              {product.name_ar}
            </h1>
            <h2 className="text-lg opacity-50 mb-4" style={{ color: 'var(--theme-text)' }}>
              {product.name_en}
            </h2>

            {/* Rating */}
            <div className="flex items-center gap-2 mb-4">
              {[...Array(5)].map((_, i) => (
                <Star key={i} size={16} fill={accentColor} color={accentColor} />
              ))}
              <span className="text-sm opacity-50" style={{ color: 'var(--theme-text)' }}>(47 تقييم)</span>
            </div>

            <p className="opacity-70 leading-relaxed mb-6" style={{ color: 'var(--theme-text)' }}>
              {product.description_ar}
            </p>

            {/* Price */}
            <div className="text-4xl font-black mb-6" style={{ color: accentColor }}>
              {product.price.toFixed(0)} ﷼
            </div>

            {/* Badge */}
            {product.badge && (
              <div className={`badge w-fit mb-4 ${product.badge === 'جديد' ? 'badge-new' : 'badge-featured'}`}>
                {product.badge}
              </div>
            )}

            {product.in_stock ? (
              <>
                {/* Quantity */}
                <div className="flex items-center gap-4 mb-6">
                  <span className="font-semibold" style={{ color: 'var(--theme-text)' }}>الكمية:</span>
                  <div className="flex items-center gap-3 glass-card px-3 py-1">
                    <button
                      onClick={() => setQuantity((q) => Math.max(1, q - 1))}
                      className="p-1 rounded transition-colors"
                      style={{ color: accentColor }}
                    >
                      <Minus size={16} />
                    </button>
                    <span className="w-8 text-center font-bold" style={{ color: 'var(--theme-text)' }}>{quantity}</span>
                    <button
                      onClick={() => setQuantity((q) => q + 1)}
                      className="p-1 rounded transition-colors"
                      style={{ color: accentColor }}
                    >
                      <Plus size={16} />
                    </button>
                  </div>
                </div>

                {/* Add to Cart */}
                <motion.button
                  onClick={handleAdd}
                  whileHover={{ scale: 1.02 }}
                  whileTap={{ scale: 0.98 }}
                  className="btn-primary flex items-center gap-3 justify-center text-lg w-full md:w-auto md:px-12"
                  style={added ? { background: 'linear-gradient(135deg, #10b981, #059669)' } : {}}
                >
                  <ShoppingCart size={22} />
                  {added ? '✓ تمت الإضافة للسلة!' : 'أضف إلى السلة'}
                </motion.button>
              </>
            ) : (
              <div className="glass-card px-6 py-4 text-center" style={{ borderColor: 'rgba(239,68,68,0.3)', color: '#ef4444' }}>
                هذا المنتج غير متاح حالياً
              </div>
            )}

            {/* Info chips */}
            <div className="flex flex-wrap gap-3 mt-6">
              {['🌿 طبيعي 100%', '📦 تغليف فاخر', '🚚 توصيل سريع'].map((chip) => (
                <span key={chip} className="glass-card px-3 py-1.5 text-xs font-medium" style={{ color: 'var(--theme-text)' }}>
                  {chip}
                </span>
              ))}
            </div>
          </motion.div>
        </div>

        {/* Related */}
        {related.length > 0 && (
          <div>
            <SectionTitle title="منتجات مشابهة" />
            <div className="grid grid-cols-2 md:grid-cols-4 gap-5">
              {related.map((p) => (
                <ProductCard key={p.id} product={p} />
              ))}
            </div>
          </div>
        )}
      </div>
    </div>
  );
}
