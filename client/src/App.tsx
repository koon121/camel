import { Routes, Route, Navigate } from 'react-router-dom';
import { AnimatePresence } from 'framer-motion';
import { useUIStore } from './store/uiStore';
import Navbar from './components/Navbar';
import Footer from './components/Footer';
import WhatsAppButton from './components/WhatsAppButton';
import AuthModal from './components/AuthModal';
import BottomNav from './components/BottomNav';
import Home from './pages/Home';
import Products from './pages/Products';
import ProductDetail from './pages/ProductDetail';
import Cart from './pages/Cart';
import About from './pages/About';
import Contact from './pages/Contact';
import NotFound from './pages/NotFound';
import Login from './pages/admin/Login';
import Dashboard from './pages/admin/Dashboard';
import AdminProducts from './pages/admin/AdminProducts';
import AdminCategories from './pages/admin/AdminCategories';
import AdminBanners from './pages/admin/AdminBanners';
import AdminSettings from './pages/admin/AdminSettings';
import AdminTheme from './pages/admin/AdminTheme';
import AdminMessages from './pages/admin/AdminMessages';
import AdminOrders from './pages/admin/AdminOrders';
import AdminShipping from './pages/admin/AdminShipping';
import AdminCoupons from './pages/admin/AdminCoupons';
import AdminCustomers from './pages/admin/AdminCustomers';
import AdminReports from './pages/admin/AdminReports';

function AdminRoute({ children }: { children: React.ReactNode }) {
  return localStorage.getItem('admin_token') ? <>{children}</> : <Navigate to="/admin/login" replace />;
}
const A = ({ c }: { c: React.ReactNode }) => <AdminRoute>{c}</AdminRoute>;

const Store = ({ children }: { children: React.ReactNode }) => (
  <><Navbar />{children}<Footer /><WhatsAppButton /><BottomNav /></>
);

export default function App() {
  const { authModalOpen, authModalTab, closeAuth } = useUIStore();
  return (
    <>
      <AuthModal open={authModalOpen} onClose={closeAuth} defaultTab={authModalTab} />
      <AnimatePresence mode="wait">
        <Routes>
          <Route path="/admin/login"      element={<Login />} />
          <Route path="/admin"            element={<Navigate to="/admin/dashboard" replace />} />
          <Route path="/admin/dashboard"  element={<A c={<Dashboard />} />} />
          <Route path="/admin/products"   element={<A c={<AdminProducts />} />} />
          <Route path="/admin/categories" element={<A c={<AdminCategories />} />} />
          <Route path="/admin/banners"    element={<A c={<AdminBanners />} />} />
          <Route path="/admin/orders"     element={<A c={<AdminOrders />} />} />
          <Route path="/admin/customers"  element={<A c={<AdminCustomers />} />} />
          <Route path="/admin/shipping"   element={<A c={<AdminShipping />} />} />
          <Route path="/admin/coupons"    element={<A c={<AdminCoupons />} />} />
          <Route path="/admin/reports"    element={<A c={<AdminReports />} />} />
          <Route path="/admin/messages"   element={<A c={<AdminMessages />} />} />
          <Route path="/admin/theme"      element={<A c={<AdminTheme />} />} />
          <Route path="/admin/settings"   element={<A c={<AdminSettings />} />} />
          <Route path="/"            element={<Store><Home /></Store>} />
          <Route path="/products"    element={<Store><Products /></Store>} />
          <Route path="/products/:id" element={<Store><ProductDetail /></Store>} />
          <Route path="/cart"        element={<Store><Cart /></Store>} />
          <Route path="/about"       element={<Store><About /></Store>} />
          <Route path="/contact"     element={<Store><Contact /></Store>} />
          <Route path="/login"       element={<Navigate to="/" replace />} />
          <Route path="/profile"     element={<Store><div style={{minHeight:'80vh',paddingTop:96,textAlign:'center',fontFamily:'Tajawal,sans-serif'}}><h2>الملف الشخصي</h2></div></Store>} />
          <Route path="*"            element={<NotFound />} />
        </Routes>
      </AnimatePresence>
    </>
  );
}
