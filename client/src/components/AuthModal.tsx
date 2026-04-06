import { useState } from 'react';
import { useNavigate } from 'react-router-dom';
import { motion, AnimatePresence } from 'framer-motion';
import { X, Mail, Lock, User, Phone, Eye, EyeOff } from 'lucide-react';
import toast from 'react-hot-toast';
import { useAuthStore } from '../store/authStore';
import api from '../lib/api';

interface Props { open: boolean; onClose: () => void; defaultTab?: 'login'|'register'; }

export default function AuthModal({ open, onClose, defaultTab='login' }: Props) {
  const [tab, setTab] = useState<'login'|'register'>(defaultTab);
  const [showPass, setShowPass] = useState(false);
  const [loading, setLoading] = useState(false);
  const { login } = useAuthStore();
  const navigate = useNavigate();
  const [lf, setLf] = useState({ email:'', password:'' });
  const [rf, setRf] = useState({ name:'', email:'', phone:'', password:'', confirm:'', city:'' });

  const handleLogin = async () => {
    if (!lf.email || !lf.password) { toast.error('يرجى تعبئة جميع الحقول'); return; }
    setLoading(true);
    try {
      const r = await api.post('/auth/login', { email: lf.email, password: lf.password });
      login(r.data.token, r.data.user);
      toast.success('مرحباً ' + r.data.user.name + ' 👋');
      onClose();
      if (r.data.user.role === 'admin') navigate('/admin/dashboard');
    } catch (e: any) { toast.error(e.response?.data?.error || 'بيانات الدخول غير صحيحة'); }
    setLoading(false);
  };

  const handleRegister = async () => {
    if (!rf.name || !rf.email || !rf.password) { toast.error('يرجى تعبئة الحقول المطلوبة'); return; }
    if (rf.password.length < 6) { toast.error('كلمة المرور 6 أحرف على الأقل'); return; }
    if (rf.password !== rf.confirm) { toast.error('كلمة المرور غير متطابقة'); return; }
    setLoading(true);
    try {
      const r = await api.post('/auth/register', { name:rf.name, email:rf.email, phone:rf.phone, password:rf.password, city:rf.city });
      login(r.data.token, r.data.user);
      toast.success('تم إنشاء حسابك 🎉');
      onClose();
    } catch (e: any) { toast.error(e.response?.data?.error || 'حدث خطأ'); }
    setLoading(false);
  };

  return (
    <AnimatePresence>
      {open && (
        <>
          <motion.div initial={{opacity:0}} animate={{opacity:1}} exit={{opacity:0}}
            onClick={onClose}
            style={{position:'fixed',inset:0,zIndex:300,background:'rgba(0,0,0,0.75)',backdropFilter:'blur(10px)'}}/>
          <motion.div initial={{opacity:0,scale:0.9,y:30}} animate={{opacity:1,scale:1,y:0}} exit={{opacity:0,scale:0.92,y:20}}
            transition={{type:'spring',stiffness:280,damping:24}}
            style={{position:'fixed',zIndex:301,top:'50%',left:'50%',transform:'translate(-50%,-50%)',width:'100%',maxWidth:420,padding:'0 16px',maxHeight:'90vh',overflowY:'auto'}}>
            <div style={{background:'var(--bg-surface)',border:'1px solid var(--border)',borderRadius:24,overflow:'hidden',boxShadow:'0 30px 80px rgba(0,0,0,0.5)'}}>
              {/* Header */}
              <div style={{padding:'20px 24px 0',display:'flex',alignItems:'center',justifyContent:'space-between'}}>
                <div style={{fontFamily:'"Cormorant Garamond",serif',fontSize:18,fontWeight:300,letterSpacing:'0.2em',color:'var(--accent)',textTransform:'uppercase'}}>
                  VELVET CRUMBS
                </div>
                <button onClick={onClose} style={{background:'var(--glass2)',border:'1px solid var(--border-soft)',borderRadius:'50%',width:32,height:32,display:'flex',alignItems:'center',justifyContent:'center',cursor:'pointer',color:'var(--text-muted)'}}>
                  <X style={{width:15,height:15}}/>
                </button>
              </div>
              {/* Tabs */}
              <div style={{padding:'16px 24px 0'}}>
                <div style={{display:'flex',gap:4,padding:4,background:'var(--glass2)',borderRadius:14,border:'1px solid var(--border-soft)'}}>
                  {[{id:'login',label:'تسجيل الدخول'},{id:'register',label:'حساب جديد'}].map(t=>(
                    <button key={t.id} onClick={()=>setTab(t.id as any)} style={{flex:1,padding:'9px 0',borderRadius:10,border:'none',cursor:'pointer',fontFamily:'Tajawal,sans-serif',fontSize:13,fontWeight:tab===t.id?700:500,background:tab===t.id?'var(--accent)':'transparent',color:tab===t.id?'#fff':'var(--text-muted)',transition:'all 0.25s'}}>
                      {t.label}
                    </button>
                  ))}
                </div>
              </div>
              {/* Form */}
              <div style={{padding:'20px 24px 24px'}}>
                <AnimatePresence mode="wait">
                  {tab==='login' ? (
                    <motion.div key="login" initial={{opacity:0,x:-16}} animate={{opacity:1,x:0}} exit={{opacity:0,x:16}} transition={{duration:0.2}} style={{display:'flex',flexDirection:'column',gap:14}}>
                      <div>
                        <label style={{display:'block',fontSize:11,color:'var(--text-muted)',marginBottom:6,fontFamily:'Tajawal,sans-serif'}}>البريد أو اسم المستخدم</label>
                        <div style={{position:'relative'}}>
                          <Mail style={{position:'absolute',right:12,top:'50%',transform:'translateY(-50%)',width:15,height:15,color:'var(--text-dim)',pointerEvents:'none'}}/>
                          <input placeholder="أدخل البريد أو admin" value={lf.email} onChange={e=>setLf({...lf,email:e.target.value})} onKeyDown={e=>e.key==='Enter'&&handleLogin()} style={{paddingRight:38}}/>
                        </div>
                      </div>
                      <div>
                        <label style={{display:'block',fontSize:11,color:'var(--text-muted)',marginBottom:6,fontFamily:'Tajawal,sans-serif'}}>كلمة المرور</label>
                        <div style={{position:'relative'}}>
                          <Lock style={{position:'absolute',right:12,top:'50%',transform:'translateY(-50%)',width:15,height:15,color:'var(--text-dim)',pointerEvents:'none'}}/>
                          <input type={showPass?'text':'password'} placeholder="••••••••" value={lf.password} onChange={e=>setLf({...lf,password:e.target.value})} onKeyDown={e=>e.key==='Enter'&&handleLogin()} style={{paddingRight:38,paddingLeft:38}}/>
                          <button onClick={()=>setShowPass(!showPass)} style={{position:'absolute',left:12,top:'50%',transform:'translateY(-50%)',background:'none',border:'none',cursor:'pointer',color:'var(--text-dim)',padding:0}}>
                            {showPass?<EyeOff style={{width:15,height:15}}/>:<Eye style={{width:15,height:15}}/>}
                          </button>
                        </div>
                      </div>
                      <button onClick={handleLogin} disabled={loading} className="accent-btn" style={{width:'100%',justifyContent:'center',padding:'13px',fontSize:'0.95rem',marginTop:4}}>
                        {loading?'جاري الدخول...':'← دخول'}
                      </button>
                      <div style={{padding:'10px 14px',borderRadius:10,textAlign:'center',background:'var(--glass2)',border:'1px solid var(--border-soft)'}}>
                        <p style={{fontSize:11,color:'var(--text-dim)',fontFamily:'Tajawal,sans-serif',margin:0}}>للإدارة: <span style={{color:'var(--accent)',fontFamily:'monospace'}}>admin</span> / <span style={{color:'var(--accent)',fontFamily:'monospace'}}>admin123</span></p>
                      </div>
                    </motion.div>
                  ) : (
                    <motion.div key="register" initial={{opacity:0,x:16}} animate={{opacity:1,x:0}} exit={{opacity:0,x:-16}} transition={{duration:0.2}} style={{display:'flex',flexDirection:'column',gap:12}}>
                      <div>
                        <label style={{display:'block',fontSize:11,color:'var(--text-muted)',marginBottom:6,fontFamily:'Tajawal,sans-serif'}}>الاسم الكامل *</label>
                        <div style={{position:'relative'}}>
                          <User style={{position:'absolute',right:12,top:'50%',transform:'translateY(-50%)',width:15,height:15,color:'var(--text-dim)',pointerEvents:'none'}}/>
                          <input placeholder="محمد أحمد" value={rf.name} onChange={e=>setRf({...rf,name:e.target.value})} style={{paddingRight:38}}/>
                        </div>
                      </div>
                      <div>
                        <label style={{display:'block',fontSize:11,color:'var(--text-muted)',marginBottom:6,fontFamily:'Tajawal,sans-serif'}}>البريد الإلكتروني *</label>
                        <div style={{position:'relative'}}>
                          <Mail style={{position:'absolute',right:12,top:'50%',transform:'translateY(-50%)',width:15,height:15,color:'var(--text-dim)',pointerEvents:'none'}}/>
                          <input type="email" placeholder="example@email.com" value={rf.email} onChange={e=>setRf({...rf,email:e.target.value})} style={{paddingRight:38}}/>
                        </div>
                      </div>
                      <div style={{display:'grid',gridTemplateColumns:'1fr 1fr',gap:10}}>
                        <div>
                          <label style={{display:'block',fontSize:11,color:'var(--text-muted)',marginBottom:6,fontFamily:'Tajawal,sans-serif'}}>الجوال</label>
                          <input placeholder="05xxxxxxxx" value={rf.phone} onChange={e=>setRf({...rf,phone:e.target.value})} style={{fontSize:'0.82rem'}}/>
                        </div>
                        <div>
                          <label style={{display:'block',fontSize:11,color:'var(--text-muted)',marginBottom:6,fontFamily:'Tajawal,sans-serif'}}>المدينة</label>
                          <select value={rf.city} onChange={e=>setRf({...rf,city:e.target.value})} style={{fontSize:'0.82rem'}}>
                            <option value="">اختر</option>
                            {['الرياض','جدة','مكة المكرمة','المدينة المنورة','الدمام','الخبر','تبوك','أبها','القصيم'].map(c=><option key={c}>{c}</option>)}
                          </select>
                        </div>
                      </div>
                      <div style={{display:'grid',gridTemplateColumns:'1fr 1fr',gap:10}}>
                        <div>
                          <label style={{display:'block',fontSize:11,color:'var(--text-muted)',marginBottom:6,fontFamily:'Tajawal,sans-serif'}}>كلمة المرور *</label>
                          <input type={showPass?'text':'password'} placeholder="6+ أحرف" value={rf.password} onChange={e=>setRf({...rf,password:e.target.value})} style={{fontSize:'0.82rem'}}/>
                        </div>
                        <div>
                          <label style={{display:'block',fontSize:11,color:'var(--text-muted)',marginBottom:6,fontFamily:'Tajawal,sans-serif'}}>التأكيد *</label>
                          <input type={showPass?'text':'password'} placeholder="••••••••" value={rf.confirm} onChange={e=>setRf({...rf,confirm:e.target.value})} style={{fontSize:'0.82rem'}}/>
                        </div>
                      </div>
                      <button onClick={handleRegister} disabled={loading} className="accent-btn" style={{width:'100%',justifyContent:'center',padding:'13px',fontSize:'0.95rem'}}>
                        {loading?'جاري التسجيل...':'✨ إنشاء حساب'}
                      </button>
                    </motion.div>
                  )}
                </AnimatePresence>
              </div>
            </div>
          </motion.div>
        </>
      )}
    </AnimatePresence>
  );
}
