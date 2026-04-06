import { motion } from 'framer-motion';
import { Award, Users, Package, Clock } from 'lucide-react';
import SectionTitle from '../components/ui/SectionTitle';
import { useThemeStore } from '../store/themeStore';

const TEAM = [
  { name: 'أحمد العسيري', role: 'المؤسس والمدير التنفيذي', emoji: '👨‍💼' },
  { name: 'فاطمة القرشي', role: 'رئيسة قسم الحلويات', emoji: '👩‍🍳' },
  { name: 'خالد المالكي', role: 'خبير التمور الفاخرة', emoji: '👨‍🍳' },
  { name: 'سارة الزهراني', role: 'مدير التسويق والمبيعات', emoji: '👩‍💼' },
];

const STATS = [
  { icon: <Package size={28} />, value: '200+', label: 'منتج متنوع' },
  { icon: <Clock size={28} />, value: '10+', label: 'سنوات خبرة' },
  { icon: <Users size={28} />, value: '5000+', label: 'عميل سعيد' },
  { icon: <Award size={28} />, value: '15+', label: 'جائزة تميز' },
];

export default function About() {
  const { theme } = useThemeStore();
  const accentColor = theme === 'gold' ? '#D4AF37' : theme === 'turquoise' ? '#00BCD4' : '#E91E63';

  return (
    <div className="min-h-screen pt-24 pb-16" style={{ background: 'var(--theme-bg)' }}>
      <div className="grain-overlay" />
      <div className="relative z-10 max-w-6xl mx-auto px-4">

        {/* Hero */}
        <motion.div
          initial={{ opacity: 0, y: 30 }}
          animate={{ opacity: 1, y: 0 }}
          className="text-center py-16"
        >
          <div className="text-7xl mb-6">🏆</div>
          <h1 className="text-display font-black mb-4" style={{ color: 'var(--theme-text)' }}>
            من <span style={{ color: accentColor }}>نحن</span>
          </h1>
          <p className="text-lg opacity-60 max-w-2xl mx-auto leading-relaxed" style={{ color: 'var(--theme-text)' }}>
            حلويات الأصيل — قصة أصالة وشغف بدأت منذ أكثر من عقد
          </p>
        </motion.div>

        {/* Story */}
        <div className="grid grid-cols-1 lg:grid-cols-2 gap-12 mb-20">
          <motion.div
            initial={{ opacity: 0, x: 20 }}
            whileInView={{ opacity: 1, x: 0 }}
            viewport={{ once: true }}
          >
            <img
              src="https://picsum.photos/seed/story/600/400"
              alt="قصتنا"
              className="w-full h-80 object-cover rounded-2xl"
              style={{ boxShadow: `0 20px 60px ${accentColor}20` }}
            />
          </motion.div>
          <motion.div
            initial={{ opacity: 0, x: -20 }}
            whileInView={{ opacity: 1, x: 0 }}
            viewport={{ once: true }}
            className="flex flex-col justify-center"
          >
            <h2 className="text-2xl font-black mb-4" style={{ color: accentColor }}>قصتنا</h2>
            <p className="opacity-70 leading-relaxed mb-4" style={{ color: 'var(--theme-text)' }}>
              بدأت رحلة حلويات الأصيل عام 2014 بشغف حقيقي نحو الحلويات السعودية الأصيلة. أردنا أن نحافظ على الطعم التقليدي الذي اشتقنا إليه، مع لمسة عصرية تلائم ذوق جيل اليوم.
            </p>
            <p className="opacity-70 leading-relaxed mb-4" style={{ color: 'var(--theme-text)' }}>
              من مطبخ صغير في الرياض، نمونا لنصبح واحدة من أبرز متاجر الحلويات في المملكة، مع فريق متخصص من أمهر صناع الحلوى.
            </p>
            <p className="opacity-70 leading-relaxed" style={{ color: 'var(--theme-text)' }}>
              اليوم، نفخر بتقديم أكثر من 200 منتج يجمع بين الأصالة والجودة، مع الحرص الدائم على استخدام أفضل المكونات الطبيعية.
            </p>
          </motion.div>
        </div>

        {/* Stats */}
        <div className="mb-20">
          <SectionTitle title="أرقام تتحدث عنّا" />
          <div className="grid grid-cols-2 lg:grid-cols-4 gap-6">
            {STATS.map((stat, i) => (
              <motion.div
                key={i}
                initial={{ opacity: 0, y: 20 }}
                whileInView={{ opacity: 1, y: 0 }}
                viewport={{ once: true }}
                transition={{ delay: i * 0.1 }}
                className="glass-card p-6 text-center glass-card-hover"
              >
                <div
                  className="w-14 h-14 rounded-2xl flex items-center justify-center mx-auto mb-3"
                  style={{ background: `${accentColor}20`, color: accentColor }}
                >
                  {stat.icon}
                </div>
                <div className="text-3xl font-black mb-1" style={{ color: accentColor }}>{stat.value}</div>
                <div className="text-sm opacity-60" style={{ color: 'var(--theme-text)' }}>{stat.label}</div>
              </motion.div>
            ))}
          </div>
        </div>

        {/* Team */}
        <div className="mb-20">
          <SectionTitle title="فريقنا المميز" subtitle="وراء كل حلوى شهية فريق متخصص وشغوف" />
          <div className="grid grid-cols-2 lg:grid-cols-4 gap-6">
            {TEAM.map((member, i) => (
              <motion.div
                key={i}
                initial={{ opacity: 0, y: 20 }}
                whileInView={{ opacity: 1, y: 0 }}
                viewport={{ once: true }}
                transition={{ delay: i * 0.1 }}
                className="glass-card p-6 text-center glass-card-hover"
              >
                <div className="text-5xl mb-4">{member.emoji}</div>
                <h3 className="font-bold mb-1" style={{ color: 'var(--theme-text)' }}>{member.name}</h3>
                <p className="text-xs opacity-50" style={{ color: 'var(--theme-text)' }}>{member.role}</p>
              </motion.div>
            ))}
          </div>
        </div>

        {/* Values */}
        <div
          className="glass-card p-10 text-center"
          style={{ boxShadow: `0 0 60px ${accentColor}15` }}
        >
          <h2 className="text-2xl font-black mb-6" style={{ color: accentColor }}>قيمنا</h2>
          <div className="grid grid-cols-1 md:grid-cols-3 gap-6">
            {[
              { emoji: '🌿', title: 'الجودة أولاً', desc: 'لا نتنازل أبداً عن جودة المكونات أو طريقة التحضير' },
              { emoji: '❤️', title: 'الشغف والأصالة', desc: 'كل منتج يُحضَّر بحب وشغف حقيقي يعكس الأصالة السعودية' },
              { emoji: '🤝', title: 'رضا العميل', desc: 'سعادة عملائنا هي هدفنا الأول وما يدفعنا للتميز يومياً' },
            ].map((v, i) => (
              <div key={i} className="p-4">
                <div className="text-3xl mb-3">{v.emoji}</div>
                <h3 className="font-bold mb-2" style={{ color: 'var(--theme-text)' }}>{v.title}</h3>
                <p className="text-sm opacity-60" style={{ color: 'var(--theme-text)' }}>{v.desc}</p>
              </div>
            ))}
          </div>
        </div>
      </div>
    </div>
  );
}
