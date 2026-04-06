import { Link } from 'react-router-dom';
import { Phone, MapPin, Clock, Instagram, Heart } from 'lucide-react';
import { useThemeStore } from '../../store/themeStore';
import { StoreSettings } from '../../types';

interface FooterProps {
  settings: StoreSettings;
}

export default function Footer({ settings }: FooterProps) {
  const { theme } = useThemeStore();
  const accentColor = theme === 'gold' ? '#D4AF37' : theme === 'turquoise' ? '#00BCD4' : '#E91E63';

  return (
    <footer className="relative mt-20 border-t" style={{ borderColor: 'var(--theme-border)', background: 'rgba(0,0,0,0.4)' }}>
      <div className="max-w-7xl mx-auto px-4 py-12">
        <div className="grid grid-cols-1 md:grid-cols-3 gap-10">
          {/* Brand */}
          <div>
            <div className="text-2xl font-black mb-2" style={{ color: accentColor }}>حلويات الأصيل</div>
            <div className="text-sm opacity-50 mb-4" style={{ color: 'var(--theme-text)' }}>Al-Aseel Sweets</div>
            <p className="text-sm opacity-70 leading-relaxed" style={{ color: 'var(--theme-text)' }}>
              {settings.tagline_ar || 'أجود الحلويات السعودية الأصيلة، مصنوعة بحب وعناية من أفضل المكونات الطبيعية'}
            </p>
          </div>

          {/* Quick Links */}
          <div>
            <h4 className="font-bold mb-4" style={{ color: accentColor }}>روابط سريعة</h4>
            <div className="space-y-2">
              {[
                { to: '/', label: 'الرئيسية' },
                { to: '/products', label: 'المنتجات' },
                { to: '/about', label: 'من نحن' },
                { to: '/contact', label: 'تواصل معنا' },
                { to: '/cart', label: 'السلة' },
              ].map((link) => (
                <Link
                  key={link.to}
                  to={link.to}
                  className="block text-sm opacity-70 hover:opacity-100 transition-opacity"
                  style={{ color: 'var(--theme-text)' }}
                >
                  {link.label}
                </Link>
              ))}
            </div>
          </div>

          {/* Contact */}
          <div>
            <h4 className="font-bold mb-4" style={{ color: accentColor }}>تواصل معنا</h4>
            <div className="space-y-3">
              {settings.phone && (
                <div className="flex items-center gap-2 text-sm opacity-70" style={{ color: 'var(--theme-text)' }}>
                  <Phone size={14} />
                  <span dir="ltr">{settings.phone}</span>
                </div>
              )}
              {settings.address_ar && (
                <div className="flex items-center gap-2 text-sm opacity-70" style={{ color: 'var(--theme-text)' }}>
                  <MapPin size={14} />
                  <span>{settings.address_ar}</span>
                </div>
              )}
              {settings.working_hours_ar && (
                <div className="flex items-center gap-2 text-sm opacity-70" style={{ color: 'var(--theme-text)' }}>
                  <Clock size={14} />
                  <span>{settings.working_hours_ar}</span>
                </div>
              )}
              <div className="flex gap-3 mt-4">
                {settings.instagram && (
                  <a
                    href={`https://instagram.com/${settings.instagram}`}
                    target="_blank"
                    rel="noreferrer"
                    className="w-9 h-9 rounded-full flex items-center justify-center transition-all hover:scale-110"
                    style={{ background: 'var(--theme-card)', border: '1px solid var(--theme-border)', color: accentColor }}
                  >
                    <Instagram size={16} />
                  </a>
                )}
                {settings.whatsapp && (
                  <a
                    href={`https://wa.me/${settings.whatsapp}`}
                    target="_blank"
                    rel="noreferrer"
                    className="w-9 h-9 rounded-full flex items-center justify-center transition-all hover:scale-110"
                    style={{ background: 'var(--theme-card)', border: '1px solid var(--theme-border)', color: accentColor }}
                  >
                    <span className="text-sm font-bold">W</span>
                  </a>
                )}
              </div>
            </div>
          </div>
        </div>

        <div className="mt-10 pt-6 border-t text-center text-xs opacity-40 flex items-center justify-center gap-1" style={{ borderColor: 'var(--theme-border)', color: 'var(--theme-text)' }}>
          <span>صُنع بـ</span>
          <Heart size={12} fill="currentColor" style={{ color: accentColor }} />
          <span>حلويات الأصيل © {new Date().getFullYear()}</span>
        </div>
      </div>
    </footer>
  );
}
