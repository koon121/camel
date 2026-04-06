import { useEffect, useState } from 'react';
import { Save, Store, Phone, MapPin, Clock, Share2, Lock } from 'lucide-react';
import toast from 'react-hot-toast';
import AdminSidebar from './AdminSidebar';
import api from '../../lib/api';

export default function AdminSettings() {
  const [form, setForm] = useState<any>({});
  const [passwords, setPasswords] = useState({ current: '', newPass: '', confirm: '' });
  const [saving, setSaving] = useState(false);
  const [savingPass, setSavingPass] = useState(false);

  useEffect(() => { api.get('/admin/settings').then(r => setForm(r.data)); }, []);

  const save = async () => {
    setSaving(true);
    await api.put('/admin/settings', form);
    toast.success('تم حفظ الإعدادات ✓');
    setSaving(false);
  };

  const changePassword = async () => {
    if (!passwords.newPass || passwords.newPass !== passwords.confirm) {
      toast.error('كلمة المرور الجديدة غير متطابقة'); return;
    }
    if (passwords.newPass.length < 6) { toast.error('كلمة المرور يجب أن تكون 6 أحرف على الأقل'); return; }
    setSavingPass(true);
    try {
      await api.post('/admin/change-password', { current: passwords.current, newPass: passwords.newPass });
      toast.success('تم تغيير كلمة المرور ✓');
      setPasswords({ current: '', newPass: '', confirm: '' });
    } catch { toast.error('كلمة المرور الحالية غير صحيحة'); }
    setSavingPass(false);
  };

  const f = (k: string) => ({
    value: form[k] || '',
    onChange: (e: any) => setForm({ ...form, [k]: e.target.value })
  });

  return (
    <div className="flex">
      <AdminSidebar />
      <main className="flex-1 me-60 p-8">
        <h1 className="display-font text-3xl font-bold mb-2">إعدادات المتجر</h1>
        <p className="text-muted mb-8">تحكم في جميع بيانات ومعلومات متجرك</p>

        <div className="space-y-6 max-w-3xl">
          {/* Store Identity */}
          <div className="glass-card p-6">
            <h2 className="display-font text-lg font-bold mb-4 flex items-center gap-2">
              <Store className="w-5 h-5 text-accent" /> هوية المتجر
            </h2>
            <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
              <div>
                <label className="block text-muted text-xs mb-1.5">اسم المتجر (عربي) *</label>
                <input placeholder="حلويات الأصيل" {...f('store_name_ar')} />
              </div>
              <div>
                <label className="block text-muted text-xs mb-1.5">اسم المتجر (إنجليزي)</label>
                <input placeholder="Al-Aseel Sweets" {...f('store_name_en')} />
              </div>
              <div className="md:col-span-2">
                <label className="block text-muted text-xs mb-1.5">الشعار / الوصف</label>
                <input placeholder="أرقى حلويات الجزيرة العربية" {...f('tagline_ar')} />
              </div>
            </div>
          </div>

          {/* Contact Info */}
          <div className="glass-card p-6">
            <h2 className="display-font text-lg font-bold mb-4 flex items-center gap-2">
              <Phone className="w-5 h-5 text-accent" /> معلومات التواصل
            </h2>
            <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
              <div>
                <label className="block text-muted text-xs mb-1.5">رقم واتساب (مع رمز الدولة)</label>
                <input placeholder="966500000000" {...f('whatsapp')} />
              </div>
              <div>
                <label className="block text-muted text-xs mb-1.5">رقم الهاتف</label>
                <input placeholder="0500000000" {...f('phone')} />
              </div>
              <div>
                <label className="block text-muted text-xs mb-1.5">حساب إنستغرام</label>
                <input placeholder="alaseel_sweets" {...f('instagram')} />
              </div>
              <div>
                <label className="block text-muted text-xs mb-1.5">حساب سناب شات</label>
                <input placeholder="alaseel" {...f('snapchat')} />
              </div>
            </div>
          </div>

          {/* Location */}
          <div className="glass-card p-6">
            <h2 className="display-font text-lg font-bold mb-4 flex items-center gap-2">
              <MapPin className="w-5 h-5 text-accent" /> الموقع وأوقات العمل
            </h2>
            <div className="space-y-4">
              <div>
                <label className="block text-muted text-xs mb-1.5">العنوان</label>
                <input placeholder="الرياض - حي النزهة - شارع الأمير سلطان" {...f('address')} />
              </div>
              <div>
                <label className="block text-muted text-xs mb-1.5 flex items-center gap-1">
                  <Clock className="w-3 h-3" /> ساعات العمل
                </label>
                <input placeholder="السبت - الخميس: 9 صباحاً - 11 مساءً" {...f('working_hours')} />
              </div>
              <div>
                <label className="block text-muted text-xs mb-1.5">رابط Google Maps</label>
                <input placeholder="https://maps.google.com/..." {...f('maps_url')} />
              </div>
            </div>
          </div>

          {/* Social */}
          <div className="glass-card p-6">
            <h2 className="display-font text-lg font-bold mb-4 flex items-center gap-2">
              <Share2 className="w-5 h-5 text-accent" /> روابط التواصل الاجتماعي
            </h2>
            <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
              <div>
                <label className="block text-muted text-xs mb-1.5">رابط تيك توك</label>
                <input placeholder="@alaseel" {...f('tiktok')} />
              </div>
              <div>
                <label className="block text-muted text-xs mb-1.5">رابط تويتر / X</label>
                <input placeholder="@alaseel_sweets" {...f('twitter')} />
              </div>
            </div>
          </div>

          {/* Save Button */}
          <button onClick={save} disabled={saving} className="accent-btn flex items-center gap-2 text-base px-8 py-3">
            <Save className="w-5 h-5" />
            {saving ? 'جاري الحفظ...' : 'حفظ جميع الإعدادات'}
          </button>

          {/* Change Password */}
          <div className="glass-card p-6">
            <h2 className="display-font text-lg font-bold mb-4 flex items-center gap-2">
              <Lock className="w-5 h-5 text-accent" /> تغيير كلمة المرور
            </h2>
            <div className="space-y-3 max-w-sm">
              <div>
                <label className="block text-muted text-xs mb-1.5">كلمة المرور الحالية</label>
                <input type="password" placeholder="••••••••"
                  value={passwords.current} onChange={e => setPasswords({ ...passwords, current: e.target.value })} />
              </div>
              <div>
                <label className="block text-muted text-xs mb-1.5">كلمة المرور الجديدة</label>
                <input type="password" placeholder="••••••••"
                  value={passwords.newPass} onChange={e => setPasswords({ ...passwords, newPass: e.target.value })} />
              </div>
              <div>
                <label className="block text-muted text-xs mb-1.5">تأكيد كلمة المرور</label>
                <input type="password" placeholder="••••••••"
                  value={passwords.confirm} onChange={e => setPasswords({ ...passwords, confirm: e.target.value })} />
              </div>
              <button onClick={changePassword} disabled={savingPass} className="accent-btn text-sm py-2 px-5">
                {savingPass ? 'جاري التغيير...' : 'تغيير كلمة المرور'}
              </button>
            </div>
          </div>
        </div>
      </main>
    </div>
  );
}
