import { Link } from 'react-router-dom';
import { Phone, MapPin, Clock, Instagram } from 'lucide-react';
import { useEffect, useState } from 'react';
import api from '../lib/api';

export default function Footer() {
  const [s, setS] = useState<any>({});
  useEffect(() => { api.get('/settings/public').then(r => setS(r.data)); }, []);

  return (
    <footer className="mt-20 border-t" style={{ borderColor: 'var(--border)', background: 'rgba(0,0,0,0.4)', backdropFilter: 'blur(10px)' }}>
      <div className="max-w-7xl mx-auto px-4 py-12 grid grid-cols-1 md:grid-cols-3 gap-8">
        <div>
          <h3 className="text-2xl font-black text-accent mb-3">{s.store_name_ar}</h3>
          <p className="text-white/60 text-sm leading-relaxed">{s.tagline_ar}</p>
        </div>
        <div className="space-y-3">
          <h4 className="font-bold text-white mb-4">روابط سريعة</h4>
          {[['/', 'الرئيسية'], ['/products', 'المنتجات'], ['/about', 'من نحن'], ['/contact', 'تواصل']].map(([to, label]) => (
            <Link key={to} to={to} className="block text-white/60 hover:text-accent transition-colors text-sm">{label}</Link>
          ))}
        </div>
        <div className="space-y-3">
          <h4 className="font-bold text-white mb-4">تواصل معنا</h4>
          {s.phone && <div className="flex items-center gap-2 text-white/60 text-sm"><Phone className="w-4 h-4 text-accent" />{s.phone}</div>}
          {s.address && <div className="flex items-center gap-2 text-white/60 text-sm"><MapPin className="w-4 h-4 text-accent" />{s.address}</div>}
          {s.working_hours && <div className="flex items-center gap-2 text-white/60 text-sm"><Clock className="w-4 h-4 text-accent" />{s.working_hours}</div>}
          <div className="flex gap-3 mt-4">
            {s.instagram && <a href={`https://instagram.com/${s.instagram}`} target="_blank" rel="noreferrer" className="p-2 glass-card hover:text-accent"><Instagram className="w-5 h-5" /></a>}
            {s.whatsapp && <a href={`https://wa.me/${s.whatsapp}`} target="_blank" rel="noreferrer" className="p-2 glass-card hover:text-accent text-sm font-bold">WhatsApp</a>}
          </div>
        </div>
      </div>
      <div className="text-center py-4 text-white/30 text-xs border-t" style={{ borderColor: 'var(--border)' }}>
        © {new Date().getFullYear()} {s.store_name_ar} — جميع الحقوق محفوظة
      </div>
    </footer>
  );
}
