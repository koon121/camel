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
