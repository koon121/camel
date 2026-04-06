import { motion } from 'framer-motion';

export default function About() {
  return (
    <motion.div className="max-w-5xl mx-auto px-4 pt-28 pb-16" initial={{ opacity: 0 }} animate={{ opacity: 1 }}>
      <h1 className="text-4xl font-black text-center mb-4">من نحن</h1>
      <p className="text-white/50 text-center mb-16">قصتنا مع الحلاوة الأصيلة</p>
      <div className="glass-card p-8 mb-12 leading-loose text-white/80">
        <h2 className="text-2xl font-black text-accent mb-4">قصة حلويات الأصيل</h2>
        <p className="mb-4">منذ أكثر من عشر سنوات، انطلقت رحلة حلويات الأصيل من مطبخ عائلي صغير في قلب الرياض، حاملةً معها وصفات موروثة من أجدادنا وحباً عميقاً للحلاوة السعودية الأصيلة.</p>
        <p>اليوم، نفخر بخدمة آلاف العملاء في جميع أنحاء المملكة العربية السعودية، مقدمين أجود الحلويات من بقلاوة وكنافة وتمور فاخرة وكيك راقٍ، مع الحفاظ على جودة المكونات الطبيعية وأصالة الطعم.</p>
      </div>
      <div className="grid grid-cols-3 gap-6 mb-12">
        {[{ n: '+500', l: 'منتج متميز' }, { n: '+10', l: 'سنوات خبرة' }, { n: '+10,000', l: 'عميل سعيد' }].map((s, i) => (
          <motion.div key={i} className="glass-card p-8 text-center" initial={{ scale: 0.8 }} whileInView={{ scale: 1 }}>
            <div className="text-4xl font-black text-accent mb-2">{s.n}</div>
            <div className="text-white/60">{s.l}</div>
          </motion.div>
        ))}
      </div>
    </motion.div>
  );
}
