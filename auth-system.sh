#!/bin/bash
set -e
echo "🔐 نظام المستخدمين الكامل..."

BASE="/var/www/halawa-store"
CLIENT="$BASE/client/src"
SERVER="$BASE/server/src"

# ============================================================
# 1. DB MIGRATION — Users table
# ============================================================
cat >> $SERVER/db/migrate.ts << 'MIGRATE'

// Users table
const safeCreate = (sql: string) => { try { db.prepare(sql).run(); } catch {} };
MIGRATE

# Rewrite migrate to add users table
cat > $SERVER/db/migrate.ts << 'MIGRATE'
import { getDb } from './setup';

export function migrate() {
  const db = getDb();

  db.exec(`
    CREATE TABLE IF NOT EXISTS customers (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      name TEXT NOT NULL,
      phone TEXT,
      email TEXT,
      address TEXT,
      city TEXT,
      total_orders INTEGER DEFAULT 0,
      total_spent REAL DEFAULT 0,
      created_at TEXT DEFAULT (datetime('now'))
    );

    CREATE TABLE IF NOT EXISTS users (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      name TEXT NOT NULL,
      email TEXT UNIQUE NOT NULL,
      phone TEXT,
      password_hash TEXT NOT NULL,
      role TEXT DEFAULT 'customer',
      avatar TEXT DEFAULT '',
      address TEXT DEFAULT '',
      city TEXT DEFAULT '',
      active INTEGER DEFAULT 1,
      created_at TEXT DEFAULT (datetime('now'))
    );

    CREATE TABLE IF NOT EXISTS shipping_companies (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      name_ar TEXT NOT NULL,
      name_en TEXT,
      logo TEXT DEFAULT '🚚',
      cost REAL DEFAULT 25,
      free_above REAL DEFAULT 200,
      delivery_days TEXT DEFAULT '2-5 أيام',
      active INTEGER DEFAULT 1
    );

    CREATE TABLE IF NOT EXISTS coupons (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      code TEXT UNIQUE NOT NULL,
      type TEXT DEFAULT 'percent',
      value REAL NOT NULL,
      min_order REAL DEFAULT 0,
      max_uses INTEGER DEFAULT 0,
      used_count INTEGER DEFAULT 0,
      expires_at TEXT,
      active INTEGER DEFAULT 1,
      created_at TEXT DEFAULT (datetime('now'))
    );

    CREATE TABLE IF NOT EXISTS analytics (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      event TEXT,
      product_id INTEGER,
      value REAL DEFAULT 0,
      date TEXT DEFAULT (date('now')),
      created_at TEXT DEFAULT (datetime('now'))
    );
  `);

  const sa = (sql: string) => { try { db.prepare(sql).run(); } catch {} };
  sa(`ALTER TABLE products ADD COLUMN stock_quantity INTEGER DEFAULT 999`);
  sa(`ALTER TABLE products ADD COLUMN sku TEXT DEFAULT ''`);
  sa(`ALTER TABLE products ADD COLUMN weight REAL DEFAULT 0`);
  sa(`ALTER TABLE products ADD COLUMN sale_price REAL DEFAULT 0`);
  sa(`ALTER TABLE orders ADD COLUMN order_number TEXT`);
  sa(`ALTER TABLE orders ADD COLUMN customer_id INTEGER`);
  sa(`ALTER TABLE orders ADD COLUMN user_id INTEGER`);
  sa(`ALTER TABLE orders ADD COLUMN customer_email TEXT`);
  sa(`ALTER TABLE orders ADD COLUMN address TEXT`);
  sa(`ALTER TABLE orders ADD COLUMN city TEXT`);
  sa(`ALTER TABLE orders ADD COLUMN subtotal REAL DEFAULT 0`);
  sa(`ALTER TABLE orders ADD COLUMN shipping_cost REAL DEFAULT 0`);
  sa(`ALTER TABLE orders ADD COLUMN discount REAL DEFAULT 0`);
  sa(`ALTER TABLE orders ADD COLUMN payment_method TEXT DEFAULT 'cod'`);
  sa(`ALTER TABLE orders ADD COLUMN payment_status TEXT DEFAULT 'pending'`);
  sa(`ALTER TABLE orders ADD COLUMN shipping_company TEXT`);
  sa(`ALTER TABLE orders ADD COLUMN tracking_number TEXT`);
  sa(`ALTER TABLE orders ADD COLUMN notes TEXT`);
  sa(`ALTER TABLE orders ADD COLUMN updated_at TEXT`);

  db.close();
  console.log('✅ Migration done');
}
MIGRATE

# ============================================================
# 2. AUTH ROUTES — Register, Login, Profile
# ============================================================
cat > $SERVER/routes/auth.ts << 'AUTHROUTES'
import { Router, Request, Response, NextFunction } from 'express';
import bcrypt from 'bcryptjs';
import jwt from 'jsonwebtoken';
import { getDb } from '../db/setup';

const router = Router();
const SECRET = process.env.JWT_SECRET || 'secret';

// Middleware: verify user token
export function userAuth(req: any, res: Response, next: NextFunction) {
  const header = req.headers.authorization;
  if (!header?.startsWith('Bearer ')) return res.status(401).json({ error: 'غير مصرح' });
  try {
    req.user = jwt.verify(header.split(' ')[1], SECRET);
    next();
  } catch {
    return res.status(401).json({ error: 'رمز التحقق غير صالح' });
  }
}

// Register
router.post('/register', async (req, res) => {
  const { name, email, phone, password, city, address } = req.body;
  if (!name || !email || !password) return res.status(400).json({ error: 'الاسم والبريد وكلمة المرور مطلوبة' });
  if (password.length < 6) return res.status(400).json({ error: 'كلمة المرور يجب أن تكون 6 أحرف على الأقل' });

  const db = getDb();
  const existing = db.prepare(`SELECT id FROM users WHERE email=?`).get(email);
  if (existing) { db.close(); return res.status(400).json({ error: 'البريد الإلكتروني مستخدم مسبقاً' }); }

  const hash = bcrypt.hashSync(password, 10);
  const r = db.prepare(`INSERT INTO users (name,email,phone,password_hash,role,city,address) VALUES (?,?,?,?,'customer',?,?)`).run(name, email, phone||'', hash, city||'', address||'');
  const token = jwt.sign({ id: r.lastInsertRowid, email, role: 'customer', name }, SECRET, { expiresIn: '30d' });
  db.close();
  res.json({ token, user: { id: r.lastInsertRowid, name, email, role: 'customer' } });
});

// Login (unified — admin + customer)
router.post('/login', (req, res) => {
  const { email, password } = req.body;
  if (!email || !password) return res.status(400).json({ error: 'البريد وكلمة المرور مطلوبان' });

  const db = getDb();

  // Check admin first (by username or email)
  const admin = db.prepare(`SELECT * FROM admins WHERE username=?`).get(email) as any;
  if (admin && bcrypt.compareSync(password, admin.password_hash)) {
    const token = jwt.sign({ id: admin.id, username: admin.username, role: 'admin' }, SECRET, { expiresIn: '30d' });
    db.close();
    return res.json({ token, user: { id: admin.id, name: admin.username, email, role: 'admin' } });
  }

  // Check customer
  const user = db.prepare(`SELECT * FROM users WHERE email=? AND active=1`).get(email) as any;
  if (!user || !bcrypt.compareSync(password, user.password_hash)) {
    db.close();
    return res.status(401).json({ error: 'البريد أو كلمة المرور غير صحيحة' });
  }

  const token = jwt.sign({ id: user.id, email: user.email, role: user.role, name: user.name }, SECRET, { expiresIn: '30d' });
  db.close();
  res.json({ token, user: { id: user.id, name: user.name, email: user.email, phone: user.phone, city: user.city, address: user.address, role: user.role } });
});

// Get profile
router.get('/profile', userAuth, (req: any, res) => {
  const db = getDb();
  const user = db.prepare(`SELECT id,name,email,phone,city,address,role,created_at FROM users WHERE id=?`).get(req.user.id) as any;
  if (!user) { db.close(); return res.status(404).json({ error: 'المستخدم غير موجود' }); }
  const orders = db.prepare(`SELECT * FROM orders WHERE customer_phone=? OR customer_email=? ORDER BY created_at DESC LIMIT 10`).all(user.phone, user.email);
  db.close();
  res.json({ ...user, orders });
});

// Update profile
router.put('/profile', userAuth, (req: any, res) => {
  const { name, phone, city, address } = req.body;
  const db = getDb();
  db.prepare(`UPDATE users SET name=?,phone=?,city=?,address=? WHERE id=?`).run(name, phone, city, address, req.user.id);
  db.close();
  res.json({ success: true });
});

// Change password
router.post('/change-password', userAuth, (req: any, res) => {
  const { current, newPass } = req.body;
  const db = getDb();
  const user = db.prepare(`SELECT * FROM users WHERE id=?`).get(req.user.id) as any;
  if (!user || !bcrypt.compareSync(current, user.password_hash)) {
    db.close(); return res.status(400).json({ error: 'كلمة المرور الحالية غير صحيحة' });
  }
  db.prepare(`UPDATE users SET password_hash=? WHERE id=?`).run(bcrypt.hashSync(newPass, 10), req.user.id);
  db.close();
  res.json({ success: true });
});

// Admin: list users
router.get('/users', userAuth, (req: any, res) => {
  if (req.user.role !== 'admin') return res.status(403).json({ error: 'غير مصرح' });
  const db = getDb();
  const users = db.prepare(`SELECT id,name,email,phone,role,city,active,created_at FROM users ORDER BY created_at DESC`).all();
  db.close();
  res.json(users);
});

// Admin: toggle user status
router.patch('/users/:id', userAuth, (req: any, res) => {
  if (req.user.role !== 'admin') return res.status(403).json({ error: 'غير مصرح' });
  const { active } = req.body;
  const db = getDb();
  db.prepare(`UPDATE users SET active=? WHERE id=?`).run(active ? 1 : 0, req.params.id);
  db.close();
  res.json({ success: true });
});

export default router;
AUTHROUTES

# ============================================================
# 3. UPDATE SERVER INDEX — Add auth routes
# ============================================================
cat > $SERVER/index.ts << 'SINDEX'
import express from 'express';
import cors from 'cors';
import path from 'path';
import dotenv from 'dotenv';
dotenv.config({ path: path.join(__dirname, '../../.env') });

import { initDb } from './db/setup';
import { migrate } from './db/migrate';
import publicRoutes from './routes/public';
import adminRoutes from './routes/admin';
import authRoutes from './routes/auth';

initDb();
migrate();

const app = express();
const PORT = process.env.PORT || 3001;

app.use(cors({
  origin: ['http://localhost:5173','http://localhost:5174','https://fixsa.store','https://www.fixsa.store'],
  credentials: true
}));
app.use(express.json({ limit: '20mb' }));
app.use('/uploads', express.static(path.join(__dirname, '../uploads')));

app.use('/api', publicRoutes);
app.use('/api/admin', adminRoutes);
app.use('/api/auth', authRoutes);

app.get('/health', (_, res) => res.json({ status: 'ok', message: '✅ حلويات الأصيل API' }));

app.listen(PORT, () => console.log(`🚀 Server: http://localhost:${PORT}`));
SINDEX

# ============================================================
# 4. AUTH STORE — Zustand
# ============================================================
cat > $CLIENT/store/authStore.ts << 'AUTHSTORE'
import { create } from 'zustand';
import { persist } from 'zustand/middleware';

export interface User {
  id: number;
  name: string;
  email: string;
  phone?: string;
  city?: string;
  address?: string;
  role: 'admin' | 'customer';
}

interface AuthStore {
  user: User | null;
  token: string | null;
  isAdmin: () => boolean;
  isLoggedIn: () => boolean;
  login: (token: string, user: User) => void;
  logout: () => void;
  updateUser: (user: Partial<User>) => void;
}

export const useAuthStore = create<AuthStore>()(
  persist(
    (set, get) => ({
      user: null,
      token: null,
      isAdmin: () => get().user?.role === 'admin',
      isLoggedIn: () => !!get().token,
      login: (token, user) => {
        localStorage.setItem('auth_token', token);
        if (user.role === 'admin') {
          localStorage.setItem('admin_token', token);
          localStorage.setItem('admin_username', user.name);
        }
        set({ token, user });
      },
      logout: () => {
        localStorage.removeItem('auth_token');
        localStorage.removeItem('admin_token');
        localStorage.removeItem('admin_username');
        set({ token: null, user: null });
      },
      updateUser: (updates) => set(s => ({ user: s.user ? { ...s.user, ...updates } : null })),
    }),
    { name: 'auth-store', partialize: s => ({ token: s.token, user: s.user }) }
  )
);
AUTHSTORE

# ============================================================
# 5. API LIB — Update to use auth token
# ============================================================
cat > $CLIENT/lib/api.ts << 'APILIB'
import axios from 'axios';

const api = axios.create({ baseURL: '/api' });

api.interceptors.request.use(config => {
  const token = localStorage.getItem('auth_token') || localStorage.getItem('admin_token');
  if (token) config.headers.Authorization = `Bearer ${token}`;
  return config;
});

api.interceptors.response.use(
  r => r,
  err => {
    if (err.response?.status === 401) {
      localStorage.removeItem('auth_token');
      localStorage.removeItem('admin_token');
    }
    return Promise.reject(err);
  }
);

export default api;
APILIB

# ============================================================
# 6. UNIFIED LOGIN PAGE — Admin + Customer
# ============================================================
cat > $CLIENT/pages/auth/LoginPage.tsx << 'LOGIN'
import { useState } from 'react';
import { useNavigate, Link, useSearchParams } from 'react-router-dom';
import { motion, AnimatePresence } from 'framer-motion';
import { Mail, Lock, Eye, EyeOff, User, Phone, MapPin } from 'lucide-react';
import toast from 'react-hot-toast';
import { useAuthStore } from '../../store/authStore';
import api from '../../lib/api';

export default function LoginPage() {
  const [mode, setMode] = useState<'login'|'register'>('login');
  const [showPass, setShowPass] = useState(false);
  const [loading, setLoading] = useState(false);
  const [form, setForm] = useState({ name:'', email:'', phone:'', password:'', confirmPass:'', city:'', address:'' });
  const { login } = useAuthStore();
  const navigate = useNavigate();
  const [params] = useSearchParams();
  const redirect = params.get('redirect') || '/';

  const f = (k: string) => ({ value: (form as any)[k], onChange: (e: any) => setForm({...form, [k]: e.target.value}) });

  const handleLogin = async () => {
    if (!form.email || !form.password) { toast.error('يرجى تعبئة جميع الحقول'); return; }
    setLoading(true);
    try {
      const r = await api.post('/auth/login', { email: form.email, password: form.password });
      login(r.data.token, r.data.user);
      toast.success(`مرحباً ${r.data.user.name} 👋`, { className: 'liquid-toast' });
      if (r.data.user.role === 'admin') navigate('/admin/dashboard');
      else navigate(redirect);
    } catch (e: any) {
      toast.error(e.response?.data?.error || 'بيانات الدخول غير صحيحة', { className: 'liquid-toast' });
    }
    setLoading(false);
  };

  const handleRegister = async () => {
    if (!form.name || !form.email || !form.password) { toast.error('يرجى تعبئة الحقول المطلوبة'); return; }
    if (form.password.length < 6) { toast.error('كلمة المرور يجب أن تكون 6 أحرف على الأقل'); return; }
    if (form.password !== form.confirmPass) { toast.error('كلمة المرور غير متطابقة'); return; }
    setLoading(true);
    try {
      const r = await api.post('/auth/register', { name:form.name, email:form.email, phone:form.phone, password:form.password, city:form.city, address:form.address });
      login(r.data.token, r.data.user);
      toast.success('تم إنشاء حسابك بنجاح 🎉', { className: 'liquid-toast' });
      navigate(redirect);
    } catch (e: any) {
      toast.error(e.response?.data?.error || 'حدث خطأ، يرجى المحاولة', { className: 'liquid-toast' });
    }
    setLoading(false);
  };

  return (
    <div className="min-h-screen flex items-center justify-center p-4" style={{ background: 'var(--bg-deep)' }}>
      {/* Background */}
      <div className="fixed inset-0 pointer-events-none" style={{
        background: 'radial-gradient(ellipse at 30% 40%, var(--glow-soft) 0%, transparent 60%), radial-gradient(ellipse at 80% 70%, var(--glass) 0%, transparent 50%)'
      }} />

      <motion.div className="w-full max-w-md relative z-10"
        initial={{ opacity:0, y:30 }} animate={{ opacity:1, y:0 }} transition={{ duration:0.5 }}>

        {/* Logo */}
        <div className="text-center mb-8">
          <Link to="/" className="inline-block">
            <div className="text-5xl mb-3">🍰</div>
            <h1 className="display text-2xl font-bold text-accent">حلويات الأصيل</h1>
          </Link>
        </div>

        {/* Tabs */}
        <div className="glass-sm flex p-1 rounded-2xl mb-6">
          {[{id:'login',label:'تسجيل الدخول'},{id:'register',label:'حساب جديد'}].map(t => (
            <button key={t.id} onClick={() => setMode(t.id as any)}
              className="flex-1 py-2.5 rounded-xl text-sm font-bold transition-all"
              style={mode===t.id ? {background:'var(--accent)',color:'#fff'} : {color:'var(--text-muted)'}}>
              {t.label}
            </button>
          ))}
        </div>

        <div className="glass-card p-7">
          <AnimatePresence mode="wait">
            {mode === 'login' ? (
              <motion.div key="login" initial={{opacity:0,x:-20}} animate={{opacity:1,x:0}} exit={{opacity:0,x:20}}>
                <div className="space-y-4">
                  <div>
                    <label className="block text-xs text-muted mb-1.5">البريد الإلكتروني أو اسم المستخدم</label>
                    <div className="relative">
                      <Mail className="absolute right-3 top-1/2 -translate-y-1/2 w-4 h-4 text-muted pointer-events-none"/>
                      <input {...f('email')} placeholder="example@email.com" style={{paddingRight:'40px'}}
                        onKeyDown={e => e.key==='Enter' && handleLogin()} />
                    </div>
                  </div>
                  <div>
                    <label className="block text-xs text-muted mb-1.5">كلمة المرور</label>
                    <div className="relative">
                      <Lock className="absolute right-3 top-1/2 -translate-y-1/2 w-4 h-4 text-muted pointer-events-none"/>
                      <input type={showPass?'text':'password'} {...f('password')} placeholder="••••••••"
                        style={{paddingRight:'40px',paddingLeft:'40px'}}
                        onKeyDown={e => e.key==='Enter' && handleLogin()} />
                      <button onClick={() => setShowPass(!showPass)}
                        className="absolute left-3 top-1/2 -translate-y-1/2" style={{color:'var(--text-muted)',background:'none',border:'none',cursor:'pointer'}}>
                        {showPass ? <EyeOff className="w-4 h-4"/> : <Eye className="w-4 h-4"/>}
                      </button>
                    </div>
                  </div>
                  <button onClick={handleLogin} disabled={loading} className="accent-btn w-full justify-center py-3 text-base">
                    {loading ? (
                      <span className="flex items-center gap-2"><svg className="animate-spin w-4 h-4" viewBox="0 0 24 24" fill="none"><circle className="opacity-25" cx="12" cy="12" r="10" stroke="currentColor" strokeWidth="4"/><path className="opacity-75" fill="currentColor" d="M4 12a8 8 0 018-8v8z"/></svg>جاري الدخول...</span>
                    ) : '→ تسجيل الدخول'}
                  </button>
                </div>

                {/* Demo hint */}
                <div className="mt-4 p-3 rounded-xl text-center" style={{background:'var(--glass2)',border:'1px solid var(--border-soft)'}}>
                  <p className="text-xs text-muted">للإدارة: <span className="text-accent font-mono">admin</span> / <span className="text-accent font-mono">admin123</span></p>
                </div>
              </motion.div>
            ) : (
              <motion.div key="register" initial={{opacity:0,x:20}} animate={{opacity:1,x:0}} exit={{opacity:0,x:-20}}>
                <div className="space-y-3">
                  <div>
                    <label className="block text-xs text-muted mb-1.5">الاسم الكامل *</label>
                    <div className="relative">
                      <User className="absolute right-3 top-1/2 -translate-y-1/2 w-4 h-4 text-muted pointer-events-none"/>
                      <input {...f('name')} placeholder="محمد أحمد" style={{paddingRight:'40px'}} />
                    </div>
                  </div>
                  <div>
                    <label className="block text-xs text-muted mb-1.5">البريد الإلكتروني *</label>
                    <div className="relative">
                      <Mail className="absolute right-3 top-1/2 -translate-y-1/2 w-4 h-4 text-muted pointer-events-none"/>
                      <input type="email" {...f('email')} placeholder="example@email.com" style={{paddingRight:'40px'}} />
                    </div>
                  </div>
                  <div>
                    <label className="block text-xs text-muted mb-1.5">رقم الجوال</label>
                    <div className="relative">
                      <Phone className="absolute right-3 top-1/2 -translate-y-1/2 w-4 h-4 text-muted pointer-events-none"/>
                      <input {...f('phone')} placeholder="05xxxxxxxx" style={{paddingRight:'40px'}} />
                    </div>
                  </div>
                  <div className="grid grid-cols-2 gap-3">
                    <div>
                      <label className="block text-xs text-muted mb-1.5">كلمة المرور *</label>
                      <input type={showPass?'text':'password'} {...f('password')} placeholder="6 أحرف+" />
                    </div>
                    <div>
                      <label className="block text-xs text-muted mb-1.5">تأكيد كلمة المرور *</label>
                      <input type={showPass?'text':'password'} {...f('confirmPass')} placeholder="••••••••" />
                    </div>
                  </div>
                  <div>
                    <label className="block text-xs text-muted mb-1.5">المدينة</label>
                    <div className="relative">
                      <MapPin className="absolute right-3 top-1/2 -translate-y-1/2 w-4 h-4 text-muted pointer-events-none"/>
                      <select {...f('city')} style={{paddingRight:'40px'}}>
                        <option value="">اختر مدينتك</option>
                        {['الرياض','جدة','مكة المكرمة','المدينة المنورة','الدمام','الخبر','الأحساء','تبوك','أبها','القصيم'].map(c=><option key={c}>{c}</option>)}
                      </select>
                    </div>
                  </div>
                  <label className="flex items-start gap-2 cursor-pointer">
                    <input type="checkbox" required className="mt-1 w-auto"/>
                    <span className="text-xs text-muted">أوافق على <a href="/about" className="text-accent hover:underline">الشروط والأحكام</a> وسياسة الخصوصية</span>
                  </label>
                  <button onClick={handleRegister} disabled={loading} className="accent-btn w-full justify-center py-3 text-base">
                    {loading ? 'جاري إنشاء الحساب...' : '✨ إنشاء حساب جديد'}
                  </button>
                </div>
              </motion.div>
            )}
          </AnimatePresence>
        </div>

        <p className="text-center text-xs text-muted mt-5">
          <Link to="/" className="hover:text-accent transition-colors">← العودة للمتجر</Link>
        </p>
      </motion.div>
    </div>
  );
}
LOGIN

# ============================================================
# 7. USER PROFILE PAGE
# ============================================================
cat > $CLIENT/pages/auth/ProfilePage.tsx << 'PROFILE'
import { useEffect, useState } from 'react';
import { useNavigate } from 'react-router-dom';
import { motion } from 'framer-motion';
import { User, Phone, MapPin, Package, LogOut, Edit2, Save, Lock } from 'lucide-react';
import toast from 'react-hot-toast';
import { useAuthStore } from '../../store/authStore';
import api from '../../lib/api';

const statusColor: any = { 'جديد':'#00BCD4', 'قيد التنفيذ':'#FF9800', 'تم الشحن':'#9C27B0', 'مكتمل':'#4CAF50', 'ملغي':'#f44336' };

export default function ProfilePage() {
  const { user, logout, updateUser, isLoggedIn } = useAuthStore();
  const navigate = useNavigate();
  const [profile, setProfile] = useState<any>(null);
  const [editing, setEditing] = useState(false);
  const [form, setForm] = useState<any>({});
  const [passForm, setPassForm] = useState({ current:'', newPass:'', confirm:'' });
  const [activeTab, setActiveTab] = useState<'orders'|'profile'|'password'>('orders');

  useEffect(() => {
    if (!isLoggedIn()) { navigate('/login'); return; }
    api.get('/auth/profile').then(r => {
      setProfile(r.data);
      setForm({ name: r.data.name, phone: r.data.phone||'', city: r.data.city||'', address: r.data.address||'' });
    }).catch(() => navigate('/login'));
  }, []);

  const saveProfile = async () => {
    await api.put('/auth/profile', form);
    updateUser(form);
    setEditing(false);
    toast.success('تم تحديث الملف الشخصي ✓', { className: 'liquid-toast' });
  };

  const changePassword = async () => {
    if (!passForm.newPass || passForm.newPass !== passForm.confirm) { toast.error('كلمة المرور غير متطابقة'); return; }
    if (passForm.newPass.length < 6) { toast.error('يجب 6 أحرف على الأقل'); return; }
    try {
      await api.post('/auth/change-password', { current: passForm.current, newPass: passForm.newPass });
      toast.success('تم تغيير كلمة المرور ✓', { className: 'liquid-toast' });
      setPassForm({ current:'', newPass:'', confirm:'' });
    } catch (e: any) {
      toast.error(e.response?.data?.error || 'كلمة المرور الحالية خاطئة');
    }
  };

  const handleLogout = () => { logout(); navigate('/'); toast.success('تم تسجيل الخروج'); };

  if (!profile) return (
    <div className="min-h-screen flex items-center justify-center">
      <div className="text-4xl animate-pulse">🍰</div>
    </div>
  );

  return (
    <motion.div className="min-h-screen pt-24 pb-16 px-4" initial={{opacity:0}} animate={{opacity:1}}>
      <div className="container max-w-4xl mx-auto">
        {/* Header */}
        <div className="glass-card p-6 mb-6 flex items-center gap-4">
          <div className="w-16 h-16 rounded-2xl flex items-center justify-center text-2xl font-bold text-white"
            style={{background:'linear-gradient(135deg,var(--accent),var(--accent-deep))'}}>
            {profile.name?.[0]?.toUpperCase()}
          </div>
          <div className="flex-1">
            <h1 className="display text-2xl font-bold">{profile.name}</h1>
            <p className="text-muted text-sm">{profile.email}</p>
            <p className="text-xs mt-1" style={{color:'var(--text-dim)'}}>عميل منذ {profile.created_at?.split('T')[0]}</p>
          </div>
          <button onClick={handleLogout} className="btn-outline text-sm py-2 px-4 flex items-center gap-2" style={{borderColor:'#EF4444',color:'#EF4444'}}>
            <LogOut className="w-4 h-4"/>خروج
          </button>
        </div>

        {/* Stats */}
        <div className="grid-4 mb-6">
          {[
            { label:'الطلبات', val: profile.orders?.length || 0, icon:'🛍️' },
            { label:'المكتملة', val: profile.orders?.filter((o:any)=>o.status==='مكتمل').length||0, icon:'✅' },
            { label:'المدينة', val: profile.city||'—', icon:'📍' },
            { label:'الجوال', val: profile.phone||'—', icon:'📱' },
          ].map((s,i) => (
            <div key={i} className="glass-card p-4 text-center">
              <div className="text-2xl mb-2">{s.icon}</div>
              <div className="font-bold text-sm">{s.val}</div>
              <div className="text-muted text-xs mt-0.5">{s.label}</div>
            </div>
          ))}
        </div>

        {/* Tabs */}
        <div className="flex gap-2 mb-5 glass-sm p-1 rounded-2xl">
          {[{id:'orders',label:'طلباتي 🛍️'},{id:'profile',label:'بياناتي 👤'},{id:'password',label:'كلمة المرور 🔒'}].map(t => (
            <button key={t.id} onClick={() => setActiveTab(t.id as any)}
              className="flex-1 py-2.5 rounded-xl text-xs font-bold transition-all"
              style={activeTab===t.id?{background:'var(--accent)',color:'#fff'}:{color:'var(--text-muted)'}}>
              {t.label}
            </button>
          ))}
        </div>

        {/* Orders */}
        {activeTab === 'orders' && (
          <div className="space-y-3">
            {profile.orders?.length === 0 && (
              <div className="glass-card p-12 text-center">
                <div className="text-5xl mb-4">🛍️</div>
                <p className="text-muted">لا توجد طلبات بعد</p>
                <a href="/products" className="btn-primary mt-4 inline-flex text-sm py-2 px-5">تسوق الآن</a>
              </div>
            )}
            {profile.orders?.map((o: any) => {
              let items: any[] = [];
              try { items = JSON.parse(o.items_json || '[]'); } catch {}
              return (
                <div key={o.id} className="glass-card p-5">
                  <div className="flex items-start justify-between mb-3">
                    <div>
                      <p className="font-bold text-sm text-accent">{o.order_number || `#${o.id}`}</p>
                      <p className="text-xs text-muted mt-0.5">{o.created_at?.split('T')[0]}</p>
                    </div>
                    <span className="text-xs font-bold px-2 py-1 rounded-full"
                      style={{background:`${statusColor[o.status]||'#666'}20`, color:statusColor[o.status]||'#666', border:`1px solid ${statusColor[o.status]||'#666'}40`}}>
                      {o.status}
                    </span>
                  </div>
                  <div className="flex items-center gap-3 mb-3 overflow-x-auto">
                    {items.slice(0,4).map((item:any, i:number) => (
                      <img key={i} src={item.image_path} alt={item.name_ar} className="w-12 h-12 rounded-xl object-cover flex-shrink-0"
                        onError={e=>{(e.target as HTMLImageElement).src='https://picsum.photos/100/100?random=1'}} />
                    ))}
                    {items.length > 4 && <span className="text-muted text-xs">+{items.length-4}</span>}
                  </div>
                  <div className="flex justify-between items-center text-sm">
                    <span className="text-muted">{items.length} منتج</span>
                    <span className="font-black text-accent text-lg">{o.total} ﷼</span>
                  </div>
                </div>
              );
            })}
          </div>
        )}

        {/* Profile Edit */}
        {activeTab === 'profile' && (
          <div className="glass-card p-6">
            <div className="flex items-center justify-between mb-5">
              <h2 className="display text-lg font-bold flex items-center gap-2"><User className="w-5 h-5 text-accent"/>بياناتي الشخصية</h2>
              <button onClick={() => editing ? saveProfile() : setEditing(true)}
                className="btn-outline text-sm py-2 px-4 flex items-center gap-1.5">
                {editing ? <><Save className="w-3.5 h-3.5"/>حفظ</> : <><Edit2 className="w-3.5 h-3.5"/>تعديل</>}
              </button>
            </div>
            <div className="grid grid-cols-1 sm:grid-cols-2 gap-4">
              {[
                {k:'name', l:'الاسم', icon:<User className="w-4 h-4"/>},
                {k:'phone', l:'الجوال', icon:<Phone className="w-4 h-4"/>},
                {k:'city', l:'المدينة', icon:<MapPin className="w-4 h-4"/>},
              ].map(f => (
                <div key={f.k}>
                  <label className="block text-xs text-muted mb-1.5">{f.l}</label>
                  {editing ? (
                    <div className="relative">
                      <span className="absolute right-3 top-1/2 -translate-y-1/2 text-muted">{f.icon}</span>
                      <input value={form[f.k]||''} onChange={e=>setForm({...form,[f.k]:e.target.value})} style={{paddingRight:'40px'}}/>
                    </div>
                  ) : (
                    <p className="py-2.5 px-3 glass-sm rounded-xl text-sm">{(profile as any)[f.k] || '—'}</p>
                  )}
                </div>
              ))}
              <div className="sm:col-span-2">
                <label className="block text-xs text-muted mb-1.5">العنوان</label>
                {editing ? (
                  <textarea rows={2} value={form.address||''} onChange={e=>setForm({...form,address:e.target.value})} placeholder="الحي، الشارع، رقم المبنى..."/>
                ) : (
                  <p className="py-2.5 px-3 glass-sm rounded-xl text-sm">{profile.address || '—'}</p>
                )}
              </div>
            </div>
          </div>
        )}

        {/* Change Password */}
        {activeTab === 'password' && (
          <div className="glass-card p-6 max-w-sm mx-auto">
            <h2 className="display text-lg font-bold mb-5 flex items-center gap-2"><Lock className="w-5 h-5 text-accent"/>تغيير كلمة المرور</h2>
            <div className="space-y-3">
              <div><label className="block text-xs text-muted mb-1.5">كلمة المرور الحالية</label>
                <input type="password" placeholder="••••••••" value={passForm.current} onChange={e=>setPassForm({...passForm,current:e.target.value})}/></div>
              <div><label className="block text-xs text-muted mb-1.5">كلمة المرور الجديدة</label>
                <input type="password" placeholder="6 أحرف على الأقل" value={passForm.newPass} onChange={e=>setPassForm({...passForm,newPass:e.target.value})}/></div>
              <div><label className="block text-xs text-muted mb-1.5">تأكيد كلمة المرور</label>
                <input type="password" placeholder="••••••••" value={passForm.confirm} onChange={e=>setPassForm({...passForm,confirm:e.target.value})}/></div>
              <button onClick={changePassword} className="accent-btn w-full justify-center">تغيير كلمة المرور</button>
            </div>
          </div>
        )}
      </div>
    </motion.div>
  );
}
PROFILE

# ============================================================
# 8. NAVBAR — Add login/user menu
# ============================================================
cat > $CLIENT/components/Navbar.tsx << 'NAVBAR'
import { useState, useEffect, useRef } from 'react';
import { Link, useLocation, useNavigate } from 'react-router-dom';
import { ShoppingCart, Menu, X, User, LogOut, Settings, Package } from 'lucide-react';
import { motion, AnimatePresence } from 'framer-motion';
import { useCartStore } from '../store/cartStore';
import { useAuthStore } from '../store/authStore';
import api from '../lib/api';

export default function Navbar() {
  const [open, setOpen] = useState(false);
  const [userMenu, setUserMenu] = useState(false);
  const [scrolled, setScrolled] = useState(false);
  const [settings, setSettings] = useState<any>({});
  const items = useCartStore(s => s.items);
  const { user, isLoggedIn, logout } = useAuthStore();
  const location = useLocation();
  const navigate = useNavigate();
  const menuRef = useRef<HTMLDivElement>(null);
  const cartCount = items.reduce((s, i) => s + i.qty, 0);

  useEffect(() => {
    api.get('/settings/public').then(r => setSettings(r.data));
    const fn = () => setScrolled(window.scrollY > 30);
    window.addEventListener('scroll', fn);
    const close = (e: MouseEvent) => { if (menuRef.current && !menuRef.current.contains(e.target as Node)) setUserMenu(false); };
    document.addEventListener('mousedown', close);
    return () => { window.removeEventListener('scroll', fn); document.removeEventListener('mousedown', close); };
  }, []);

  useEffect(() => { setOpen(false); setUserMenu(false); }, [location]);

  const links = [
    { to:'/', label:'الرئيسية' },
    { to:'/products', label:'المنتجات' },
    { to:'/about', label:'من نحن' },
    { to:'/contact', label:'تواصل معنا' },
  ];

  const handleLogout = () => { logout(); navigate('/'); };

  return (
    <nav className={`navbar ${scrolled ? 'scrolled' : ''}`}>
      <div className="navbar-inner">
        <Link to="/" className="display font-bold text-accent flex items-center gap-2 text-lg" style={{textDecoration:'none'}}>
          🍰 {settings.store_name_ar || 'حلويات الأصيل'}
        </Link>

        <div className="nav-links">
          {links.map(l => (
            <Link key={l.to} to={l.to}
              className={`nav-link ${location.pathname===l.to?'active':''}`}>
              {l.label}
            </Link>
          ))}
        </div>

        <div className="flex items-center gap-2">
          {/* Cart */}
          <Link to="/cart" className="relative p-2 rounded-xl transition-all hover:bg-white/10">
            <ShoppingCart className="w-5 h-5 text-accent"/>
            <AnimatePresence>
              {cartCount > 0 && (
                <motion.span key={cartCount} initial={{scale:0}} animate={{scale:1}} exit={{scale:0}}
                  className="absolute -top-1 -left-1 w-5 h-5 rounded-full text-xs flex items-center justify-center font-black text-white"
                  style={{background:'var(--accent)'}}>
                  {cartCount}
                </motion.span>
              )}
            </AnimatePresence>
          </Link>

          {/* User Menu */}
          <div className="relative" ref={menuRef}>
            {isLoggedIn() ? (
              <>
                <button onClick={() => setUserMenu(!userMenu)}
                  className="flex items-center gap-2 py-2 px-3 rounded-xl transition-all hover:bg-white/10">
                  <div className="w-7 h-7 rounded-lg flex items-center justify-center text-xs font-bold text-white"
                    style={{background:'linear-gradient(135deg,var(--accent),var(--accent-deep))'}}>
                    {user?.name?.[0]?.toUpperCase()}
                  </div>
                  <span className="hidden sm:block text-sm font-medium" style={{maxWidth:'80px',overflow:'hidden',textOverflow:'ellipsis',whiteSpace:'nowrap'}}>
                    {user?.name?.split(' ')[0]}
                  </span>
                </button>
                <AnimatePresence>
                  {userMenu && (
                    <motion.div initial={{opacity:0,y:8,scale:0.95}} animate={{opacity:1,y:0,scale:1}} exit={{opacity:0,y:8,scale:0.95}}
                      className="absolute left-0 top-full mt-2 w-52 glass-card p-2 shadow-xl"
                      style={{zIndex:200,minWidth:'200px'}}>
                      <div className="px-3 py-2 mb-1 border-b" style={{borderColor:'var(--border-soft)'}}>
                        <p className="font-bold text-sm">{user?.name}</p>
                        <p className="text-xs text-muted">{user?.email}</p>
                      </div>
                      {user?.role === 'admin' && (
                        <Link to="/admin/dashboard"
                          className="flex items-center gap-2 px-3 py-2.5 rounded-xl text-sm hover:bg-white/10 transition-all text-accent font-bold">
                          <Settings className="w-4 h-4"/>لوحة التحكم
                        </Link>
                      )}
                      <Link to="/profile"
                        className="flex items-center gap-2 px-3 py-2.5 rounded-xl text-sm hover:bg-white/10 transition-all">
                        <User className="w-4 h-4"/>ملفي الشخصي
                      </Link>
                      <Link to="/profile"
                        className="flex items-center gap-2 px-3 py-2.5 rounded-xl text-sm hover:bg-white/10 transition-all">
                        <Package className="w-4 h-4"/>طلباتي
                      </Link>
                      <button onClick={handleLogout}
                        className="flex items-center gap-2 px-3 py-2.5 rounded-xl text-sm w-full text-right transition-all hover:bg-red-500/10"
                        style={{color:'#EF4444',background:'none',border:'none',cursor:'pointer'}}>
                        <LogOut className="w-4 h-4"/>تسجيل الخروج
                      </button>
                    </motion.div>
                  )}
                </AnimatePresence>
              </>
            ) : (
              <Link to="/login"
                className="btn-outline text-sm py-2 px-4 flex items-center gap-1.5">
                <User className="w-4 h-4"/>دخول
              </Link>
            )}
          </div>

          <button onClick={() => setOpen(!open)} className="md:hidden p-2 rounded-xl hover:bg-white/10 transition-all"
            style={{background:'none',border:'none',cursor:'pointer',color:'var(--text)'}}>
            {open ? <X className="w-5 h-5"/> : <Menu className="w-5 h-5"/>}
          </button>
        </div>
      </div>

      {/* Mobile Menu */}
      <AnimatePresence>
        {open && (
          <motion.div initial={{opacity:0,height:0}} animate={{opacity:1,height:'auto'}}
            exit={{opacity:0,height:0}} className="md:hidden overflow-hidden nav-mobile open">
            {links.map(l => (
              <Link key={l.to} to={l.to} onClick={()=>setOpen(false)}
                className={`nav-link ${location.pathname===l.to?'active':''}`}
                style={{display:'block',padding:'14px 24px',borderBottom:'1px solid var(--border-soft)'}}>
                {l.label}
              </Link>
            ))}
            {!isLoggedIn() && (
              <Link to="/login" onClick={()=>setOpen(false)}
                style={{display:'block',padding:'14px 24px',color:'var(--accent)',fontWeight:'bold',textDecoration:'none'}}>
                👤 تسجيل الدخول / حساب جديد
              </Link>
            )}
            {isLoggedIn() && (
              <>
                <Link to="/profile" onClick={()=>setOpen(false)}
                  style={{display:'block',padding:'14px 24px',borderBottom:'1px solid var(--border-soft)',textDecoration:'none',color:'var(--text-muted)'}}>
                  👤 {user?.name}
                </Link>
                <button onClick={handleLogout}
                  style={{display:'block',width:'100%',padding:'14px 24px',textAlign:'right',color:'#EF4444',background:'none',border:'none',cursor:'pointer',fontFamily:'Tajawal,sans-serif',fontSize:'0.9rem'}}>
                  خروج →
                </button>
              </>
            )}
          </motion.div>
        )}
      </AnimatePresence>
    </nav>
  );
}
NAVBAR

# ============================================================
# 9. UPDATE APP.TSX — Add auth routes + protect admin
# ============================================================
cat > $CLIENT/App.tsx << 'APPTSX'
import { Routes, Route, Navigate } from 'react-router-dom';
import { AnimatePresence } from 'framer-motion';
import { useAuthStore } from './store/authStore';
import Navbar from './components/Navbar';
import Footer from './components/Footer';
import WhatsAppButton from './components/WhatsAppButton';
import Home from './pages/Home';
import Products from './pages/Products';
import ProductDetail from './pages/ProductDetail';
import Cart from './pages/Cart';
import Checkout from './pages/Checkout';
import About from './pages/About';
import Contact from './pages/Contact';
import NotFound from './pages/NotFound';
import LoginPage from './pages/auth/LoginPage';
import ProfilePage from './pages/auth/ProfilePage';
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
  const { isLoggedIn, isAdmin } = useAuthStore();
  if (!isLoggedIn()) return <Navigate to="/admin/login" replace />;
  if (!isAdmin()) return <Navigate to="/" replace />;
  return <>{children}</>;
}

const A = ({ c }: { c: React.ReactNode }) => <AdminRoute>{c}</AdminRoute>;

const Store = ({ children }: { children: React.ReactNode }) => (
  <><Navbar/>{children}<Footer/><WhatsAppButton/></>
);

export default function App() {
  return (
    <AnimatePresence mode="wait">
      <Routes>
        {/* Auth */}
        <Route path="/login"    element={<LoginPage />} />
        <Route path="/register" element={<LoginPage />} />
        <Route path="/profile"  element={<Store><ProfilePage /></Store>} />

        {/* Admin */}
        <Route path="/admin/login"      element={<Login />} />
        <Route path="/admin"            element={<Navigate to="/admin/dashboard" replace />} />
        <Route path="/admin/dashboard"  element={<A c={<Dashboard />}/>} />
        <Route path="/admin/products"   element={<A c={<AdminProducts />}/>} />
        <Route path="/admin/categories" element={<A c={<AdminCategories />}/>} />
        <Route path="/admin/banners"    element={<A c={<AdminBanners />}/>} />
        <Route path="/admin/orders"     element={<A c={<AdminOrders />}/>} />
        <Route path="/admin/customers"  element={<A c={<AdminCustomers />}/>} />
        <Route path="/admin/shipping"   element={<A c={<AdminShipping />}/>} />
        <Route path="/admin/coupons"    element={<A c={<AdminCoupons />}/>} />
        <Route path="/admin/reports"    element={<A c={<AdminReports />}/>} />
        <Route path="/admin/messages"   element={<A c={<AdminMessages />}/>} />
        <Route path="/admin/theme"      element={<A c={<AdminTheme />}/>} />
        <Route path="/admin/settings"   element={<A c={<AdminSettings />}/>} />

        {/* Store */}
        <Route path="/"           element={<Store><Home /></Store>} />
        <Route path="/products"   element={<Store><Products /></Store>} />
        <Route path="/products/:id" element={<Store><ProductDetail /></Store>} />
        <Route path="/cart"       element={<Store><Cart /></Store>} />
        <Route path="/checkout"   element={<Store><Checkout /></Store>} />
        <Route path="/about"      element={<Store><About /></Store>} />
        <Route path="/contact"    element={<Store><Contact /></Store>} />
        <Route path="*"           element={<NotFound />} />
      </Routes>
    </AnimatePresence>
  );
}
APPTSX

# ============================================================
# 10. CREATE auth pages directory
# ============================================================
mkdir -p $CLIENT/pages/auth

echo ""
echo "✅ نظام المستخدمين جاهز!"
echo ""
echo "شغّل:"
echo "cd /var/www/halawa-store/server && npm install && cd ../client && npm run build && cd .. && pm2 restart halawa-api"
