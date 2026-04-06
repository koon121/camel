import { Link } from 'react-router-dom';
export default function NotFound() {
  return (
    <div style={{minHeight:'100vh',display:'flex',flexDirection:'column',alignItems:'center',justifyContent:'center',gap:24,padding:24}}>
      <div style={{fontSize:80}}>🧁</div>
      <h1 style={{fontFamily:'"El Messiri",serif',fontSize:'2.5rem',fontWeight:700,margin:0}}>الصفحة غير موجودة</h1>
      <p style={{color:'var(--text-muted)',margin:0}}>عذراً، الصفحة التي تبحث عنها غير متاحة</p>
      <Link to="/" style={{background:'var(--accent)',color:'#1A0C08',padding:'12px 32px',borderRadius:50,fontFamily:'Tajawal,sans-serif',fontWeight:700,textDecoration:'none',fontSize:'1rem'}}>العودة للرئيسية</Link>
    </div>
  );
}
