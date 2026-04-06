import { useState } from 'react';
import { Menu, X } from 'lucide-react';
import AdminSidebar from './AdminSidebar';

interface Props { children: React.ReactNode; title?: string; }

export default function AdminLayout({ children, title }: Props) {
  const [open, setOpen] = useState(false);
  return (
    <div style={{display:'flex',minHeight:'100vh',background:'var(--bg-deep)'}}>
      {/* Mobile top bar */}
      <div style={{display:'none',position:'fixed',top:0,left:0,right:0,zIndex:60,height:56,padding:'0 16px',alignItems:'center',justifyContent:'space-between',background:'var(--bg-mid)',borderBottom:'1px solid var(--border-soft)'}} id="admin-bar">
        <span style={{fontFamily:'"Cormorant Garamond",serif',fontSize:14,fontWeight:300,letterSpacing:'0.2em',color:'var(--accent)',textTransform:'uppercase'}}>VELVET CRUMBS</span>
        <button onClick={()=>setOpen(!open)} style={{background:'none',border:'none',cursor:'pointer',color:'var(--text)',padding:4}}>
          {open?<X size={22}/>:<Menu size={22}/>}
        </button>
      </div>
      <style>{`@media(max-width:1023px){#admin-bar{display:flex!important;}.admin-sidebar{transform:translateX(100%)!important;}.admin-sidebar.open{transform:translateX(0)!important;box-shadow:-20px 0 60px rgba(0,0,0,0.5);}.admin-main-content{margin-right:0!important;padding-top:72px!important;}}`}</style>
      <aside className={`admin-sidebar ${open?'open':''}`}>
        <AdminSidebar open={open} onClose={()=>setOpen(false)}/>
      </aside>
      <main className="admin-main-content" style={{flex:1,marginRight:240,padding:'clamp(16px,3vw,36px)',minHeight:'100vh'}}>
        {title&&<h1 style={{fontFamily:'"El Messiri",serif',fontSize:'clamp(1.4rem,3vw,2rem)',fontWeight:700,marginBottom:24}}>{title}</h1>}
        {children}
      </main>
      {open&&<div onClick={()=>setOpen(false)} style={{position:'fixed',inset:0,background:'rgba(0,0,0,0.5)',zIndex:49}}/>}
    </div>
  );
}
