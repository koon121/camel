import { useEffect, useState } from 'react';
import { Package, ShoppingBag, MessageSquare, AlertTriangle, TrendingUp, Users, DollarSign } from 'lucide-react';
import { motion } from 'framer-motion';
import { Link } from 'react-router-dom';
import AdminLayout from './AdminLayout';
import api from '../../lib/api';

export default function Dashboard() {
  const [stats, setStats] = useState<any>({});
  const username = localStorage.getItem('admin_username') || 'admin';

  useEffect(() => { api.get('/admin/stats').then(r => setStats(r.data)); }, []);

  const cards = [
    { label:'إجمالي المنتجات', val:stats.productsCount||0, icon:<Package size={22}/>, color:'var(--accent)', link:'/admin/products' },
    { label:'إجمالي الطلبات',  val:stats.ordersCount||0,   icon:<ShoppingBag size={22}/>, color:'#00BCD4', link:'/admin/orders' },
    { label:'الإيرادات',       val:`${(stats.totalRevenue||0).toFixed(0)} ﷼`, icon:<DollarSign size={22}/>, color:'#10B981', link:'/admin/reports' },
    { label:'العملاء',         val:stats.customersCount||0, icon:<Users size={22}/>, color:'#E91E63', link:'/admin/customers' },
    { label:'رسائل جديدة',    val:stats.messagesCount||0,  icon:<MessageSquare size={22}/>, color:'#F59E0B', link:'/admin/messages' },
    { label:'طلبات جديدة',    val:stats.newOrders||0,      icon:<TrendingUp size={22}/>, color:'#9B4DCA', link:'/admin/orders' },
    { label:'مبيعات اليوم',   val:`${(stats.todaySales||0).toFixed(0)} ﷼`, icon:<DollarSign size={22}/>, color:'#00BCD4', link:'/admin/reports' },
    { label:'نافد المخزون',   val:stats.outOfStock||0,     icon:<AlertTriangle size={22}/>, color:'#FF5722', link:'/admin/products' },
  ];

  const statusColor: any = { 'جديد':'#00BCD4','قيد التنفيذ':'#FF9800','تم الشحن':'#9B4DCA','مكتمل':'#4CAF50','ملغي':'#f44336' };

  return (
    <AdminLayout title={`مرحباً، ${username} 👋`}>
      {/* Stats */}
      <div className="admin-grid-4" style={{ marginBottom: 24 }}>
        {cards.map((c, i) => (
          <motion.div key={i} initial={{ opacity:0, y:20 }} animate={{ opacity:1, y:0 }} transition={{ delay:i*0.06 }}>
            <Link to={c.link} className="stat-card">
              <div style={{ display:'flex', alignItems:'center', justifyContent:'space-between' }}>
                <div style={{ color:c.color }}>{c.icon}</div>
                <div style={{ fontFamily:'"El Messiri",serif', fontSize:'1.8rem', fontWeight:900, color:c.color }}>{c.val}</div>
              </div>
              <div style={{ color:'var(--text-muted)', fontSize:'0.8rem', fontFamily:'Tajawal,sans-serif' }}>{c.label}</div>
            </Link>
          </motion.div>
        ))}
      </div>

      {/* Quick Actions */}
      <div className="glass-card" style={{ padding:20, marginBottom:20 }}>
        <h2 style={{ fontFamily:'"El Messiri",serif', fontSize:'1.1rem', fontWeight:700, marginBottom:14 }}>إجراءات سريعة</h2>
        <div style={{ display:'flex', flexWrap:'wrap', gap:10 }}>
          {[
            ['/admin/products','➕ منتج جديد'],
            ['/admin/banners','🖼️ تعديل البنرات'],
            ['/admin/orders','📦 الطلبات'],
            ['/admin/coupons','🏷️ كوبون جديد'],
            ['/admin/settings','⚙️ الإعدادات'],
          ].map(([to,label]) => (
            <Link key={to} to={to} className="accent-btn" style={{ fontSize:'0.82rem', padding:'8px 16px' }}>{label}</Link>
          ))}
        </div>
      </div>

      {/* Recent orders */}
      <div className="glass-card" style={{ overflow:'hidden' }}>
        <div style={{ padding:'16px 20px', borderBottom:'1px solid var(--border-soft)', display:'flex', justifyContent:'space-between', alignItems:'center' }}>
          <h2 style={{ fontFamily:'"El Messiri",serif', fontSize:'1.1rem', fontWeight:700, margin:0 }}>آخر الطلبات</h2>
          <Link to="/admin/orders" style={{ fontSize:'0.82rem', color:'var(--accent)', textDecoration:'none', fontFamily:'Tajawal,sans-serif' }}>عرض الكل ←</Link>
        </div>
        <div className="table-wrap">
          <table className="liquid-table">
            <thead><tr>
              <th>#</th><th>العميل</th><th>الإجمالي</th><th>الشحن</th><th>الحالة</th><th>التاريخ</th>
            </tr></thead>
            <tbody>
              {(stats.recentOrders||[]).length === 0 && (
                <tr><td colSpan={6} style={{ textAlign:'center', padding:32, color:'var(--text-muted)' }}>لا توجد طلبات بعد</td></tr>
              )}
              {(stats.recentOrders||[]).map((o:any) => (
                <tr key={o.id}>
                  <td style={{ color:'var(--accent)', fontWeight:700 }}>#{o.id}</td>
                  <td style={{ fontWeight:600 }}>{o.customer_name||'—'}</td>
                  <td style={{ color:'var(--accent)', fontWeight:700 }}>{o.total} ﷼</td>
                  <td style={{ fontSize:'0.8rem', color:'var(--text-muted)' }}>{o.shipping_company||'—'}</td>
                  <td><span style={{ background:`${statusColor[o.status]||'#666'}20`, color:statusColor[o.status]||'#666', border:`1px solid ${statusColor[o.status]||'#666'}40`, padding:'3px 10px', borderRadius:20, fontSize:'0.72rem', fontWeight:700, whiteSpace:'nowrap' }}>{o.status}</span></td>
                  <td style={{ color:'var(--text-dim)', fontSize:'0.78rem' }}>{o.created_at?.split('T')[0]}</td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      </div>
    </AdminLayout>
  );
}
