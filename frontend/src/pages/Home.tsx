import { useEffect, useState } from 'react';
import { Link } from 'react-router-dom';
import { motion } from 'framer-motion';
import { Truck, Leaf, Package, Clock, Star, ChevronLeft } from 'lucide-react';
import { Swiper, SwiperSlide } from 'swiper/react';
import { Navigation, Pagination, Autoplay } from 'swiper/modules';
import 'swiper/css';
import 'swiper/css/navigation';
import 'swiper/css/pagination';

import Particles from '../components/ui/Particles';
import SectionTitle from '../components/ui/SectionTitle';
import ProductCard from '../components/ui/ProductCard';
import LoadingSpinner from '../components/ui/LoadingSpinner';
import { publicApi } from '../api';
import { Product, Category, StoreSettings } from '../types';
import { useThemeStore } from '../store/themeStore';

const WHY_US = [
  { icon: <Leaf size={28} />, title: 'مكونات طبيعية', desc: 'نستخدم أجود المكونات الطبيعية الطازجة في جميع منتجاتنا' },
  { icon: <Clock size={28} />, title: 'طازج يومياً', desc: 'يُحضَّر منتجاتنا يومياً لضمان أقصى درجات الطزاجة' },
  { icon: <Truck size={28} />, title: 'توصيل سريع', desc: 'نوصل طلبك في أسرع وقت ممكن وبكل عناية' },
  { icon: <Package size={28} />, title: 'تغليف فاخر', desc: 'تغليف أنيق يجعل منتجاتنا هدية مثالية لكل مناسبة' },
];

const TESTIMONIALS = [
  { name: 'أم محمد الغامدي', city: 'الرياض', rating: 5, text: 'ماشاءالله أحلى كيك شوكولاتة جربته في حياتي! التغليف روعة والطعم أحلى' },
  { name: 'سارة العتيبي', city: 'جدة', rating: 5, text: 'تمر المجدول كأنه من الجنة، حلو جداً والكمية وافية. أنصح الجميع' },
  { name: 'عبدالله الدوسري', city: 'الدمام', rating: 5, text: 'اطلبت المكسرات المشكلة وجاءت طازجة ومقرمشة. التوصيل كان سريع جداً' },
  { name: 'نورة القحطاني', city: 'مكة', rating: 5, text: 'كنافة نابلسية ولا أحلى! بالضبط زي البيت، الله يبارك فيكم' },
  { name: 'خالد الشمري', city: 'القصيم', rating: 5, text: 'هدية التمور الملكية كانت مفاجأة رائعة لزوجتي، اتعجبت من التغليف الفاخر' },
];

interface Props {
  settings: StoreSettings;
}

export default function Home({ settings }: Props) {
  const [featured, setFeatured] = useState<Product[]>([]);
  const [categories, setCategories] = useState<Category[]>([]);
  const [loading, setLoading] = useState(true);
  const { theme } = useThemeStore();
  const accentColor = theme === 'gold' ? '#D4AF37' : theme === 'turquoise' ? '#00BCD4' : '#E91E63';
  const accentColor2 = theme === 'gold' ? '#8B1A1A' : theme === 'turquoise' ? '#1a6b3a' : '#C9A84C';

  useEffect(() => {
    Promise.all([
      publicApi.getProducts({ featured: 'true', limit: '8' }),
      publicApi.getCategories(),
    ]).then(([prodRes, catRes]) => {
      setFeatured(prodRes.data.products);
      setCategories(catRes.data);
    }).finally(() => setLoading(false));
  }, []);

  return (
    <div>
      {/* Hero Section */}
      <section className="relative min-h-screen flex items-center overflow-hidden" style={{ background: 'var(--theme-bg)' }}>
        <Particles count={20} />
        <div className="grain-overlay" />

        {/* Background gradient */}
        <div
          className="absolute inset-0"
          style={{
            background: `radial-gradient(ellipse at 30% 50%, ${accentColor}15 0%, transparent 70%), radial-gradient(ellipse at 70% 20%, ${accentColor2}10 0%, transparent 60%)`,
          }}
        />

        <div className="relative z-10 max-w-7xl mx-auto px-6 text-center py-32">
          <motion.div
            initial={{ opacity: 0, y: 30 }}
            animate={{ opacity: 1, y: 0 }}
            transition={{ duration: 0.8 }}
          >
            <motion.div
              initial={{ scale: 0.8, opacity: 0 }}
              animate={{ scale: 1, opacity: 1 }}
              transition={{ delay: 0.2 }}
              className="inline-block px-5 py-2 rounded-full text-sm font-semibold mb-6"
              style={{ background: `${accentColor}20`, border: `1px solid ${accentColor}40`, color: accentColor }}
            >
              ✨ أصالة الطعم السعودي منذ سنين
            </motion.div>

            <h1 className="text-display font-black mb-6 leading-tight" style={{ color: 'var(--theme-text)' }}>
              <span style={{ color: accentColor }}>حلويات</span>
              {' '}
              <span className="gradient-text">الأصيل</span>
            </h1>

            <p className="text-xl opacity-70 mb-8 max-w-2xl mx-auto leading-relaxed" style={{ color: 'var(--theme-text)' }}>
              {settings.tagline_ar || 'أجود الحلويات السعودية الأصيلة، مصنوعة بحب وعناية من أفضل المكونات الطبيعية'}
            </p>

            <div className="flex flex-wrap gap-4 justify-center">
              <Link to="/products">
                <motion.button whileHover={{ scale: 1.05 }} whileTap={{ scale: 0.95 }} className="btn-primary text-lg px-8 py-4">
                  تسوق الآن ✨
                </motion.button>
              </Link>
              <Link to="/about">
                <motion.button whileHover={{ scale: 1.05 }} whileTap={{ scale: 0.95 }} className="btn-ghost text-lg px-8 py-4">
                  من نحن
                </motion.button>
              </Link>
            </div>
          </motion.div>

          {/* Scroll indicator */}
          <motion.div
            animate={{ y: [0, 10, 0] }}
            transition={{ repeat: Infinity, duration: 1.5 }}
            className="absolute bottom-8 left-1/2 -translate-x-1/2 flex flex-col items-center gap-1 opacity-40"
            style={{ color: 'var(--theme-text)' }}
          >
            <span className="text-xs">اكتشف</span>
            <div className="w-px h-8 opacity-50" style={{ background: 'var(--theme-accent)' }} />
          </motion.div>
        </div>
      </section>

      {/* Categories */}
      <section className="py-20 px-4 max-w-7xl mx-auto">
        <SectionTitle title="تصفح حسب الفئة" subtitle="اختر من أجود تشكيلاتنا المميزة" />
        {loading ? <LoadingSpinner /> : (
          <div className="grid grid-cols-2 md:grid-cols-3 lg:grid-cols-5 gap-4">
            {categories.map((cat, i) => (
              <motion.div
                key={cat.id}
                initial={{ opacity: 0, y: 20 }}
                whileInView={{ opacity: 1, y: 0 }}
                viewport={{ once: true }}
                transition={{ delay: i * 0.1 }}
              >
                <Link to={`/products?category=${cat.id}`}>
                  <motion.div
                    whileHover={{ y: -6, scale: 1.02 }}
                    className="glass-card p-5 text-center cursor-pointer"
                    style={{ transition: 'all 0.3s' }}
                  >
                    <div className="text-4xl mb-3">{cat.icon}</div>
                    <div className="font-bold text-sm mb-1" style={{ color: 'var(--theme-text)' }}>{cat.name_ar}</div>
                    <div className="text-xs opacity-50" style={{ color: 'var(--theme-text)' }}>
                      {cat.product_count} منتج
                    </div>
                  </motion.div>
                </Link>
              </motion.div>
            ))}
          </div>
        )}
      </section>

      {/* Featured Products */}
      <section className="py-20 px-4 max-w-7xl mx-auto">
        <div className="flex items-center justify-between mb-10">
          <SectionTitle title="المنتجات المميزة" subtitle="اختيارنا لأفضل ما لدينا" />
          <Link to="/products?sort=popular">
            <button className="btn-ghost flex items-center gap-2 text-sm whitespace-nowrap">
              عرض الكل
              <ChevronLeft size={16} />
            </button>
          </Link>
        </div>

        {loading ? <LoadingSpinner /> : (
          <div className="hidden md:block">
            <Swiper
              modules={[Navigation, Pagination, Autoplay]}
              spaceBetween={20}
              slidesPerView={4}
              navigation
              pagination={{ clickable: true }}
              autoplay={{ delay: 3500, disableOnInteraction: false }}
              breakpoints={{
                640: { slidesPerView: 2 },
                768: { slidesPerView: 3 },
                1024: { slidesPerView: 4 },
              }}
              className="pb-12"
            >
              {featured.map((p) => (
                <SwiperSlide key={p.id}>
                  <ProductCard product={p} />
                </SwiperSlide>
              ))}
            </Swiper>
          </div>
        )}

        {/* Mobile grid */}
        {!loading && (
          <div className="md:hidden grid grid-cols-2 gap-4">
            {featured.slice(0, 4).map((p) => (
              <ProductCard key={p.id} product={p} />
            ))}
          </div>
        )}
      </section>

      {/* Why Us */}
      <section className="py-20 px-4" style={{ background: 'rgba(0,0,0,0.2)' }}>
        <div className="max-w-7xl mx-auto">
          <SectionTitle title="لماذا نحن؟" subtitle="نقدم لك تجربة فريدة لا تُنسى" />
          <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-4 gap-6">
            {WHY_US.map((item, i) => (
              <motion.div
                key={i}
                initial={{ opacity: 0, y: 30 }}
                whileInView={{ opacity: 1, y: 0 }}
                viewport={{ once: true }}
                transition={{ delay: i * 0.15 }}
                className="glass-card p-6 text-center glass-card-hover"
              >
                <div
                  className="w-14 h-14 rounded-2xl flex items-center justify-center mx-auto mb-4"
                  style={{ background: `${accentColor}20`, color: accentColor }}
                >
                  {item.icon}
                </div>
                <h3 className="font-bold text-lg mb-2" style={{ color: 'var(--theme-text)' }}>{item.title}</h3>
                <p className="text-sm opacity-60 leading-relaxed" style={{ color: 'var(--theme-text)' }}>{item.desc}</p>
              </motion.div>
            ))}
          </div>
        </div>
      </section>

      {/* Testimonials */}
      <section className="py-20 px-4 max-w-7xl mx-auto">
        <SectionTitle title="ماذا يقول عملاؤنا" subtitle="آراء حقيقية من عملاء سعداء" />
        <Swiper
          modules={[Pagination, Autoplay]}
          spaceBetween={20}
          slidesPerView={1}
          pagination={{ clickable: true }}
          autoplay={{ delay: 4000 }}
          breakpoints={{
            640: { slidesPerView: 2 },
            1024: { slidesPerView: 3 },
          }}
          className="pb-12"
        >
          {TESTIMONIALS.map((t, i) => (
            <SwiperSlide key={i}>
              <motion.div
                initial={{ opacity: 0 }}
                whileInView={{ opacity: 1 }}
                viewport={{ once: true }}
                className="glass-card p-6 h-full"
              >
                <div className="flex mb-3">
                  {[...Array(t.rating)].map((_, j) => (
                    <Star key={j} size={14} fill={accentColor} color={accentColor} />
                  ))}
                </div>
                <p className="text-sm leading-relaxed mb-4 opacity-80" style={{ color: 'var(--theme-text)' }}>
                  "{t.text}"
                </p>
                <div>
                  <div className="font-bold text-sm" style={{ color: accentColor }}>{t.name}</div>
                  <div className="text-xs opacity-50" style={{ color: 'var(--theme-text)' }}>{t.city}</div>
                </div>
              </motion.div>
            </SwiperSlide>
          ))}
        </Swiper>
      </section>

      {/* CTA Banner */}
      <section className="py-16 px-4">
        <div className="max-w-4xl mx-auto">
          <motion.div
            initial={{ opacity: 0, scale: 0.95 }}
            whileInView={{ opacity: 1, scale: 1 }}
            viewport={{ once: true }}
            className="glass-card p-10 text-center relative overflow-hidden"
            style={{ boxShadow: `0 0 60px ${accentColor}20` }}
          >
            <div
              className="absolute inset-0 opacity-10"
              style={{ background: `linear-gradient(135deg, ${accentColor}, ${accentColor2})` }}
            />
            <div className="relative z-10">
              <h2 className="text-3xl font-black mb-3" style={{ color: 'var(--theme-text)' }}>
                اطلب عبر واتساب الآن
              </h2>
              <p className="opacity-70 mb-6" style={{ color: 'var(--theme-text)' }}>
                تواصل معنا مباشرة لتلقي أفضل الحلويات في أسرع وقت
              </p>
              <a
                href={`https://wa.me/${settings.whatsapp || '966501234567'}`}
                target="_blank"
                rel="noreferrer"
              >
                <motion.button whileHover={{ scale: 1.05 }} className="btn-primary text-lg px-10 py-4">
                  💬 تواصل عبر واتساب
                </motion.button>
              </a>
            </div>
          </motion.div>
        </div>
      </section>
    </div>
  );
}
