import { useNavigate } from 'react-router-dom';
import { useCartStore } from '../store/cartStore';
export default function Checkout() {
  const navigate = useNavigate();
  const { items } = useCartStore();
  if (items.length === 0) { navigate('/cart'); return null; }
  return <div style={{minHeight:'100vh',paddingTop:96,padding:32,textAlign:'center'}}><h1>إتمام الطلب</h1><p style={{color:'var(--text-muted)'}}>قريباً...</p></div>;
}
