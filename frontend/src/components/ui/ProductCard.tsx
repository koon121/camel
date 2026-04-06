import { useState } from 'react';
import { Link } from 'react-router-dom';
import { motion } from 'framer-motion';
import { ShoppingCart, Eye } from 'lucide-react';
import { Product } from '../../types';
import { useCartStore } from '../../store/cartStore';
import { useThemeStore } from '../../store/themeStore';

interface Props {
  product: Product;
}

export default function ProductCard({ product }: Props) {
  const [added, setAdded] = useState(false);
  const addItem = useCartStore((s) => s.addItem);
  const { theme } = useThemeStore();
  const accentColor = theme === 'gold' ? '#D4AF37' : theme === 'turquoise' ? '#00BCD4' : '#E91E63';

  const handleAdd = (e: React.MouseEvent) => {
    e.preventDefault();
    addItem(product);
    setAdded(true);
    setTimeout(() => setAdded(false), 1500);
  };

  const badgeClass = product.badge === 'جديد' ? 'badge-new' : product.badge === 'مميز' ? 'badge-featured' : 'badge-soldout';
  const badgeLabel = !product.in_stock ? 'نفاد' : product.badge;

  return (
    <motion.div
      layout
      initial={{ opacity: 0, y: 20 }}
      animate={{ opacity: 1, y: 0 }}
      whileHover={{ y: -6 }}
      className="glass-card overflow-hidden group cursor-pointer"
      style={{ transition: 'all 0.3s ease' }}
    >
      <Link to={`/products/${product.id}`}>
        {/* Image */}
        <div className="relative overflow-hidden h-48">
          <img
            src={product.image_path || `https://picsum.photos/seed/${product.id}/400/300`}
            alt={product.name_ar}
            className="w-full h-full object-cover transition-transform duration-500 group-hover:scale-110"
          />
          <div className="absolute inset-0 bg-gradient-to-t from-black/50 to-transparent" />

          {/* Badge */}
          {(badgeLabel || !product.in_stock) && (
            <div className={`absolute top-3 right-3 badge ${!product.in_stock ? 'badge-soldout' : badgeClass}`}>
              {!product.in_stock ? 'نفاد' : badgeLabel}
            </div>
          )}

          {/* Quick view overlay */}
          <div className="absolute inset-0 flex items-center justify-center opacity-0 group-hover:opacity-100 transition-opacity duration-300">
            <div className="flex gap-2">
              <motion.div
                whileTap={{ scale: 0.9 }}
                className="w-10 h-10 rounded-full flex items-center justify-center"
                style={{ background: 'rgba(0,0,0,0.7)', color: accentColor }}
              >
                <Eye size={18} />
              </motion.div>
            </div>
          </div>
        </div>

        {/* Content */}
        <div className="p-4">
          <div className="text-xs opacity-50 mb-1" style={{ color: 'var(--theme-text)' }}>
            {product.category_name_ar}
          </div>
          <h3 className="font-bold text-base mb-1 line-clamp-1" style={{ color: 'var(--theme-text)' }}>
            {product.name_ar}
          </h3>
          <p className="text-xs opacity-60 line-clamp-2 mb-3 leading-relaxed" style={{ color: 'var(--theme-text)' }}>
            {product.description_ar}
          </p>

          {/* Price + Add */}
          <div className="flex items-center justify-between">
            <div className="font-black text-lg" style={{ color: accentColor }}>
              {product.price.toFixed(0)} ﷼
            </div>
            {product.in_stock ? (
              <motion.button
                onClick={handleAdd}
                whileTap={{ scale: 0.9 }}
                className="flex items-center gap-1.5 px-3 py-1.5 rounded-lg text-sm font-semibold transition-all"
                style={{
                  background: added ? 'rgba(16,185,129,0.2)' : `rgba(${accentColor === '#D4AF37' ? '212,175,55' : accentColor === '#00BCD4' ? '0,188,212' : '233,30,99'},0.15)`,
                  color: added ? '#10b981' : accentColor,
                  border: `1px solid ${added ? 'rgba(16,185,129,0.3)' : 'var(--theme-border)'}`,
                }}
              >
                <ShoppingCart size={14} />
                {added ? 'أُضيف!' : 'أضف'}
              </motion.button>
            ) : (
              <span className="text-xs opacity-50" style={{ color: 'var(--theme-text)' }}>غير متاح</span>
            )}
          </div>
        </div>
      </Link>
    </motion.div>
  );
}
