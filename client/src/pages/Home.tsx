import { useEffect, useState } from 'react';
import { Link } from 'react-router-dom';
import { motion } from 'framer-motion';
import { ChevronLeft, Truck, Star, Shield, Clock } from 'lucide-react';
import ProductCard from '../components/ProductCard';
import LoadingSkeleton from '../components/LoadingSkeleton';
import api from '../lib/api';

export default function Home() {
  const [products, setProducts] = useState<any[]>([]);
  const [categories, setCategories] = useState<any[]>([]);
  const [banners, setBanners] = useState<any[]>([]);
  const [settings, setSettings] = useState<any>({});
  const [loading, setLoading] = useState(true);
  const [activeCat, setActiveCat] = useState('');

  useEffect(() => {
    Promise.all([
      api.get('/products?sort=featured&limit=8'),
      api.get('/categories'),
      api.get('/banners'),
      api.get('/settings/public'),
    ]).then(([p, c, b, s]) => {
      setProducts(p.data.products || []);
      setCategories(c.data || []);
      setBanners(b.data || []);
      setSettings(s.data || {});
      setLoading(false);
    });
  }, []);

  const loadByCat = (catId: string) => {
    setActiveCat(catId);
    setLoading(true);
    api.get(`/products?category=${catId}&limit=8`).then(r => {
      setProducts(r.data.products || []);
      setLoading(false);
    });
  };

  return (
    <div style={{ paddingTop: 114 }}>

      {/* ── BANNER CAROUSEL ── */}
      {banners.length > 0 && (
        <div style={{ marginBottom: 24, overflow: 'hidden' }}>
          {banners.slice(0, 1).map(banner => (
            <Link key={banner.id} to={banner.link || '/products'}
              className="banner-wrap"
              style={{ height: 'clamp(220px,40vw,480px)', display: 'block' }}>
              <img src={banner.image_path} alt={banner.title_ar} className="banner-img"
                onError={e => { (e.target as HTMLImageElement).src = 'https://images.unsplash.com/photo-1578985545062-69928b1d9587?w=1400&q=80'; }} />
              <div className={`banner-overlay pos-${banner.text_position || 'start'}`}>
                <div className="banner-content">
                  <motion.h2 className="banner-title" initial={{ opacity: 0, y: 20 }} animate={{ opacity: 1, y: 0 }} transition={{ delay: 0.2 }}>
                    {banner.title_ar}
                  </motion.h2>
                  {banner.subtitle_ar && (
                    <motion.p className="banner-sub" initial={{ opacity: 0 }} animate={{ opacity: 1 }} transition={{ delay: 0.35 }}>
                      {banner.subtitle_ar}
                    </motion.p>
                  )}
                  <motion.span className="accent-btn" initial={{ opacity: 0 }} animate={{ opacity: 1 }} transition={{ delay: 0.5 }}
                    style={{ display: 'inline-flex', borderRadius: 8 }}>
                    اضغط هنا 👆
                  </motion.span>
                </div>
              </div>
            </Link>
          ))}
        </div>
      )}

      {/* ── CATEGORY FILTER ── */}
      <div style={{ maxWidth: 1280, margin: '0 auto', padding: '0 16px 16px' }}>
        <div style={{ display: 'flex', gap: 8, overflowX: 'auto', paddingBottom: 4, scrollbarWidth: 'none', WebkitOverflowScrolling: 'touch', alignItems: 'center' }}>
          <button onClick={() => { setActiveCat(''); setLoading(true); api.get('/products?sort=featured&limit=8').then(r => { setProducts(r.data.products || []); setLoading(false); }); }}
            style={{ padding: '8px 18px', borderRadius: 50, border: `1.5px solid ${!activeCat ? 'var(--accent)' : 'var(--border)'}`, background: !activeCat ? 'var(--accent)' : 'var(--glass)', color: !activeCat ? '#fff' : 'var(--text-muted)', cursor: 'pointer', fontFamily: 'Tajawal,sans-serif', fontSize: '0.85rem', fontWeight: !activeCat ? 700 : 500, whiteSpace: 'nowrap', flexShrink: 0, transition: 'all 0.2s' }}>
            🔥 الكل
          </button>
          {categories.map(c => (
            <button key={c.id} onClick={() => loadByCat(String(c.id))}
              style={{ padding: '8px 18px', borderRadius: 50, border: `1.5px solid ${activeCat === String(c.id) ? 'var(--accent)' : 'var(--border)'}`, background: activeCat === String(c.id) ? 'var(--accent)' : 'var(--glass)', color: activeCat === String(c.id) ? '#fff' : 'var(--text-muted)', cursor: 'pointer', fontFamily: 'Tajawal,sans-serif', fontSize: '0.85rem', fontWeight: activeCat === String(c.id) ? 700 : 500, whiteSpace: 'nowrap', flexShrink: 0, transition: 'all 0.2s' }}>
              {c.icon} {c.name_ar}
            </button>
          ))}
        </div>
      </div>

      {/* ── PRODUCTS GRID ── */}
      <div style={{ maxWidth: 1280, margin: '0 auto', padding: '0 16px 24px' }}>
        <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'space-between', marginBottom: 16 }}>
          <h2 style={{ fontFamily: '"El Messiri",serif', fontSize: 'clamp(1.2rem,3vw,1.6rem)', fontWeight: 700, margin: 0 }}>
            {activeCat ? categories.find(c => String(c.id) === activeCat)?.name_ar || 'المنتجات' : 'منتجاتنا المميزة'}
          </h2>
          <Link to="/products" style={{ display: 'flex', alignItems: 'center', gap: 4, color: 'var(--accent)', textDecoration: 'none', fontFamily: 'Tajawal,sans-serif', fontSize: '0.85rem', fontWeight: 600 }}>
            المزيد <ChevronLeft size={16} />
          </Link>
        </div>
        <div className="grid-products">
          {loading ? Array(8).fill(0).map((_, i) => <LoadingSkeleton key={i} />) :
            products.map((p, i) => <ProductCard key={p.id} product={p} index={i} />)}
        </div>
      </div>

      {/* ── MORE BANNERS ── */}
      {banners.length > 1 && (
        <div style={{ maxWidth: 1280, margin: '0 auto', padding: '0 16px 24px', display: 'grid', gridTemplateColumns: 'repeat(auto-fit,minmax(280px,1fr))', gap: 12 }}>
          {banners.slice(1, 3).map(banner => (
            <Link key={banner.id} to={banner.link || '/products'} className="banner-wrap" style={{ height: 200, borderRadius: 16, overflow: 'hidden', display: 'block' }}>
              <img src={banner.image_path} alt={banner.title_ar} className="banner-img"
                onError={e => { (e.target as HTMLImageElement).src = 'https://images.unsplash.com/photo-1606312619070-d48b4c652a52?w=800&q=80'; }} />
              <div className="banner-overlay" style={{ borderRadius: 16 }}>
                <div className="banner-content">
                  <h3 style={{ fontFamily: '"El Messiri",serif', fontSize: 'clamp(1.2rem,3vw,1.8rem)', fontWeight: 700, color: '#fff', margin: 0 }}>{banner.title_ar}</h3>
                </div>
              </div>
            </Link>
          ))}
        </div>
      )}

      {/* ── WHY US ── */}
      <div style={{ background: 'var(--glass)', borderTop: '1px solid var(--border-soft)', borderBottom: '1px solid var(--border-soft)', padding: 'clamp(24px,4vw,48px) 16px', marginBottom: 24 }}>
        <div style={{ maxWidth: 1280, margin: '0 auto', display: 'grid', gridTemplateColumns: 'repeat(auto-fit,minmax(180px,1fr))', gap: 20 }}>
          {[
            { icon: <Truck size={28} />, t: 'توصيل سريع', d: 'لجميع مناطق المملكة' },
            { icon: <Star size={28} />, t: 'جودة مضمونة', d: 'مكونات طبيعية طازجة' },
            { icon: <Shield size={28} />, t: 'دفع آمن', d: 'جميع طرق الدفع متاحة' },
            { icon: <Clock size={28} />, t: 'خدمة 24/7', d: 'نحن دائماً هنا لخدمتك' },
          ].map((item, i) => (
            <motion.div key={i} initial={{ opacity: 0, y: 16 }} whileInView={{ opacity: 1, y: 0 }} transition={{ delay: i * 0.08 }} viewport={{ once: true }}
              style={{ display: 'flex', flexDirection: 'column', alignItems: 'center', textAlign: 'center', gap: 8 }}>
              <div style={{ color: 'var(--accent)' }}>{item.icon}</div>
              <p style={{ fontFamily: '"El Messiri",serif', fontWeight: 700, fontSize: '1rem', margin: 0 }}>{item.t}</p>
              <p style={{ color: 'var(--text-muted)', fontSize: '0.82rem', margin: 0, fontFamily: 'Tajawal,sans-serif' }}>{item.d}</p>
            </motion.div>
          ))}
        </div>
      </div>

    </div>
  );
}
