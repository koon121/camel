import { useState } from 'react';
import { motion } from 'framer-motion';
import { Phone, MapPin, Clock, Instagram, Send, CheckCircle } from 'lucide-react';
import SectionTitle from '../components/ui/SectionTitle';
import { publicApi } from '../api';
import { useThemeStore } from '../store/themeStore';
import { StoreSettings } from '../types';

interface Props {
  settings: StoreSettings;
}

export default function Contact({ settings }: Props) {
  const { theme } = useThemeStore();
  const accentColor = theme === 'gold' ? '#D4AF37' : theme === 'turquoise' ? '#00BCD4' : '#E91E63';

  const [form, setForm] = useState({ name: '', phone: '', message: '' });
  const [submitting, setSubmitting] = useState(false);
  const [submitted, setSubmitted] = useState(false);
  const [error, setError] = useState('');

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!form.name || !form.message) {
      setError('يرجى ملء الاسم والرسالة');
      return;
    }
    setSubmitting(true);
    setError('');
    try {
      await publicApi.sendMessage(form);
      setSubmitted(true);
      setForm({ name: '', phone: '', message: '' });
    } catch {
      setError('حدث خطأ، يرجى المحاولة مرة أخرى');
    } finally {
      setSubmitting(false);
    }
  };

  const contactInfo = [
    { icon: <Phone size={20} />, label: 'الهاتف', value: settings.phone || '+966-50-123-4567', href: `tel:${settings.phone}` },
    { icon: <svg viewBox="0 0 24 24" fill="currentColor" className="w-5 h-5"><path d="M17.472 14.382c-.297-.149-1.758-.867-2.03-.967-.273-.099-.471-.148-.67.15-.197.297-.767.966-.94 1.164-.173.199-.347.223-.644.075-.297-.15-1.255-.463-2.39-1.475-.883-.788-1.48-1.761-1.653-2.059-.173-.297-.018-.458.13-.606.134-.133.298-.347.446-.52.149-.174.198-.298.298-.497.099-.198.05-.371-.025-.52-.075-.149-.669-1.612-.916-2.207-.242-.579-.487-.5-.669-.51-.173-.008-.371-.01-.57-.01-.198 0-.52.074-.792.372-.272.297-1.04 1.016-1.04 2.479 0 1.462 1.065 2.875 1.213 3.074.149.198 2.096 3.2 5.077 4.487.709.306 1.262.489 1.694.625.712.227 1.36.195 1.871.118.571-.085 1.758-.719 2.006-1.413.248-.694.248-1.289.173-1.413-.074-.124-.272-.198-.57-.347m-5.421 7.403h-.004a9.87 9.87 0 01-5.031-1.378l-.361-.214-3.741.982.998-3.648-.235-.374a9.86 9.86 0 01-1.51-5.26c.001-5.45 4.436-9.884 9.888-9.884 2.64 0 5.122 1.03 6.988 2.898a9.825 9.825 0 012.893 6.994c-.003 5.45-4.437 9.884-9.885 9.884m8.413-18.297A11.815 11.815 0 0012.05 0C5.495 0 .16 5.335.157 11.892c0 2.096.547 4.142 1.588 5.945L.057 24l6.305-1.654a11.882 11.882 0 005.683 1.448h.005c6.554 0 11.89-5.335 11.893-11.893a11.821 11.821 0 00-3.48-8.413z" /></svg>, label: 'واتساب', value: settings.whatsapp || '966501234567', href: `https://wa.me/${settings.whatsapp}` },
    { icon: <Instagram size={20} />, label: 'إنستغرام', value: `@${settings.instagram || 'alaseel.sweets'}`, href: `https://instagram.com/${settings.instagram}` },
    { icon: <MapPin size={20} />, label: 'العنوان', value: settings.address_ar || 'الرياض، المملكة العربية السعودية' },
    { icon: <Clock size={20} />, label: 'ساعات العمل', value: settings.working_hours_ar || 'السبت - الخميس: 9ص - 11م' },
  ];

  return (
    <div className="min-h-screen pt-24 pb-16" style={{ background: 'var(--theme-bg)' }}>
      <div className="grain-overlay" />
      <div className="relative z-10 max-w-6xl mx-auto px-4">
        <SectionTitle title="تواصل معنا" subtitle="نحن هنا لخدمتك في أي وقت" />

        <div className="grid grid-cols-1 lg:grid-cols-2 gap-10">
          {/* Contact Info */}
          <div className="space-y-4">
            {contactInfo.map((item, i) => (
              <motion.div
                key={i}
                initial={{ opacity: 0, x: 20 }}
                whileInView={{ opacity: 1, x: 0 }}
                viewport={{ once: true }}
                transition={{ delay: i * 0.1 }}
                className="glass-card p-5 flex items-center gap-4 glass-card-hover"
              >
                <div
                  className="w-12 h-12 rounded-xl flex items-center justify-center flex-shrink-0"
                  style={{ background: `${accentColor}20`, color: accentColor }}
                >
                  {item.icon}
                </div>
                <div>
                  <div className="text-xs font-semibold opacity-50 mb-0.5" style={{ color: 'var(--theme-text)' }}>
                    {item.label}
                  </div>
                  {item.href ? (
                    <a
                      href={item.href}
                      target="_blank"
                      rel="noreferrer"
                      className="font-semibold hover:underline"
                      style={{ color: 'var(--theme-text)' }}
                    >
                      {item.value}
                    </a>
                  ) : (
                    <div className="font-semibold" style={{ color: 'var(--theme-text)' }}>{item.value}</div>
                  )}
                </div>
              </motion.div>
            ))}

            {/* Map Placeholder */}
            <motion.div
              initial={{ opacity: 0, x: 20 }}
              whileInView={{ opacity: 1, x: 0 }}
              viewport={{ once: true }}
              className="glass-card overflow-hidden h-48 flex items-center justify-center"
            >
              <div className="text-center opacity-50">
                <MapPin size={32} style={{ color: accentColor }} className="mx-auto mb-2" />
                <p className="text-sm" style={{ color: 'var(--theme-text)' }}>الخريطة</p>
                <p className="text-xs opacity-60" style={{ color: 'var(--theme-text)' }}>
                  {settings.address_ar}
                </p>
              </div>
            </motion.div>
          </div>

          {/* Contact Form */}
          <motion.div
            initial={{ opacity: 0, x: -20 }}
            whileInView={{ opacity: 1, x: 0 }}
            viewport={{ once: true }}
            className="glass-card p-8"
          >
            <h2 className="text-xl font-black mb-6" style={{ color: accentColor }}>أرسل رسالة</h2>

            {submitted ? (
              <motion.div
                initial={{ scale: 0.8, opacity: 0 }}
                animate={{ scale: 1, opacity: 1 }}
                className="text-center py-10"
              >
                <CheckCircle size={48} className="mx-auto mb-3" style={{ color: '#10b981' }} />
                <h3 className="font-bold text-lg mb-2" style={{ color: 'var(--theme-text)' }}>تم إرسال رسالتك!</h3>
                <p className="opacity-60 text-sm" style={{ color: 'var(--theme-text)' }}>
                  سنتواصل معك في أقرب وقت ممكن
                </p>
                <button
                  onClick={() => setSubmitted(false)}
                  className="btn-ghost mt-4 text-sm"
                >
                  إرسال رسالة أخرى
                </button>
              </motion.div>
            ) : (
              <form onSubmit={handleSubmit} className="space-y-5">
                <div>
                  <label className="block text-sm font-medium mb-2 opacity-70" style={{ color: 'var(--theme-text)' }}>
                    الاسم *
                  </label>
                  <input
                    type="text"
                    value={form.name}
                    onChange={(e) => setForm({ ...form, name: e.target.value })}
                    placeholder="اسمك الكريم"
                    className="theme-input"
                    required
                  />
                </div>
                <div>
                  <label className="block text-sm font-medium mb-2 opacity-70" style={{ color: 'var(--theme-text)' }}>
                    رقم الهاتف
                  </label>
                  <input
                    type="tel"
                    value={form.phone}
                    onChange={(e) => setForm({ ...form, phone: e.target.value })}
                    placeholder="05xxxxxxxx"
                    className="theme-input"
                    dir="ltr"
                  />
                </div>
                <div>
                  <label className="block text-sm font-medium mb-2 opacity-70" style={{ color: 'var(--theme-text)' }}>
                    الرسالة *
                  </label>
                  <textarea
                    value={form.message}
                    onChange={(e) => setForm({ ...form, message: e.target.value })}
                    placeholder="اكتب رسالتك هنا..."
                    rows={5}
                    className="theme-input resize-none"
                    required
                  />
                </div>

                {error && (
                  <p className="text-red-400 text-sm">{error}</p>
                )}

                <motion.button
                  type="submit"
                  disabled={submitting}
                  whileHover={{ scale: 1.02 }}
                  whileTap={{ scale: 0.98 }}
                  className="btn-primary w-full flex items-center justify-center gap-2 py-4"
                >
                  <Send size={18} />
                  {submitting ? 'جاري الإرسال...' : 'إرسال الرسالة'}
                </motion.button>
              </form>
            )}
          </motion.div>
        </div>
      </div>
    </div>
  );
}
