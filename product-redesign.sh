#!/bin/bash
set -e
echo "🎨 تحديث تصميم المنتجات + ثيم فاتح..."

BASE="/var/www/halawa-store"
CLIENT="$BASE/client/src"

# ============================================================
# 1. LIGHT CREAM THEME — مطابق للصورة
# ============================================================
cat >> $CLIENT/index.css << 'CREAMCSS'

/* ===== CREAM LIGHT THEME ===== */
.theme-cream {
  --bg-deep:     #F8F5F0;
  --bg-mid:      #FFFFFF;
  --bg-surface:  #FFFFFF;
  --glass:       rgba(255,255,255,0.9);
  --glass2:      rgba(248,245,240,0.95);
  --border:      rgba(0,0,0,0.08);
  --border-soft: rgba(0,0,0,0.05);
  --accent:      #2C2C2C;
  --accent-lite: #555555;
  --accent-deep: #1A1A1A;
  --accent2:     #C9A84C;
  --glow:        rgba(0,0,0,0.1);
  --glow-soft:   rgba(0,0,0,0.05);
  --text:        #1A1A1A;
  --text-muted:  rgba(26,26,26,0.55);
  --text-dim:    rgba(26,26,26,0.35);
}

/* Override body for cream */
.theme-cream body {
  background: #F8F5F0 !important;
  color: #1A1A1A !important;
}
.theme-cream body::before { display: none; }
.theme-cream body::after  { display: none; }

/* Cards */
.theme-cream .glass-card,
.theme-cream .glass {
  background: #FFFFFF !important;
  border: 1px solid rgba(0,0,0,0.07) !important;
  box-shadow: 0 2px 16px rgba(0,0,0,0.06) !important;
}
.theme-cream .glass-card:hover,
.theme-cream .glass:hover {
  box-shadow: 0 8px 32px rgba(0,0,0,0.1) !important;
  border-color: rgba(0,0,0,0.12) !important;
  transform: translateY(-3px);
}

/* Buttons */
.theme-cream .accent-btn,
.theme-cream .btn-primary {
  background: #1A1A1A !important;
  color: #fff !important;
  box-shadow: none !important;
}
.theme-cream .accent-btn:hover,
.theme-cream .btn-primary:hover {
  background: #333 !important;
  box-shadow: 0 4px 16px rgba(0,0,0,0.2) !important;
}

/* Inputs */
.theme-cream input,
.theme-cream textarea,
.theme-cream select {
  background: #F8F5F0 !important;
  border: 1px solid rgba(0,0,0,0.1) !important;
  color: #1A1A1A !important;
}
.theme-cream input:focus,
.theme-cream textarea:focus,
.theme-cream select:focus {
  border-color: #1A1A1A !important;
  box-shadow: 0 0 0 3px rgba(0,0,0,0.08) !important;
}

/* Navbar */
.theme-cream .navbar.scrolled {
  background: rgba(248,245,240,0.95) !important;
  border-bottom: 1px solid rgba(0,0,0,0.08) !important;
}

/* Text */
.theme-cream .text-accent { color: #1A1A1A !important; }
.theme-cream .text-muted  { color: rgba(26,26,26,0.55) !important; }

/* Product sale price */
.price-original {
  text-decoration: line-through;
  color: var(--text-muted);
  font-size: 0.85em;
}
.price-sale {
  color: #1A1A1A;
  font-weight: 900;
}
.theme-cream .price-sale { color: #1A1A1A; }

/* Sale badge */
.badge-sale {
  background: #F5F0E8;
  color: #8B7355;
  border: none;
  padding: 4px 12px;
  border-radius: 50px;
  font-size: 0.75rem;
  font-weight: 600;
  letter-spacing: 0.02em;
}

/* Express badge */
.badge-express {
  background: #FFF0F0;
  color: #CC2200;
  border: 1px solid #FFD0C0;
  padding: 3px 10px;
  border-radius: 50px;
  font-size: 0.7rem;
  font-weight: 700;
}

/* Bottom nav — cream */
.theme-cream nav[style*="fixed"][style*="bottom"] {
  background: rgba(255,255,255,0.95) !important;
  border-top: 1px solid rgba(0,0,0,0.08) !important;
}
CREAMCSS

# ============================================================
# 2. PRODUCT CARD — مطابق للصورة المرجعية
# ============================================================
cat > $CLIENT/components/ProductCard.tsx << 'EOF'
import { Link } from 'react-router-dom';
import { ShoppingCart, Clock } from 'lucide-react';
import { motion } from 'framer-motion';
import { useCartStore } from '../store/cartStore';
import toast from 'react-hot-toast';

interface Props {
  product: any;
  index?: number;
}

export default function ProductCard({ product, index = 0 }: Props) {
  const addItem = useCartStore(s => s.addItem);
  const hasDiscount = product.sale_price && product.sale_price > 0 && product.sale_price < product.price;
  const displayPrice = hasDiscount ? product.sale_price : product.price;
  const isExpress = product.badge === 'سريع' || product.delivery_fast;
  const isSale = hasDiscount || product.badge === 'تخفيض' || product.badge === 'Sale';

  const handleAdd = (e: React.MouseEvent) => {
    e.preventDefault();
    if (!product.in_stock) return;
    addItem({
      id: product.id,
      name_ar: product.name_ar,
      price: displayPrice,
      image_path: product.image_path,
    });
    toast.success(`أُضيف إلى السلة 🛒`, { className: 'liquid-toast' });
  };

  return (
    <motion.div
      initial={{ opacity: 0, y: 16 }}
      whileInView={{ opacity: 1, y: 0 }}
      transition={{ delay: index * 0.05, duration: 0.4, ease: [0.23, 1, 0.32, 1] }}
      viewport={{ once: true }}
    >
      <Link to={`/products/${product.id}`}
        style={{ textDecoration: 'none', color: 'inherit', display: 'block' }}
        className="glass-card"
        style={{
          textDecoration: 'none',
          color: 'inherit',
          display: 'block',
          borderRadius: 16,
          overflow: 'hidden',
          transition: 'all 0.35s cubic-bezier(0.23,1,0.32,1)',
        }}>

        {/* Image */}
        <div style={{ position: 'relative', aspectRatio: '1', overflow: 'hidden', background: 'var(--glass2)' }}>
          <img
            src={product.image_path}
            alt={product.name_ar}
            style={{ width: '100%', height: '100%', objectFit: 'cover', display: 'block', transition: 'transform 0.5s ease' }}
            onError={e => { (e.target as HTMLImageElement).src = `https://picsum.photos/seed/${product.id}/400/400`; }}
          />

          {/* Top badges */}
          <div style={{ position: 'absolute', top: 10, right: 10, left: 10, display: 'flex', justifyContent: 'space-between', alignItems: 'flex-start' }}>
            {/* Sale badge */}
            {(isSale || !product.in_stock) && (
              <span className={!product.in_stock ? 'badge-sold' : 'badge-sale'}
                style={{ display: 'inline-block', padding: '5px 14px', borderRadius: 50, fontSize: '0.75rem', fontWeight: 600, fontFamily: 'Tajawal,sans-serif', background: !product.in_stock ? 'rgba(0,0,0,0.6)' : 'rgba(255,255,255,0.92)', color: !product.in_stock ? '#fff' : '#6B5B45', backdropFilter: 'blur(8px)' }}>
                {!product.in_stock ? 'نفد' : 'Sale'}
              </span>
            )}

            {/* Express badge */}
            {isExpress && (
              <div style={{ background: 'rgba(255,255,255,0.95)', backdropFilter: 'blur(8px)', borderRadius: 8, padding: '4px 8px', display: 'flex', flexDirection: 'column', alignItems: 'center', border: '1.5px solid #EE2200' }}>
                <span style={{ color: '#EE2200', fontSize: '0.6rem', fontWeight: 800, letterSpacing: 0.5 }}>EXPRESS</span>
                <span style={{ color: '#EE2200', fontSize: '0.58rem', fontWeight: 700 }}>DELIVERY</span>
                <div style={{ background: '#EE2200', borderRadius: 4, padding: '1px 6px', marginTop: 1 }}>
                  <span style={{ color: '#fff', fontSize: '0.65rem', fontWeight: 900 }}>60 min</span>
                </div>
              </div>
            )}

            {/* Featured / New badge */}
            {!isSale && !isExpress && product.badge && product.badge !== 'نفاد' && (
              <span style={{ background: 'rgba(255,255,255,0.92)', backdropFilter: 'blur(8px)', color: '#6B5B45', padding: '5px 14px', borderRadius: 50, fontSize: '0.72rem', fontWeight: 600, fontFamily: 'Tajawal,sans-serif' }}>
                {product.badge}
              </span>
            )}
          </div>

          {/* Out of stock overlay */}
          {!product.in_stock && (
            <div style={{ position: 'absolute', inset: 0, background: 'rgba(0,0,0,0.35)', display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
              <span style={{ color: '#fff', fontWeight: 700, fontFamily: 'Tajawal,sans-serif', fontSize: '0.9rem' }}>نفد المخزون</span>
            </div>
          )}
        </div>

        {/* Info */}
        <div style={{ padding: '14px 14px 16px' }}>
          {/* Category */}
          {product.category_name && (
            <p style={{ color: 'var(--text-dim)', fontSize: '0.72rem', margin: '0 0 4px', fontFamily: 'Tajawal,sans-serif', letterSpacing: '0.03em' }}>
              {product.category_name}
            </p>
          )}

          {/* Name */}
          <h3 style={{
            fontFamily: 'Tajawal, sans-serif',
            fontWeight: 500,
            fontSize: 'clamp(0.82rem, 2vw, 0.95rem)',
            margin: '0 0 10px',
            lineHeight: 1.45,
            color: 'var(--text)',
            display: '-webkit-box',
            WebkitLineClamp: 2,
            WebkitBoxOrient: 'vertical',
            overflow: 'hidden',
          }}>
            {product.name_ar}
          </h3>

          {/* Price row */}
          <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'space-between', gap: 8 }}>
            <div>
              {hasDiscount && (
                <p style={{ margin: '0 0 1px', color: 'var(--text-dim)', fontSize: '0.8rem', textDecoration: 'line-through', fontFamily: 'Tajawal,sans-serif' }}>
                  {product.price.toFixed(2)} ﷼
                </p>
              )}
              <p style={{
                margin: 0,
                fontFamily: '"El Messiri", serif',
                fontWeight: 900,
                fontSize: 'clamp(1rem, 2.5vw, 1.2rem)',
                color: 'var(--text)',
              }}>
                {displayPrice.toFixed(2)} <span style={{ fontSize: '0.7em', fontWeight: 500, color: 'var(--text-muted)' }}>﷼</span>
              </p>
            </div>

            {/* Add to cart button */}
            <button
              onClick={handleAdd}
              disabled={!product.in_stock}
              style={{
                width: 38, height: 38, borderRadius: 10,
                background: 'var(--accent)', color: '#fff',
                border: 'none', cursor: product.in_stock ? 'pointer' : 'not-allowed',
                display: 'flex', alignItems: 'center', justifyContent: 'center',
                flexShrink: 0,
                opacity: product.in_stock ? 1 : 0.4,
                transition: 'all 0.2s ease',
              }}
            >
              <ShoppingCart size={16} />
            </button>
          </div>
        </div>
      </Link>
    </motion.div>
  );
}
EOF

# ============================================================
# 3. PRODUCTS PAGE — Clean grid matching reference
# ============================================================
cat > $CLIENT/pages/Products.tsx << 'EOF'
import { useEffect, useState } from 'react';
import { useSearchParams } from 'react-router-dom';
import { motion } from 'framer-motion';
import { Search, SlidersHorizontal, X } from 'lucide-react';
import ProductCard from '../components/ProductCard';
import LoadingSkeleton from '../components/LoadingSkeleton';
import api from '../lib/api';

export default function Products() {
  const [products, setProducts] = useState<any[]>([]);
  const [categories, setCategories] = useState<any[]>([]);
  const [total, setTotal] = useState(0);
  const [loading, setLoading] = useState(true);
  const [page, setPage] = useState(1);
  const [searchParams, setSearchParams] = useSearchParams();
  const [showFilters, setShowFilters] = useState(false);

  const category = searchParams.get('category') || '';
  const search = searchParams.get('search') || '';
  const sort = searchParams.get('sort') || 'newest';

  useEffect(() => { api.get('/categories').then(r => setCategories(r.data)); }, []);

  useEffect(() => {
    setLoading(true);
    api.get(`/products?category=${category}&search=${search}&sort=${sort}&page=${page}&limit=12`)
      .then(r => { setProducts(r.data.products || []); setTotal(r.data.total || 0); setLoading(false); });
  }, [category, search, sort, page]);

  const set = (k: string, v: string) => {
    const p = new URLSearchParams(searchParams);
    if (v) p.set(k, v); else p.delete(k);
    setSearchParams(p); setPage(1);
  };

  return (
    <motion.div initial={{ opacity: 0 }} animate={{ opacity: 1 }} style={{ minHeight: '100vh', paddingTop: 80 }}>
      {/* Header */}
      <div style={{ padding: '20px 20px 0', maxWidth: 1280, margin: '0 auto' }}>
        <h1 style={{ fontFamily: '"El Messiri",serif', fontSize: 'clamp(1.6rem,4vw,2.5rem)', fontWeight: 700, marginBottom: 4 }}>
          المنتجات
        </h1>
        <p style={{ color: 'var(--text-muted)', fontFamily: 'Tajawal,sans-serif', fontSize: '0.875rem', marginBottom: 20 }}>
          {total} منتج متوفر
        </p>

        {/* Search + Filter bar */}
        <div style={{ display: 'flex', gap: 10, marginBottom: 16, alignItems: 'center' }}>
          <div style={{ position: 'relative', flex: 1, maxWidth: 400 }}>
            <Search style={{ position: 'absolute', right: 12, top: '50%', transform: 'translateY(-50%)', width: 16, height: 16, color: 'var(--text-dim)', pointerEvents: 'none' }} />
            <input
              placeholder="ابحث عن منتج..."
              value={search}
              onChange={e => set('search', e.target.value)}
              style={{ paddingRight: 40, width: '100%', fontFamily: 'Tajawal,sans-serif' }}
            />
            {search && (
              <button onClick={() => set('search', '')} style={{ position: 'absolute', left: 10, top: '50%', transform: 'translateY(-50%)', background: 'none', border: 'none', cursor: 'pointer', color: 'var(--text-dim)', padding: 2 }}>
                <X size={14} />
              </button>
            )}
          </div>
          <button onClick={() => setShowFilters(!showFilters)} style={{
            display: 'flex', alignItems: 'center', gap: 6, padding: '10px 16px', borderRadius: 10,
            background: showFilters ? 'var(--accent)' : 'var(--glass)',
            color: showFilters ? '#fff' : 'var(--text)',
            border: '1px solid var(--border)', cursor: 'pointer', fontFamily: 'Tajawal,sans-serif', fontSize: '0.85rem', fontWeight: 600,
          }}>
            <SlidersHorizontal size={15} /> فلتر
          </button>
          <select value={sort} onChange={e => set('sort', e.target.value)}
            style={{ padding: '10px 14px', borderRadius: 10, fontFamily: 'Tajawal,sans-serif', fontSize: '0.85rem', minWidth: 130 }}>
            <option value="newest">الأحدث</option>
            <option value="cheapest">الأرخص</option>
            <option value="expensive">الأغلى</option>
            <option value="featured">المميزة</option>
          </select>
        </div>

        {/* Category pills */}
        {(showFilters || true) && (
          <div style={{ display: 'flex', gap: 8, flexWrap: 'nowrap', overflowX: 'auto', paddingBottom: 12, scrollbarWidth: 'none', WebkitOverflowScrolling: 'touch' }}>
            <button onClick={() => set('category', '')} style={{
              padding: '7px 18px', borderRadius: 50, whiteSpace: 'nowrap', flexShrink: 0,
              border: 'none', cursor: 'pointer', fontFamily: 'Tajawal,sans-serif', fontSize: '0.82rem', fontWeight: !category ? 700 : 500,
              background: !category ? 'var(--accent)' : 'var(--glass)',
              color: !category ? '#fff' : 'var(--text-muted)',
              transition: 'all 0.2s',
            }}>
              الكل
            </button>
            {categories.map(c => (
              <button key={c.id} onClick={() => set('category', String(c.id))} style={{
                padding: '7px 18px', borderRadius: 50, whiteSpace: 'nowrap', flexShrink: 0,
                border: 'none', cursor: 'pointer', fontFamily: 'Tajawal,sans-serif', fontSize: '0.82rem',
                fontWeight: category === String(c.id) ? 700 : 500,
                background: category === String(c.id) ? 'var(--accent)' : 'var(--glass)',
                color: category === String(c.id) ? '#fff' : 'var(--text-muted)',
                transition: 'all 0.2s',
              }}>
                {c.icon} {c.name_ar}
              </button>
            ))}
          </div>
        )}
      </div>

      {/* Products Grid */}
      <div style={{ padding: '0 16px 100px', maxWidth: 1280, margin: '0 auto' }}>
        <div style={{
          display: 'grid',
          gap: 'clamp(10px,2vw,20px)',
          gridTemplateColumns: 'repeat(2,1fr)',
        }}
          className="products-grid">
          {loading
            ? Array(8).fill(0).map((_, i) => <LoadingSkeleton key={i} />)
            : products.map((p, i) => <ProductCard key={p.id} product={p} index={i} />)
          }
        </div>

        {!loading && products.length === 0 && (
          <div style={{ textAlign: 'center', padding: 60, color: 'var(--text-muted)', fontFamily: 'Tajawal,sans-serif' }}>
            <div style={{ fontSize: 48, marginBottom: 12 }}>🔍</div>
            <p>لا توجد منتجات مطابقة للبحث</p>
          </div>
        )}

        {/* Pagination */}
        {total > 12 && (
          <div style={{ display: 'flex', justifyContent: 'center', gap: 8, marginTop: 32 }}>
            {Array(Math.ceil(total / 12)).fill(0).map((_, i) => (
              <button key={i} onClick={() => setPage(i + 1)} style={{
                width: 38, height: 38, borderRadius: 10, border: 'none', cursor: 'pointer',
                fontFamily: 'Tajawal,sans-serif', fontWeight: page === i + 1 ? 700 : 500,
                background: page === i + 1 ? 'var(--accent)' : 'var(--glass)',
                color: page === i + 1 ? '#fff' : 'var(--text-muted)',
                fontSize: '0.875rem', transition: 'all 0.2s',
              }}>
                {i + 1}
              </button>
            ))}
          </div>
        )}
      </div>

      <style>{`
        @media (min-width: 640px)  { .products-grid { grid-template-columns: repeat(3,1fr) !important; } }
        @media (min-width: 1024px) { .products-grid { grid-template-columns: repeat(4,1fr) !important; } }
        @media (min-width: 1280px) { .products-grid { grid-template-columns: repeat(5,1fr) !important; } }
      `}</style>
    </motion.div>
  );
}
EOF

# ============================================================
# 4. LOADING SKELETON — matches card style
# ============================================================
cat > $CLIENT/components/LoadingSkeleton.tsx << 'EOF'
export default function LoadingSkeleton() {
  return (
    <div style={{ borderRadius: 16, overflow: 'hidden', background: 'var(--glass)', border: '1px solid var(--border)' }}>
      <div style={{ aspectRatio: '1', background: 'var(--glass2)', animation: 'shimmer 1.5s infinite' }} />
      <div style={{ padding: '14px 14px 16px' }}>
        <div style={{ height: 10, width: '40%', borderRadius: 4, background: 'var(--glass2)', marginBottom: 8, animation: 'shimmer 1.5s infinite' }} />
        <div style={{ height: 14, width: '80%', borderRadius: 4, background: 'var(--glass2)', marginBottom: 4, animation: 'shimmer 1.5s infinite' }} />
        <div style={{ height: 14, width: '60%', borderRadius: 4, background: 'var(--glass2)', marginBottom: 12, animation: 'shimmer 1.5s infinite' }} />
        <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
          <div style={{ height: 20, width: '35%', borderRadius: 4, background: 'var(--glass2)', animation: 'shimmer 1.5s infinite' }} />
          <div style={{ width: 38, height: 38, borderRadius: 10, background: 'var(--glass2)', animation: 'shimmer 1.5s infinite' }} />
        </div>
      </div>
    </div>
  );
}
EOF

# ============================================================
# 5. ADD CREAM THEME to theme store + admin theme page
# ============================================================
cat > $CLIENT/store/themeStore.ts << 'EOF'
import { create } from 'zustand';

export type Theme = 'velvet' | 'cream' | 'violet' | 'apple' | 'gold' | 'turquoise' | 'rose';

interface ThemeStore {
  theme: Theme;
  setTheme: (t: Theme) => void;
}

const saved = (localStorage.getItem('theme') || 'velvet') as Theme;
document.documentElement.className = `theme-${saved}`;

export const useThemeStore = create<ThemeStore>((set) => ({
  theme: saved,
  setTheme: (theme) => {
    document.documentElement.className = `theme-${theme}`;
    localStorage.setItem('theme', theme);
    set({ theme });
  }
}));
EOF

# ============================================================
# 6. UPDATE DB — set cream as active theme option
# ============================================================
cd $BASE/server
node -e "
const db = require('better-sqlite3')('./database.sqlite');
// Add sale_price if not exists
try { db.prepare('ALTER TABLE products ADD COLUMN sale_price REAL DEFAULT 0').run(); } catch {}
db.close();
console.log('✅ DB updated');
" 2>/dev/null || true

echo "✅ تم!"
echo ""
echo "شغّل:"
echo "cd /var/www/halawa-store/client && npm run build && cd .. && pm2 restart halawa-api"
