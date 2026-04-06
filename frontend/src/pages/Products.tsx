import { useEffect, useState, useCallback } from 'react';
import { useSearchParams } from 'react-router-dom';
import { motion, AnimatePresence } from 'framer-motion';
import { Search, SlidersHorizontal } from 'lucide-react';
import ProductCard from '../components/ui/ProductCard';
import LoadingSpinner from '../components/ui/LoadingSpinner';
import SectionTitle from '../components/ui/SectionTitle';
import { publicApi } from '../api';
import { Product, Category } from '../types';
import { useThemeStore } from '../store/themeStore';

const SORT_OPTIONS = [
  { value: 'newest', label: 'الأحدث' },
  { value: 'price_asc', label: 'الأرخص' },
  { value: 'price_desc', label: 'الأغلى' },
  { value: 'popular', label: 'الأكثر مبيعاً' },
];

export default function Products() {
  const [products, setProducts] = useState<Product[]>([]);
  const [categories, setCategories] = useState<Category[]>([]);
  const [total, setTotal] = useState(0);
  const [loading, setLoading] = useState(true);
  const [searchParams, setSearchParams] = useSearchParams();
  const { theme } = useThemeStore();
  const accentColor = theme === 'gold' ? '#D4AF37' : theme === 'turquoise' ? '#00BCD4' : '#E91E63';

  const category = searchParams.get('category') || '';
  const search = searchParams.get('search') || '';
  const sort = searchParams.get('sort') || 'newest';
  const page = parseInt(searchParams.get('page') || '1');

  const [localSearch, setLocalSearch] = useState(search);

  const fetchProducts = useCallback(async () => {
    setLoading(true);
    try {
      const params: Record<string, string> = { sort, page: String(page), limit: '12' };
      if (category) params.category = category;
      if (search) params.search = search;

      const res = await publicApi.getProducts(params);
      setProducts(res.data.products);
      setTotal(res.data.total);
    } finally {
      setLoading(false);
    }
  }, [category, search, sort, page]);

  useEffect(() => {
    publicApi.getCategories().then((r) => setCategories(r.data));
  }, []);

  useEffect(() => {
    fetchProducts();
  }, [fetchProducts]);

  const setParam = (key: string, value: string) => {
    const p = new URLSearchParams(searchParams);
    if (value) p.set(key, value);
    else p.delete(key);
    p.delete('page');
    setSearchParams(p);
  };

  const handleSearch = (e: React.FormEvent) => {
    e.preventDefault();
    setParam('search', localSearch);
  };

  const totalPages = Math.ceil(total / 12);

  return (
    <div className="min-h-screen pt-24 pb-16" style={{ background: 'var(--theme-bg)' }}>
      <div className="grain-overlay" />
      <div className="relative z-10 max-w-7xl mx-auto px-4">
        <SectionTitle title="جميع المنتجات" subtitle={`${total} منتج متاح`} />

        {/* Filters Row */}
        <div className="flex flex-wrap gap-4 mb-8 items-center justify-between">
          {/* Search */}
          <form onSubmit={handleSearch} className="flex-1 min-w-60 max-w-md">
            <div className="relative">
              <input
                type="text"
                value={localSearch}
                onChange={(e) => setLocalSearch(e.target.value)}
                placeholder="ابحث عن منتج..."
                className="theme-input pr-10 pl-4"
              />
              <button type="submit" className="absolute top-1/2 right-3 -translate-y-1/2" style={{ color: accentColor }}>
                <Search size={18} />
              </button>
            </div>
          </form>

          {/* Sort */}
          <div className="flex items-center gap-2">
            <SlidersHorizontal size={16} style={{ color: accentColor }} />
            <select
              value={sort}
              onChange={(e) => setParam('sort', e.target.value)}
              className="theme-input w-auto"
              style={{ paddingRight: '12px', paddingLeft: '12px' }}
            >
              {SORT_OPTIONS.map((opt) => (
                <option key={opt.value} value={opt.value}>{opt.label}</option>
              ))}
            </select>
          </div>
        </div>

        {/* Category Pills */}
        <div className="flex flex-wrap gap-2 mb-8">
          <button
            onClick={() => setParam('category', '')}
            className={`px-4 py-2 rounded-full text-sm font-semibold transition-all border`}
            style={{
              background: !category ? accentColor : 'var(--theme-card)',
              color: !category ? 'white' : 'var(--theme-text)',
              borderColor: !category ? accentColor : 'var(--theme-border)',
            }}
          >
            الكل
          </button>
          {categories.map((cat) => (
            <button
              key={cat.id}
              onClick={() => setParam('category', String(cat.id))}
              className="px-4 py-2 rounded-full text-sm font-semibold transition-all border"
              style={{
                background: category === String(cat.id) ? accentColor : 'var(--theme-card)',
                color: category === String(cat.id) ? 'white' : 'var(--theme-text)',
                borderColor: category === String(cat.id) ? accentColor : 'var(--theme-border)',
              }}
            >
              {cat.icon} {cat.name_ar}
            </button>
          ))}
        </div>

        {/* Products Grid */}
        {loading ? (
          <LoadingSpinner />
        ) : products.length === 0 ? (
          <div className="text-center py-20 opacity-50" style={{ color: 'var(--theme-text)' }}>
            <div className="text-5xl mb-4">🔍</div>
            <p>لا توجد منتجات تطابق بحثك</p>
          </div>
        ) : (
          <AnimatePresence mode="wait">
            <motion.div
              key={`${category}-${search}-${sort}-${page}`}
              initial={{ opacity: 0 }}
              animate={{ opacity: 1 }}
              exit={{ opacity: 0 }}
              className="grid grid-cols-2 md:grid-cols-3 lg:grid-cols-4 gap-5"
            >
              {products.map((p) => (
                <ProductCard key={p.id} product={p} />
              ))}
            </motion.div>
          </AnimatePresence>
        )}

        {/* Pagination */}
        {totalPages > 1 && (
          <div className="flex justify-center gap-2 mt-10">
            {[...Array(totalPages)].map((_, i) => (
              <button
                key={i}
                onClick={() => {
                  const p = new URLSearchParams(searchParams);
                  p.set('page', String(i + 1));
                  setSearchParams(p);
                }}
                className="w-9 h-9 rounded-full text-sm font-semibold transition-all border"
                style={{
                  background: page === i + 1 ? accentColor : 'var(--theme-card)',
                  color: page === i + 1 ? 'white' : 'var(--theme-text)',
                  borderColor: page === i + 1 ? accentColor : 'var(--theme-border)',
                }}
              >
                {i + 1}
              </button>
            ))}
          </div>
        )}
      </div>
    </div>
  );
}
