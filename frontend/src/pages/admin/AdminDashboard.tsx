import { useEffect, useState } from 'react';
import { motion } from 'framer-motion';
import { Package, ShoppingBag, MessageSquare, AlertTriangle, Clock } from 'lucide-react';
import { adminApi } from '../../api';
import { Order } from '../../types';
import { useThemeStore } from '../../store/themeStore';
import LoadingSpinner from '../../components/ui/LoadingSpinner';

interface Stats {
  totalProducts: number;
  totalOrders: number;
  newMessages: number;
  outOfStock: number;
  recentOrders: Order[];
}

const STATUS_COLORS: Record<string, string> = {
  'جديد': 'rgba(59,130,246,0.2)',
  'قيد التجهيز': 'rgba(245,158,11,0.2)',
  'تم التوصيل': 'rgba(16,185,129,0.2)',
};

export default function AdminDashboard() {
  const [stats, setStats] = useState<Stats | null>(null);
  const [loading, setLoading] = useState(true);
  const { theme } = useThemeStore();
  const accentColor = theme === 'gold' ? '#D4AF37' : theme === 'turquoise' ? '#00BCD4' : '#E91E63';

  useEffect(() => {
    adminApi.getStats().then((r) => setStats(r.data)).finally(() => setLoading(false));
  }, []);

  if (loading) return <LoadingSpinner />;
  if (!stats) return null;

  const STAT_CARDS = [
    { icon: <Package size={24} />, label: 'إجمالي المنتجات', value: stats.totalProducts, color: accentColor },
    { icon: <ShoppingBag size={24} />, label: 'الطلبات الواردة', value: stats.totalOrders, color: '#10b981' },
    { icon: <MessageSquare size={24} />, label: 'رسائل جديدة', value: stats.newMessages, color: '#3b82f6' },
    { icon: <AlertTriangle size={24} />, label: 'منتجات نافدة', value: stats.outOfStock, color: '#ef4444' },
  ];

  return (
    <div className="space-y-8">
      {/* Stats */}
      <div className="grid grid-cols-2 lg:grid-cols-4 gap-4">
        {STAT_CARDS.map((card, i) => (
          <motion.div
            key={i}
            initial={{ opacity: 0, y: 20 }}
            animate={{ opacity: 1, y: 0 }}
            transition={{ delay: i * 0.1 }}
            className="glass-card p-5"
          >
            <div className="flex items-start justify-between mb-3">
              <div className="w-11 h-11 rounded-xl flex items-center justify-center" style={{ background: `${card.color}20`, color: card.color }}>
                {card.icon}
              </div>
            </div>
            <div className="text-3xl font-black mb-1" style={{ color: card.color }}>{card.value}</div>
            <div className="text-sm opacity-60" style={{ color: 'var(--theme-text)' }}>{card.label}</div>
          </motion.div>
        ))}
      </div>

      {/* Recent Orders */}
      <div className="glass-card p-6">
        <h2 className="font-black text-lg mb-6 flex items-center gap-2" style={{ color: 'var(--theme-text)' }}>
          <Clock size={20} style={{ color: accentColor }} />
          آخر الطلبات
        </h2>
        {stats.recentOrders.length === 0 ? (
          <p className="text-center opacity-50 py-8" style={{ color: 'var(--theme-text)' }}>لا توجد طلبات بعد</p>
        ) : (
          <div className="overflow-x-auto">
            <table className="admin-table">
              <thead>
                <tr>
                  <th>#</th>
                  <th>العميل</th>
                  <th>الإجمالي</th>
                  <th>الحالة</th>
                  <th>التاريخ</th>
                </tr>
              </thead>
              <tbody>
                {stats.recentOrders.map((order) => (
                  <tr key={order.id}>
                    <td className="opacity-50">#{order.id}</td>
                    <td>{order.customer_name || 'غير محدد'}</td>
                    <td style={{ color: accentColor }}>{order.total.toFixed(0)} ﷼</td>
                    <td>
                      <span
                        className="px-3 py-1 rounded-full text-xs font-semibold"
                        style={{ background: STATUS_COLORS[order.status] || 'rgba(255,255,255,0.1)', color: 'var(--theme-text)' }}
                      >
                        {order.status}
                      </span>
                    </td>
                    <td className="opacity-50 text-xs">
                      {new Date(order.created_at).toLocaleDateString('ar-SA')}
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        )}
      </div>

      {/* Quick Actions */}
      <div className="glass-card p-6">
        <h2 className="font-black text-lg mb-4" style={{ color: 'var(--theme-text)' }}>إجراءات سريعة</h2>
        <div className="flex flex-wrap gap-3">
          {[
            { label: '+ إضافة منتج', to: '/admin/products' },
            { label: '+ إضافة فئة', to: '/admin/categories' },
            { label: 'تغيير الثيم', to: '/admin/theme' },
            { label: 'الإعدادات', to: '/admin/settings' },
          ].map((a) => (
            <a key={a.to} href={a.to} className="btn-ghost text-sm">{a.label}</a>
          ))}
        </div>
      </div>
    </div>
  );
}
