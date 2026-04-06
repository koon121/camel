import { useEffect, useState } from 'react';
import { Check } from 'lucide-react';
import toast from 'react-hot-toast';
import AdminLayout from './AdminLayout';
import { useThemeStore } from '../../store/themeStore';
import api from '../../lib/api';

const T = [
  { id:'velvet',    n:'🍂 Velvet Dark',       d:'بنفسجي داكن مع ذهب فاخر',          bg:['#08030f','#1a0830'], a:'#C9A84C', t:'#FFF8F0' },
  { id:'saadeddin', n:'🟢 Saadeddin Light',   d:'أبيض نظيف مع أخضر — مثل سعد الدين', bg:['#FAF8F5','#f0f8f0'], a:'#2D6A4F', t:'#1A1A1A' },
  { id:'midnight',  n:'🌌 Midnight',           d:'أسود عميق مع بنفسجي ساطع',          bg:['#05050f','#0d0520'], a:'#8B5CF6', t:'#F0EAFF' },
  { id:'rose',      n:'🌹 Rose Gold',          d:'وردي ذهبي دافئ ورومانسي',           bg:['#0f080a','#200d10'], a:'#E8A598', t:'#FFF0EE' },
  { id:'ocean',     n:'🌊 Deep Ocean',         d:'أزرق عميق كالمحيط الهادئ',          bg:['#020c18','#041830'], a:'#22D3EE', t:'#E0F7FF' },
  { id:'emerald',   n:'💚 Emerald',            d:'أخضر زمردي غامق وحيوي',             bg:['#020f0a','#04201a'], a:'#10B981', t:'#E8FFF8' },
  { id:'cream',     n:'🤍 Cream Light',        d:'كريمي فاتح نظيف مريح للعيون',       bg:['#F5F0E8','#FFFFFF'], a:'#1A1A1A', t:'#1A1A1A' },
  { id:'sunset',    n:'🌅 Sunset',             d:'برتقالي ذهبي كأجمل غروب',           bg:['#0f0800','#1f1000'], a:'#FB923C', t:'#FFF7ED' },
  { id:'sakura',    n:'🌸 Sakura',             d:'وردي ياباني ناعم وأنيق',             bg:['#0d0508','#1a0812'], a:'#F472B6', t:'#FFF0F8' },
  { id:'arctic',    n:'❄️ Arctic Blue',        d:'أزرق جليدي نظيف وحديث',             bg:['#F0F4F8','#FFFFFF'], a:'#3B82F6', t:'#1E293B' },
  { id:'lava',      n:'🌋 Lava Red',           d:'أحمر ناري جريء وقوي',               bg:['#0a0000','#160000'], a:'#EF4444', t:'#FFF5F5' },
];

export default function AdminTheme() {
  const { setTheme } = useThemeStore();
  const [active, setActive] = useState('velvet');

  useEffect(() => {
    api.get('/admin/settings').then(r => {
      if (r.data.active_theme) { setActive(r.data.active_theme); setTheme(r.data.active_theme as any); }
    }).catch(()=>{});
  }, []);

  const activate = async (id: string) => {
    setActive(id);
    setTheme(id as any);
    try { await api.put('/admin/settings', { active_theme: id }); } catch {}
    toast.success('✅ تم تغيير الثيم', { className: 'liquid-toast' });
  };

  const light = ['saadeddin','cream','arctic'];

  return (
    <AdminLayout title="🎨 ثيمات المتجر">
      <p style={{ color:'var(--text-muted)', fontFamily:'Tajawal,sans-serif', marginBottom:24, fontSize:'0.875rem' }}>
        {T.length} ثيمات متاحة — اضغط لتطبيق أي ثيم فوراً
      </p>
      <div style={{ display:'grid', gridTemplateColumns:'repeat(auto-fill,minmax(220px,1fr))', gap:14 }}>
        {T.map(t => (
          <div key={t.id} onClick={() => activate(t.id)} style={{
            borderRadius:16, overflow:'hidden', cursor:'pointer',
            border:`2px solid ${active===t.id ? t.a : 'rgba(255,255,255,0.07)'}`,
            boxShadow: active===t.id ? `0 0 28px ${t.a}45` : '0 4px 16px rgba(0,0,0,0.2)',
            transform: active===t.id ? 'scale(1.04)' : 'scale(1)',
            transition:'all 0.3s cubic-bezier(0.23,1,0.32,1)',
          }}>
            {/* Preview */}
            <div style={{ height:110, background:`linear-gradient(135deg,${t.bg[0]},${t.bg[1]})`, padding:12, display:'flex', flexDirection:'column', justifyContent:'space-between', position:'relative' }}>
              <div style={{ display:'flex', justifyContent:'space-between', alignItems:'center' }}>
                <span style={{ fontFamily:'"Cormorant Garamond",serif', fontSize:9, letterSpacing:'0.18em', color:t.a, textTransform:'uppercase', opacity:0.9 }}>VELVET CRUMBS</span>
                <div style={{ width:22, height:5, borderRadius:3, background:t.t, opacity:0.2 }}/>
              </div>
              <div style={{ display:'flex', gap:6 }}>
                {[1,2,3].map(i=>(
                  <div key={i} style={{ flex:1, height:46, borderRadius:7, background: light.includes(t.id)?'rgba(255,255,255,0.85)':`rgba(255,255,255,0.07)`, border:`1px solid ${t.a}30`, overflow:'hidden' }}>
                    <div style={{ height:'55%', background:t.t, opacity:0.07 }}/>
                    <div style={{ padding:'3px 5px' }}>
                      <div style={{ height:5, width:'65%', borderRadius:2, background:t.a, opacity:0.7 }}/>
                    </div>
                  </div>
                ))}
              </div>
              <div style={{ display:'flex', justifyContent:'space-around' }}>
                {['🏠','🛍️','🛒','✨'].map(ic=><span key={ic} style={{ fontSize:10, opacity:0.5 }}>{ic}</span>)}
              </div>
              {active===t.id && (
                <div style={{ position:'absolute', top:8, left:8, width:22, height:22, borderRadius:'50%', background:t.a, display:'flex', alignItems:'center', justifyContent:'center' }}>
                  <Check size={12} color="#fff"/>
                </div>
              )}
            </div>
            {/* Info */}
            <div style={{ padding:'10px 12px', background:'var(--bg-surface)' }}>
              <div style={{ display:'flex', alignItems:'center', justifyContent:'space-between', marginBottom:3 }}>
                <span style={{ fontFamily:'"El Messiri",serif', fontWeight:700, fontSize:'0.85rem', color: light.includes(t.id)?'var(--text)':t.a }}>{t.n}</span>
                {active===t.id && <span style={{ fontSize:'0.65rem', fontWeight:700, padding:'2px 7px', borderRadius:20, background:t.a, color:'#fff', fontFamily:'Tajawal,sans-serif' }}>مفعّل</span>}
              </div>
              <p style={{ color:'var(--text-muted)', fontSize:'0.75rem', margin:0, fontFamily:'Tajawal,sans-serif', lineHeight:1.5 }}>{t.d}</p>
            </div>
          </div>
        ))}
      </div>
    </AdminLayout>
  );
}
