#!/bin/bash
set -e
echo "🚀 تطبيق PRD الكامل..."

BASE="/var/www/halawa-store"
CLIENT="$BASE/client/src"
SERVER="$BASE/server/src"

# ============================================================
# 1. DB MIGRATION — Add new tables
# ============================================================
cat > $SERVER/db/migrate.ts << 'MIGRATE'
import { getDb } from './setup';

export function migrate() {
  const db = getDb();
  db.exec(`
    -- Customers table
    CREATE TABLE IF NOT EXISTS customers (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      name TEXT NOT NULL,
      phone TEXT UNIQUE NOT NULL,
      email TEXT,
      address TEXT,
      city TEXT,
      total_orders INTEGER DEFAULT 0,
      total_spent REAL DEFAULT 0,
      created_at TEXT DEFAULT (datetime('now'))
    );

    -- Orders enhanced
    CREATE TABLE IF NOT EXISTS orders (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      order_number TEXT UNIQUE,
      customer_id INTEGER,
      customer_name TEXT,
      customer_phone TEXT,
      customer_email TEXT,
      address TEXT,
      city TEXT,
      items_json TEXT,
      subtotal REAL DEFAULT 0,
      shipping_cost REAL DEFAULT 0,
      discount REAL DEFAULT 0,
      total REAL DEFAULT 0,
      payment_method TEXT DEFAULT 'cod',
      payment_status TEXT DEFAULT 'pending',
      shipping_company TEXT,
      tracking_number TEXT,
      status TEXT DEFAULT 'جديد',
      notes TEXT,
      created_at TEXT DEFAULT (datetime('now')),
      updated_at TEXT DEFAULT (datetime('now')),
      FOREIGN KEY (customer_id) REFERENCES customers(id)
    );

    -- Shipping companies
    CREATE TABLE IF NOT EXISTS shipping_companies (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      name TEXT NOT NULL,
      name_en TEXT,
      logo TEXT,
      cost REAL DEFAULT 0,
      free_above REAL DEFAULT 0,
      delivery_days TEXT DEFAULT '2-5',
      active INTEGER DEFAULT 1
    );

    -- Coupons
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

    -- Analytics events
    CREATE TABLE IF NOT EXISTS analytics (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      event TEXT,
      product_id INTEGER,
      value REAL DEFAULT 0,
      date TEXT DEFAULT (date('now')),
      created_at TEXT DEFAULT (datetime('now'))
    );
  `);

  -- Add columns if not exist (safe migration)
  try { db.exec(`ALTER TABLE products ADD COLUMN stock_quantity INTEGER DEFAULT 999`); } catch {}
  try { db.exec(`ALTER TABLE products ADD COLUMN sku TEXT`); } catch {}
  try { db.exec(`ALTER TABLE products ADD COLUMN weight REAL DEFAULT 0`); } catch {}
  try { db.exec(`ALTER TABLE products ADD COLUMN sale_price REAL DEFAULT 0`); } catch {}
  try { db.exec(`ALTER TABLE settings ADD COLUMN IF NOT EXISTS key TEXT`); } catch {}

  db.close();
  console.log('✅ Migration done');
}
MIGRATE

# Fix migrate syntax (bash heredoc issue with try/catch)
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

  const safeAlter = (sql: string) => { try { db.prepare(sql).run(); } catch {} };
  safeAlter(`ALTER TABLE products ADD COLUMN stock_quantity INTEGER DEFAULT 999`);
  safeAlter(`ALTER TABLE products ADD COLUMN sku TEXT DEFAULT ''`);
  safeAlter(`ALTER TABLE products ADD COLUMN weight REAL DEFAULT 0`);
  safeAlter(`ALTER TABLE products ADD COLUMN sale_price REAL DEFAULT 0`);
  safeAlter(`ALTER TABLE orders ADD COLUMN order_number TEXT`);
  safeAlter(`ALTER TABLE orders ADD COLUMN customer_id INTEGER`);
  safeAlter(`ALTER TABLE orders ADD COLUMN customer_email TEXT`);
  safeAlter(`ALTER TABLE orders ADD COLUMN address TEXT`);
  safeAlter(`ALTER TABLE orders ADD COLUMN city TEXT`);
  safeAlter(`ALTER TABLE orders ADD COLUMN subtotal REAL DEFAULT 0`);
  safeAlter(`ALTER TABLE orders ADD COLUMN shipping_cost REAL DEFAULT 0`);
  safeAlter(`ALTER TABLE orders ADD COLUMN discount REAL DEFAULT 0`);
  safeAlter(`ALTER TABLE orders ADD COLUMN payment_method TEXT DEFAULT 'cod'`);
  safeAlter(`ALTER TABLE orders ADD COLUMN payment_status TEXT DEFAULT 'pending'`);
  safeAlter(`ALTER TABLE orders ADD COLUMN shipping_company TEXT`);
  safeAlter(`ALTER TABLE orders ADD COLUMN tracking_number TEXT`);
  safeAlter(`ALTER TABLE orders ADD COLUMN notes TEXT`);
  safeAlter(`ALTER TABLE orders ADD COLUMN updated_at TEXT`);

  db.close();
  console.log('✅ Migration done');
}
MIGRATE

# ============================================================
# 2. SEED SHIPPING COMPANIES + COUPONS
# ============================================================
cat >> $SERVER/db/seed.ts << 'SEEDEXTRA'

// Shipping Companies
try {
  const insShip = db.prepare(`INSERT OR IGNORE INTO shipping_companies (name_ar,name_en,logo,cost,free_above,delivery_days,active) VALUES (?,?,?,?,?,?,1)`);
  [
    ['أرامكس', 'Aramex', '🟠', 30, 300, '2-3 أيام'],
    ['SMSA', 'SMSA Express', '🔴', 25, 250, '2-4 أيام'],
    ['DHL', 'DHL Express', '🟡', 45, 500, '1-2 أيام'],
    ['سبل', 'Sabeel', '🟢', 20, 200, '3-5 أيام'],
    ['توصيل خاص', 'Private Delivery', '🏍️', 15, 150, 'نفس اليوم'],
  ].forEach(s => insShip.run(...s));
} catch {}

// Coupons
try {
  const insCoupon = db.prepare(`INSERT OR IGNORE INTO coupons (code,type,value,min_order,active) VALUES (?,?,?,?,1)`);
  insCoupon.run('WELCOME10', 'percent', 10, 50);
  insCoupon.run('SAVE20', 'fixed', 20, 100);
  insCoupon.run('VIP15', 'percent', 15, 200);
} catch {}
SEEDEXTRA

# ============================================================
# 3. SERVER INDEX — run migration on start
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

initDb();
migrate();

const app = express();
const PORT = process.env.PORT || 3001;

app.use(cors({ origin: ['http://localhost:5173','http://localhost:5174','https://fixsa.store','https://www.fixsa.store'], credentials: true }));
app.use(express.json({ limit: '20mb' }));
app.use('/uploads', express.static(path.join(__dirname, '../uploads')));

app.use('/api', publicRoutes);
app.use('/api/admin', adminRoutes);

app.get('/health', (_, res) => res.json({ status: 'ok', message: 'حلويات الأصيل API ✓' }));

app.listen(PORT, () => console.log(`🚀 Server: http://localhost:${PORT}`));
SINDEX

# ============================================================
# 4. PUBLIC ROUTES — Checkout, Coupons, Shipping
# ============================================================
cat > $SERVER/routes/public.ts << 'PUBLICROUTES'
import { Router } from 'express';
import { getDb } from '../db/setup';

const router = Router();

// Products
router.get('/products', (req, res) => {
  const db = getDb();
  const { category, search, sort, page = '1', limit = '12' } = req.query as any;
  let q = `SELECT p.*, c.name_ar as category_name FROM products p LEFT JOIN categories c ON p.category_id=c.id WHERE 1=1`;
  const params: any[] = [];
  if (category) { q += ` AND p.category_id=?`; params.push(category); }
  if (search)   { q += ` AND (p.name_ar LIKE ? OR p.name_en LIKE ?)`; params.push(`%${search}%`,`%${search}%`); }
  const sortMap: any = { newest:'p.created_at DESC', cheapest:'p.price ASC', expensive:'p.price DESC', featured:'p.featured DESC,p.created_at DESC', bestselling:'p.id DESC' };
  q += ` ORDER BY ${sortMap[sort]||'p.created_at DESC'}`;
  const countQ = q.replace('SELECT p.*, c.name_ar as category_name','SELECT COUNT(*) as c');
  const countRow = db.prepare(countQ).get(...params) as any;
  const total = countRow?.c || 0;
  const offset = (parseInt(page)-1)*parseInt(limit);
  q += ` LIMIT ? OFFSET ?`;
  const products = db.prepare(q).all(...params, parseInt(limit), offset);
  db.close();
  res.json({ products, total, page: parseInt(page), limit: parseInt(limit) });
});

router.get('/products/:id', (req, res) => {
  const db = getDb();
  const product = db.prepare(`SELECT p.*,c.name_ar as category_name FROM products p LEFT JOIN categories c ON p.category_id=c.id WHERE p.id=?`).get(req.params.id);
  if (!product) { db.close(); return res.status(404).json({ error: 'المنتج غير موجود' }); }
  const related = db.prepare(`SELECT * FROM products WHERE category_id=(SELECT category_id FROM products WHERE id=?) AND id!=? LIMIT 4`).all(req.params.id,req.params.id);
  // Track view
  try { db.prepare(`INSERT INTO analytics (event,product_id) VALUES ('view',?)`).run(req.params.id); } catch {}
  db.close();
  res.json({ product, related });
});

router.get('/categories', (req, res) => {
  const db = getDb();
  const categories = db.prepare(`SELECT c.*, COUNT(p.id) as product_count FROM categories c LEFT JOIN products p ON p.category_id=c.id GROUP BY c.id ORDER BY c.sort_order`).all();
  db.close();
  res.json(categories);
});

router.get('/banners', (req, res) => {
  const db = getDb();
  const banners = db.prepare(`SELECT * FROM banners WHERE active=1 ORDER BY sort_order`).all();
  db.close();
  res.json(banners);
});

router.get('/settings/public', (req, res) => {
  const db = getDb();
  const rows = db.prepare(`SELECT * FROM settings`).all() as any[];
  const settings: any = {};
  rows.forEach(r => { settings[r.key] = r.value; });
  db.close();
  res.json(settings);
});

router.get('/shipping', (req, res) => {
  const db = getDb();
  const companies = db.prepare(`SELECT * FROM shipping_companies WHERE active=1 ORDER BY cost ASC`).all();
  db.close();
  res.json(companies);
});

// Validate coupon
router.post('/coupons/validate', (req, res) => {
  const { code, subtotal } = req.body;
  const db = getDb();
  const coupon = db.prepare(`SELECT * FROM coupons WHERE code=? AND active=1`).get(code) as any;
  if (!coupon) { db.close(); return res.status(404).json({ error: 'كود الخصم غير صالح' }); }
  if (coupon.expires_at && new Date(coupon.expires_at) < new Date()) { db.close(); return res.status(400).json({ error: 'انتهت صلاحية الكوبون' }); }
  if (coupon.max_uses > 0 && coupon.used_count >= coupon.max_uses) { db.close(); return res.status(400).json({ error: 'تم استخدام الحد الأقصى لهذا الكوبون' }); }
  if (subtotal < coupon.min_order) { db.close(); return res.status(400).json({ error: `الحد الأدنى للطلب ${coupon.min_order} ﷼` }); }
  const discount = coupon.type === 'percent' ? (subtotal * coupon.value / 100) : coupon.value;
  db.close();
  res.json({ valid: true, coupon, discount: Math.min(discount, subtotal) });
});

// Place order (full checkout)
router.post('/orders', (req, res) => {
  const { customer_name, customer_phone, customer_email, address, city, items_json, subtotal, shipping_cost, discount, total, payment_method, shipping_company, notes, coupon_code } = req.body;
  const db = getDb();
  
  const orderNumber = `ORD-${Date.now()}-${Math.floor(Math.random()*1000)}`;
  
  // Find or create customer
  let customerId = null;
  try {
    let customer = db.prepare(`SELECT id FROM customers WHERE phone=?`).get(customer_phone) as any;
    if (!customer) {
      const r = db.prepare(`INSERT INTO customers (name,phone,email,address,city) VALUES (?,?,?,?,?)`).run(customer_name,customer_phone,customer_email||'',address||'',city||'');
      customerId = r.lastInsertRowid;
    } else {
      customerId = customer.id;
      db.prepare(`UPDATE customers SET total_orders=total_orders+1, total_spent=total_spent+? WHERE id=?`).run(total, customerId);
    }
  } catch {}

  // Reduce stock
  try {
    const items = JSON.parse(items_json || '[]');
    items.forEach((item: any) => {
      db.prepare(`UPDATE products SET stock_quantity=MAX(0,stock_quantity-?) WHERE id=?`).run(item.qty, item.id);
    });
  } catch {}

  // Update coupon usage
  if (coupon_code) {
    try { db.prepare(`UPDATE coupons SET used_count=used_count+1 WHERE code=?`).run(coupon_code); } catch {}
  }

  // Track analytics
  try {
    db.prepare(`INSERT INTO analytics (event,value) VALUES ('order',?)`).run(total);
  } catch {}

  const result = db.prepare(`
    INSERT INTO orders (order_number,customer_id,customer_name,customer_phone,customer_email,address,city,items_json,subtotal,shipping_cost,discount,total,payment_method,shipping_company,notes,status,payment_status)
    VALUES (?,?,?,?,?,?,?,?,?,?,?,?,'cod','','','جديد','pending')
  `).run(orderNumber,customerId,customer_name,customer_phone,customer_email||'',address||'',city||'',items_json,subtotal||total,shipping_cost||0,discount||0,total);

  db.close();
  res.json({ success: true, orderId: result.lastInsertRowid, orderNumber });
});

// Messages
router.post('/messages', (req, res) => {
  const { name, phone, message } = req.body;
  if (!name || !message) return res.status(400).json({ error: 'الاسم والرسالة مطلوبان' });
  const db = getDb();
  db.prepare(`INSERT INTO messages (name,phone,message) VALUES (?,?,?)`).run(name,phone,message);
  db.close();
  res.json({ success: true });
});

export default router;
PUBLICROUTES

# ============================================================
# 5. ADMIN ROUTES — Full
# ============================================================
cat > $SERVER/routes/admin.ts << 'ADMINROUTES'
import { Router } from 'express';
import bcrypt from 'bcryptjs';
import jwt from 'jsonwebtoken';
import multer from 'multer';
import path from 'path';
import { getDb } from '../db/setup';
import { authMiddleware } from '../middleware/auth';

const router = Router();
const storage = multer.diskStorage({
  destination: path.join(__dirname,'../../uploads'),
  filename: (_,file,cb) => cb(null,`${Date.now()}-${file.originalname.replace(/[^a-z0-9.]/gi,'-')}`)
});
const upload = multer({ storage, limits: { fileSize: 15*1024*1024 } });

// Login
router.post('/login', (req, res) => {
  const { username, password } = req.body;
  const db = getDb();
  const admin = db.prepare(`SELECT * FROM admins WHERE username=?`).get(username) as any;
  db.close();
  if (!admin || !bcrypt.compareSync(password, admin.password_hash))
    return res.status(401).json({ error: 'بيانات الدخول غير صحيحة' });
  const token = jwt.sign({ id: admin.id, username: admin.username }, process.env.JWT_SECRET||'secret', { expiresIn: '30d' });
  res.json({ token, username: admin.username });
});

router.use(authMiddleware);

// Change password
router.post('/change-password', (req: any, res) => {
  const { current, newPass } = req.body;
  const db = getDb();
  const admin = db.prepare(`SELECT * FROM admins WHERE id=?`).get(req.admin.id) as any;
  if (!admin || !bcrypt.compareSync(current, admin.password_hash)) { db.close(); return res.status(400).json({ error: 'كلمة المرور الحالية غير صحيحة' }); }
  db.prepare(`UPDATE admins SET password_hash=? WHERE id=?`).run(bcrypt.hashSync(newPass,10), req.admin.id);
  db.close();
  res.json({ success: true });
});

// Stats
router.get('/stats', (req, res) => {
  const db = getDb();
  const productsCount   = (db.prepare(`SELECT COUNT(*) as c FROM products`).get() as any).c;
  const ordersCount     = (db.prepare(`SELECT COUNT(*) as c FROM orders`).get() as any).c;
  const messagesCount   = (db.prepare(`SELECT COUNT(*) as c FROM messages WHERE read=0`).get() as any).c;
  const customersCount  = (db.prepare(`SELECT COUNT(*) as c FROM customers`).get() as any).c;
  const outOfStock      = (db.prepare(`SELECT COUNT(*) as c FROM products WHERE in_stock=0`).get() as any).c;
  const todaySales      = (db.prepare(`SELECT COALESCE(SUM(total),0) as s FROM orders WHERE date(created_at)=date('now')`).get() as any).s;
  const totalRevenue    = (db.prepare(`SELECT COALESCE(SUM(total),0) as s FROM orders WHERE status='مكتمل'`).get() as any).s;
  const newOrders       = (db.prepare(`SELECT COUNT(*) as c FROM orders WHERE status='جديد'`).get() as any).c;
  const recentOrders    = db.prepare(`SELECT * FROM orders ORDER BY created_at DESC LIMIT 8`).all();
  const topProducts     = db.prepare(`SELECT p.name_ar, COUNT(p.id) as sales FROM products p ORDER BY p.featured DESC LIMIT 5`).all();
  const weeklySales     = db.prepare(`SELECT date(created_at) as day, SUM(total) as total, COUNT(*) as count FROM orders WHERE created_at >= date('now','-7 days') GROUP BY date(created_at) ORDER BY day`).all();
  db.close();
  res.json({ productsCount, ordersCount, messagesCount, customersCount, outOfStock, todaySales, totalRevenue, newOrders, recentOrders, topProducts, weeklySales });
});

// Products CRUD
router.get('/products', (req, res) => {
  const db = getDb();
  const products = db.prepare(`SELECT p.*,c.name_ar as category_name FROM products p LEFT JOIN categories c ON p.category_id=c.id ORDER BY p.created_at DESC`).all();
  db.close(); res.json(products);
});
router.post('/products', (req, res) => {
  const { name_ar,name_en,description_ar,price,sale_price,category_id,image_path,badge,in_stock,featured,stock_quantity,sku,weight } = req.body;
  const db = getDb();
  const r = db.prepare(`INSERT INTO products (name_ar,name_en,description_ar,price,sale_price,category_id,image_path,badge,in_stock,featured,stock_quantity,sku,weight) VALUES (?,?,?,?,?,?,?,?,?,?,?,?,?)`).run(name_ar,name_en,description_ar,price,sale_price||0,category_id,image_path,badge,in_stock?1:0,featured?1:0,stock_quantity||999,sku||'',weight||0);
  db.close(); res.json({ id: r.lastInsertRowid });
});
router.put('/products/:id', (req, res) => {
  const { name_ar,name_en,description_ar,price,sale_price,category_id,image_path,badge,in_stock,featured,stock_quantity,sku,weight } = req.body;
  const db = getDb();
  db.prepare(`UPDATE products SET name_ar=?,name_en=?,description_ar=?,price=?,sale_price=?,category_id=?,image_path=?,badge=?,in_stock=?,featured=?,stock_quantity=?,sku=?,weight=? WHERE id=?`).run(name_ar,name_en,description_ar,price,sale_price||0,category_id,image_path,badge,in_stock?1:0,featured?1:0,stock_quantity||999,sku||'',weight||0,req.params.id);
  db.close(); res.json({ success: true });
});
router.delete('/products/:id', (req, res) => {
  const db = getDb();
  db.prepare(`DELETE FROM products WHERE id=?`).run(req.params.id);
  db.close(); res.json({ success: true });
});

// Categories
router.get('/categories', (req, res) => {
  const db = getDb();
  res.json(db.prepare(`SELECT * FROM categories ORDER BY sort_order`).all());
  db.close();
});
router.post('/categories', (req, res) => {
  const { name_ar,name_en,icon,sort_order } = req.body;
  const db = getDb();
  const r = db.prepare(`INSERT INTO categories (name_ar,name_en,icon,sort_order) VALUES (?,?,?,?)`).run(name_ar,name_en,icon,sort_order||0);
  db.close(); res.json({ id: r.lastInsertRowid });
});
router.put('/categories/:id', (req, res) => {
  const { name_ar,name_en,icon,sort_order } = req.body;
  const db = getDb();
  db.prepare(`UPDATE categories SET name_ar=?,name_en=?,icon=?,sort_order=? WHERE id=?`).run(name_ar,name_en,icon,sort_order,req.params.id);
  db.close(); res.json({ success: true });
});
router.delete('/categories/:id', (req, res) => {
  const db = getDb();
  db.prepare(`DELETE FROM categories WHERE id=?`).run(req.params.id);
  db.close(); res.json({ success: true });
});

// Banners
router.get('/banners', (req, res) => {
  const db = getDb();
  res.json(db.prepare(`SELECT * FROM banners ORDER BY sort_order`).all());
  db.close();
});
router.post('/banners', (req, res) => {
  const { title_ar,subtitle_ar,image_path,link,text_position,sort_order,active } = req.body;
  const db = getDb();
  const r = db.prepare(`INSERT INTO banners (title_ar,subtitle_ar,image_path,link,text_position,sort_order,active) VALUES (?,?,?,?,?,?,?)`).run(title_ar,subtitle_ar,image_path,link||'/products',text_position||'start',sort_order||0,active?1:0);
  db.close(); res.json({ id: r.lastInsertRowid });
});
router.put('/banners/:id', (req, res) => {
  const { title_ar,subtitle_ar,image_path,link,text_position,sort_order,active } = req.body;
  const db = getDb();
  db.prepare(`UPDATE banners SET title_ar=?,subtitle_ar=?,image_path=?,link=?,text_position=?,sort_order=?,active=? WHERE id=?`).run(title_ar,subtitle_ar,image_path,link,text_position,sort_order,active?1:0,req.params.id);
  db.close(); res.json({ success: true });
});
router.delete('/banners/:id', (req, res) => {
  const db = getDb();
  db.prepare(`DELETE FROM banners WHERE id=?`).run(req.params.id);
  db.close(); res.json({ success: true });
});

// Orders
router.get('/orders', (req, res) => {
  const db = getDb();
  const { status, page='1', limit='20' } = req.query as any;
  let q = `SELECT * FROM orders WHERE 1=1`;
  const params: any[] = [];
  if (status && status !== 'all') { q += ` AND status=?`; params.push(status); }
  q += ` ORDER BY created_at DESC LIMIT ? OFFSET ?`;
  const total = (db.prepare(q.replace('SELECT *','SELECT COUNT(*) as c').split('LIMIT')[0]).get(...params) as any)?.c || 0;
  const orders = db.prepare(q).all(...params, parseInt(limit), (parseInt(page)-1)*parseInt(limit));
  db.close(); res.json({ orders, total });
});
router.get('/orders/:id', (req, res) => {
  const db = getDb();
  const order = db.prepare(`SELECT * FROM orders WHERE id=?`).get(req.params.id);
  db.close(); res.json(order);
});
router.patch('/orders/:id', (req, res) => {
  const { status, payment_status, tracking_number, notes } = req.body;
  const db = getDb();
  db.prepare(`UPDATE orders SET status=COALESCE(?,status), payment_status=COALESCE(?,payment_status), tracking_number=COALESCE(?,tracking_number), notes=COALESCE(?,notes), updated_at=datetime('now') WHERE id=?`).run(status,payment_status,tracking_number,notes,req.params.id);
  // Track completion
  if (status === 'مكتمل') {
    const order = db.prepare(`SELECT * FROM orders WHERE id=?`).get(req.params.id) as any;
    if (order?.customer_id) db.prepare(`UPDATE customers SET total_orders=total_orders+1,total_spent=total_spent+? WHERE id=?`).run(order.total, order.customer_id);
    try { db.prepare(`INSERT INTO analytics (event,value) VALUES ('completed_order',?)`).run(order?.total||0); } catch {}
  }
  db.close(); res.json({ success: true });
});

// Customers
router.get('/customers', (req, res) => {
  const db = getDb();
  const customers = db.prepare(`SELECT * FROM customers ORDER BY total_spent DESC`).all();
  db.close(); res.json(customers);
});

// Shipping Companies
router.get('/shipping', (req, res) => {
  const db = getDb();
  res.json(db.prepare(`SELECT * FROM shipping_companies ORDER BY cost ASC`).all());
  db.close();
});
router.post('/shipping', (req, res) => {
  const { name_ar,name_en,logo,cost,free_above,delivery_days,active } = req.body;
  const db = getDb();
  const r = db.prepare(`INSERT INTO shipping_companies (name_ar,name_en,logo,cost,free_above,delivery_days,active) VALUES (?,?,?,?,?,?,?)`).run(name_ar,name_en,logo,cost,free_above,delivery_days,active?1:0);
  db.close(); res.json({ id: r.lastInsertRowid });
});
router.put('/shipping/:id', (req, res) => {
  const { name_ar,name_en,logo,cost,free_above,delivery_days,active } = req.body;
  const db = getDb();
  db.prepare(`UPDATE shipping_companies SET name_ar=?,name_en=?,logo=?,cost=?,free_above=?,delivery_days=?,active=? WHERE id=?`).run(name_ar,name_en,logo,cost,free_above,delivery_days,active?1:0,req.params.id);
  db.close(); res.json({ success: true });
});
router.delete('/shipping/:id', (req, res) => {
  const db = getDb();
  db.prepare(`DELETE FROM shipping_companies WHERE id=?`).run(req.params.id);
  db.close(); res.json({ success: true });
});

// Coupons
router.get('/coupons', (req, res) => {
  const db = getDb();
  res.json(db.prepare(`SELECT * FROM coupons ORDER BY created_at DESC`).all());
  db.close();
});
router.post('/coupons', (req, res) => {
  const { code,type,value,min_order,max_uses,expires_at,active } = req.body;
  const db = getDb();
  const r = db.prepare(`INSERT INTO coupons (code,type,value,min_order,max_uses,expires_at,active) VALUES (?,?,?,?,?,?,?)`).run(code.toUpperCase(),type,value,min_order||0,max_uses||0,expires_at||null,active?1:0);
  db.close(); res.json({ id: r.lastInsertRowid });
});
router.put('/coupons/:id', (req, res) => {
  const { code,type,value,min_order,max_uses,expires_at,active } = req.body;
  const db = getDb();
  db.prepare(`UPDATE coupons SET code=?,type=?,value=?,min_order=?,max_uses=?,expires_at=?,active=? WHERE id=?`).run(code,type,value,min_order,max_uses,expires_at,active?1:0,req.params.id);
  db.close(); res.json({ success: true });
});
router.delete('/coupons/:id', (req, res) => {
  const db = getDb();
  db.prepare(`DELETE FROM coupons WHERE id=?`).run(req.params.id);
  db.close(); res.json({ success: true });
});

// Settings
router.get('/settings', (req, res) => {
  const db = getDb();
  const rows = db.prepare(`SELECT * FROM settings`).all() as any[];
  const s: any = {};
  rows.forEach(r => { s[r.key] = r.value; });
  db.close(); res.json(s);
});
router.put('/settings', (req, res) => {
  const db = getDb();
  const ins = db.prepare(`INSERT OR REPLACE INTO settings (key,value) VALUES (?,?)`);
  Object.entries(req.body).forEach(([k,v]) => ins.run(k,String(v)));
  db.close(); res.json({ success: true });
});

// Messages
router.get('/messages', (req, res) => {
  const db = getDb();
  res.json(db.prepare(`SELECT * FROM messages ORDER BY created_at DESC`).all());
  db.close();
});
router.patch('/messages/:id', (req, res) => {
  const db = getDb();
  db.prepare(`UPDATE messages SET read=1 WHERE id=?`).run(req.params.id);
  db.close(); res.json({ success: true });
});
router.delete('/messages/:id', (req, res) => {
  const db = getDb();
  db.prepare(`DELETE FROM messages WHERE id=?`).run(req.params.id);
  db.close(); res.json({ success: true });
});

// Analytics / Reports
router.get('/reports', (req, res) => {
  const db = getDb();
  const totalRevenue    = (db.prepare(`SELECT COALESCE(SUM(total),0) as v FROM orders WHERE status='مكتمل'`).get() as any).v;
  const totalOrders     = (db.prepare(`SELECT COUNT(*) as v FROM orders`).get() as any).v;
  const avgOrder        = totalOrders > 0 ? totalRevenue / totalOrders : 0;
  const totalCustomers  = (db.prepare(`SELECT COUNT(*) as v FROM customers`).get() as any).v;
  const weeklySales     = db.prepare(`SELECT date(created_at) as day, COALESCE(SUM(total),0) as revenue, COUNT(*) as orders FROM orders WHERE created_at >= date('now','-30 days') GROUP BY date(created_at) ORDER BY day`).all();
  const topProducts     = db.prepare(`SELECT p.name_ar, p.price, COUNT(*) as views FROM analytics a LEFT JOIN products p ON a.product_id=p.id WHERE a.event='view' AND p.id IS NOT NULL GROUP BY a.product_id ORDER BY views DESC LIMIT 10`).all();
  const ordersByStatus  = db.prepare(`SELECT status, COUNT(*) as count FROM orders GROUP BY status`).all();
  const paymentMethods  = db.prepare(`SELECT payment_method, COUNT(*) as count, SUM(total) as revenue FROM orders GROUP BY payment_method`).all();
  const monthlySales    = db.prepare(`SELECT strftime('%Y-%m',created_at) as month, SUM(total) as revenue, COUNT(*) as orders FROM orders GROUP BY month ORDER BY month DESC LIMIT 12`).all();
  db.close();
  res.json({ totalRevenue, totalOrders, avgOrder, totalCustomers, weeklySales, topProducts, ordersByStatus, paymentMethods, monthlySales });
});

// Upload
router.post('/upload', upload.single('image'), (req, res) => {
  if (!req.file) return res.status(400).json({ error: 'لم يتم رفع صورة' });
  res.json({ path: `/uploads/${req.file.filename}`, url: `/uploads/${req.file.filename}` });
});

export default router;
ADMINROUTES

# ============================================================
# 6. CHECKOUT PAGE — Full
# ============================================================
cat > $CLIENT/pages/Checkout.tsx << 'CHECKOUT'
import { useState, useEffect } from 'react';
import { useNavigate } from 'react-router-dom';
import { motion } from 'framer-motion';
import { ShoppingCart, Truck, CreditCard, Tag, CheckCircle, ChevronLeft } from 'lucide-react';
import { useCartStore } from '../store/cartStore';
import toast from 'react-hot-toast';
import api from '../lib/api';

const PAYMENT_METHODS = [
  { id: 'cod',      icon: '💵', label: 'الدفع عند الاستلام' },
  { id: 'transfer', icon: '🏦', label: 'تحويل بنكي' },
  { id: 'card',     icon: '💳', label: 'بطاقة ائتمانية' },
  { id: 'applepay', icon: '🍎', label: 'Apple Pay' },
];

export default function Checkout() {
  const { items, total, clearCart } = useCartStore();
  const navigate = useNavigate();
  const [step, setStep] = useState(1); // 1=info, 2=shipping, 3=payment, 4=done
  const [form, setForm] = useState({ name:'',phone:'',email:'',address:'',city:'' });
  const [shipping, setShipping] = useState<any[]>([]);
  const [selectedShipping, setSelectedShipping] = useState<any>(null);
  const [paymentMethod, setPaymentMethod] = useState('cod');
  const [couponCode, setCouponCode] = useState('');
  const [discount, setDiscount] = useState(0);
  const [couponLoading, setCouponLoading] = useState(false);
  const [placing, setPlacing] = useState(false);
  const [orderResult, setOrderResult] = useState<any>(null);

  const subtotal = total();
  const shippingCost = selectedShipping ? (subtotal >= selectedShipping.free_above ? 0 : selectedShipping.cost) : 0;
  const grandTotal = subtotal + shippingCost - discount;

  useEffect(() => {
    api.get('/shipping').then(r => { setShipping(r.data); if(r.data[0]) setSelectedShipping(r.data[0]); });
    if (items.length === 0 && step !== 4) navigate('/cart');
  }, []);

  const validateCoupon = async () => {
    if (!couponCode) return;
    setCouponLoading(true);
    try {
      const r = await api.post('/coupons/validate', { code: couponCode, subtotal });
      setDiscount(r.data.discount);
      toast.success(`✓ خصم ${r.data.discount} ﷼ تم تطبيقه`, { className: 'liquid-toast' });
    } catch (e: any) {
      toast.error(e.response?.data?.error || 'كود غير صالح', { className: 'liquid-toast' });
    }
    setCouponLoading(false);
  };

  const placeOrder = async () => {
    setPlacing(true);
    try {
      const r = await api.post('/orders', {
        customer_name: form.name,
        customer_phone: form.phone,
        customer_email: form.email,
        address: form.address,
        city: form.city,
        items_json: JSON.stringify(items),
        subtotal,
        shipping_cost: shippingCost,
        discount,
        total: grandTotal,
        payment_method: paymentMethod,
        shipping_company: selectedShipping?.name_ar,
        coupon_code: couponCode,
      });
      setOrderResult(r.data);
      clearCart();
      setStep(4);
      // WhatsApp notification
      const settings = await api.get('/settings/public');
      const wa = settings.data.whatsapp;
      if (wa) {
        const itemsText = items.map(i => `• ${i.name_ar} x${i.qty} = ${i.price*i.qty} ﷼`).join('\n');
        const msg = `🛍️ طلب جديد #${r.data.orderNumber}\n\nالعميل: ${form.name}\nالهاتف: ${form.phone}\nالمدينة: ${form.city}\n\n${itemsText}\n\n💰 الإجمالي: ${grandTotal.toFixed(2)} ﷼\n🚚 الشحن: ${selectedShipping?.name_ar}\n💳 الدفع: ${PAYMENT_METHODS.find(p=>p.id===paymentMethod)?.label}`;
        window.open(`https://wa.me/${wa}?text=${encodeURIComponent(msg)}`, '_blank');
      }
    } catch {
      toast.error('حدث خطأ، يرجى المحاولة مجدداً', { className: 'liquid-toast' });
    }
    setPlacing(false);
  };

  if (step === 4 && orderResult) return (
    <div className="min-h-screen flex items-center justify-center p-6 pt-24">
      <motion.div className="glass-card p-10 max-w-md w-full text-center"
        initial={{ scale:0.8, opacity:0 }} animate={{ scale:1, opacity:1 }}>
        <CheckCircle className="w-20 h-20 mx-auto mb-6 text-green-400" />
        <h1 className="display text-3xl font-bold mb-3">تم الطلب بنجاح! 🎉</h1>
        <p className="text-muted mb-2">رقم طلبك: <span className="font-bold text-accent">{orderResult.orderNumber}</span></p>
        <p className="text-muted text-sm mb-8">سنتواصل معك قريباً لتأكيد الطلب وترتيب التوصيل</p>
        <div className="glass-sm p-4 mb-6 text-right">
          <div className="flex justify-between text-sm mb-2"><span className="text-muted">طريقة الدفع</span><span>{PAYMENT_METHODS.find(p=>p.id===paymentMethod)?.label}</span></div>
          <div className="flex justify-between text-sm mb-2"><span className="text-muted">شركة الشحن</span><span>{selectedShipping?.name_ar}</span></div>
          <div className="flex justify-between font-bold text-lg mt-3 pt-3 border-t" style={{borderColor:'var(--border-soft)'}}><span>الإجمالي</span><span className="text-accent">{grandTotal.toFixed(2)} ﷼</span></div>
        </div>
        <button onClick={() => navigate('/')} className="accent-btn w-full justify-center">العودة للمتجر</button>
      </motion.div>
    </div>
  );

  return (
    <div className="min-h-screen pt-20 pb-16 px-4">
      <div className="container max-w-5xl mx-auto">
        {/* Steps */}
        <div className="flex items-center justify-center gap-2 mb-10">
          {[{n:1,l:'بياناتك'},{n:2,l:'الشحن'},{n:3,l:'الدفع'}].map((s,i) => (
            <div key={s.n} className="flex items-center gap-2">
              <div className="flex flex-col items-center">
                <div className={`w-10 h-10 rounded-full flex items-center justify-center font-bold text-sm transition-all ${step>=s.n ? 'text-white' : 'text-muted glass-sm'}`}
                  style={step>=s.n ? {background:'var(--accent)'} : {}}>
                  {step>s.n ? '✓' : s.n}
                </div>
                <span className="text-xs mt-1 hidden sm:block" style={{color: step>=s.n ? 'var(--accent)' : 'var(--text-dim)'}}>{s.l}</span>
              </div>
              {i < 2 && <div className="w-16 h-0.5 mb-4" style={{background: step>s.n ? 'var(--accent)' : 'var(--border-soft)'}} />}
            </div>
          ))}
        </div>

        <div className="grid grid-cols-1 lg:grid-cols-3 gap-6">
          {/* Main form */}
          <div className="lg:col-span-2">
            {/* Step 1: Customer Info */}
            {step === 1 && (
              <motion.div className="glass-card p-6" initial={{opacity:0,x:20}} animate={{opacity:1,x:0}}>
                <h2 className="display text-xl font-bold mb-5 flex items-center gap-2">
                  <ShoppingCart className="w-5 h-5 text-accent"/> بياناتك الشخصية
                </h2>
                <div className="grid grid-cols-1 sm:grid-cols-2 gap-4">
                  <div>
                    <label className="block text-xs text-muted mb-1.5">الاسم الكامل *</label>
                    <input placeholder="محمد أحمد" value={form.name} onChange={e=>setForm({...form,name:e.target.value})} />
                  </div>
                  <div>
                    <label className="block text-xs text-muted mb-1.5">رقم الجوال *</label>
                    <input placeholder="05xxxxxxxx" value={form.phone} onChange={e=>setForm({...form,phone:e.target.value})} />
                  </div>
                  <div className="sm:col-span-2">
                    <label className="block text-xs text-muted mb-1.5">البريد الإلكتروني</label>
                    <input type="email" placeholder="example@email.com" value={form.email} onChange={e=>setForm({...form,email:e.target.value})} />
                  </div>
                  <div className="sm:col-span-2">
                    <label className="block text-xs text-muted mb-1.5">المدينة *</label>
                    <select value={form.city} onChange={e=>setForm({...form,city:e.target.value})}>
                      <option value="">اختر المدينة</option>
                      {['الرياض','جدة','مكة المكرمة','المدينة المنورة','الدمام','الخبر','الأحساء','تبوك','أبها','القصيم'].map(c=><option key={c} value={c}>{c}</option>)}
                    </select>
                  </div>
                  <div className="sm:col-span-2">
                    <label className="block text-xs text-muted mb-1.5">العنوان التفصيلي *</label>
                    <textarea rows={2} placeholder="الحي، الشارع، رقم المبنى..." value={form.address} onChange={e=>setForm({...form,address:e.target.value})} />
                  </div>
                </div>
                <button onClick={() => {
                  if (!form.name || !form.phone || !form.city || !form.address) { toast.error('يرجى تعبئة جميع الحقول المطلوبة'); return; }
                  setStep(2);
                }} className="accent-btn mt-5 w-full justify-center">
                  التالي: اختيار الشحن
                </button>
              </motion.div>
            )}

            {/* Step 2: Shipping */}
            {step === 2 && (
              <motion.div className="glass-card p-6" initial={{opacity:0,x:20}} animate={{opacity:1,x:0}}>
                <h2 className="display text-xl font-bold mb-5 flex items-center gap-2">
                  <Truck className="w-5 h-5 text-accent"/> اختر شركة الشحن
                </h2>
                <div className="space-y-3 mb-5">
                  {shipping.map(s => {
                    const free = subtotal >= s.free_above;
                    const cost = free ? 0 : s.cost;
                    return (
                      <div key={s.id} onClick={() => setSelectedShipping(s)}
                        className="glass-sm p-4 cursor-pointer transition-all flex items-center gap-4"
                        style={{border:`2px solid ${selectedShipping?.id===s.id ? 'var(--accent)' : 'transparent'}`, borderRadius:'12px'}}>
                        <span className="text-3xl">{s.logo}</span>
                        <div className="flex-1">
                          <div className="font-bold">{s.name_ar}</div>
                          <div className="text-xs text-muted mt-0.5">⏱ {s.delivery_days}</div>
                          {s.free_above > 0 && <div className="text-xs text-green-400 mt-0.5">شحن مجاني فوق {s.free_above} ﷼</div>}
                        </div>
                        <div className="font-bold text-accent">{free ? '🎁 مجاني' : `${cost} ﷼`}</div>
                        <div className={`w-5 h-5 rounded-full border-2 flex items-center justify-center ${selectedShipping?.id===s.id ? 'border-accent' : 'border-muted'}`}>
                          {selectedShipping?.id===s.id && <div className="w-2.5 h-2.5 rounded-full" style={{background:'var(--accent)'}}/>}
                        </div>
                      </div>
                    );
                  })}
                </div>
                <div className="flex gap-3">
                  <button onClick={() => setStep(1)} className="outline-btn flex-1 justify-center">السابق</button>
                  <button onClick={() => setStep(3)} className="accent-btn flex-1 justify-center">التالي: الدفع</button>
                </div>
              </motion.div>
            )}

            {/* Step 3: Payment */}
            {step === 3 && (
              <motion.div className="glass-card p-6" initial={{opacity:0,x:20}} animate={{opacity:1,x:0}}>
                <h2 className="display text-xl font-bold mb-5 flex items-center gap-2">
                  <CreditCard className="w-5 h-5 text-accent"/> طريقة الدفع
                </h2>
                <div className="grid grid-cols-2 gap-3 mb-6">
                  {PAYMENT_METHODS.map(m => (
                    <div key={m.id} onClick={() => setPaymentMethod(m.id)}
                      className="glass-sm p-4 cursor-pointer text-center transition-all"
                      style={{border:`2px solid ${paymentMethod===m.id ? 'var(--accent)' : 'transparent'}`, borderRadius:'12px'}}>
                      <div className="text-3xl mb-2">{m.icon}</div>
                      <div className="font-bold text-sm">{m.label}</div>
                    </div>
                  ))}
                </div>

                {/* Bank Transfer Info */}
                {paymentMethod === 'transfer' && (
                  <div className="glass-sm p-4 mb-4 rounded-xl">
                    <p className="font-bold mb-2 text-sm">بيانات التحويل البنكي:</p>
                    <p className="text-sm text-muted">البنك: بنك الراجحي</p>
                    <p className="text-sm text-muted">رقم الآيبان: SA0000000000000000000000</p>
                    <p className="text-sm text-muted">اسم المستفيد: حلويات الأصيل</p>
                    <p className="text-xs text-accent mt-2">أرسل إيصال التحويل عبر واتساب بعد إتمام الطلب</p>
                  </div>
                )}

                <div className="flex gap-3">
                  <button onClick={() => setStep(2)} className="outline-btn flex-1 justify-center">السابق</button>
                  <button onClick={placeOrder} disabled={placing} className="accent-btn flex-1 justify-center">
                    {placing ? 'جاري إرسال الطلب...' : '✓ تأكيد وإرسال الطلب'}
                  </button>
                </div>
              </motion.div>
            )}
          </div>

          {/* Order Summary */}
          <div className="space-y-4">
            <div className="glass-card p-5">
              <h3 className="display font-bold mb-4">ملخص الطلب</h3>
              <div className="space-y-3 mb-4 max-h-52 overflow-y-auto">
                {items.map(item => (
                  <div key={item.id} className="flex items-center gap-3">
                    <img src={item.image_path} alt={item.name_ar} className="w-12 h-12 rounded-xl object-cover flex-shrink-0" />
                    <div className="flex-1 min-w-0">
                      <p className="font-medium text-sm line-clamp-1">{item.name_ar}</p>
                      <p className="text-xs text-muted">x{item.qty}</p>
                    </div>
                    <p className="font-bold text-accent text-sm flex-shrink-0">{(item.price*item.qty).toFixed(0)} ﷼</p>
                  </div>
                ))}
              </div>

              {/* Coupon */}
              <div className="flex gap-2 mb-4">
                <input placeholder="كود الخصم" value={couponCode} onChange={e=>setCouponCode(e.target.value.toUpperCase())}
                  className="flex-1 text-sm" style={{borderRadius:'8px'}} />
                <button onClick={validateCoupon} disabled={couponLoading}
                  className="px-3 py-2 rounded-lg text-sm font-bold flex items-center gap-1"
                  style={{background:'var(--accent)',color:'#fff'}}>
                  <Tag className="w-3.5 h-3.5"/>
                  {couponLoading ? '...' : 'تطبيق'}
                </button>
              </div>

              <div className="space-y-2.5 text-sm border-t pt-4" style={{borderColor:'var(--border-soft)'}}>
                <div className="flex justify-between"><span className="text-muted">المجموع الفرعي</span><span>{subtotal.toFixed(2)} ﷼</span></div>
                <div className="flex justify-between"><span className="text-muted">الشحن</span><span>{shippingCost === 0 ? <span className="text-green-400">مجاني</span> : `${shippingCost} ﷼`}</span></div>
                {discount > 0 && <div className="flex justify-between text-green-400"><span>خصم الكوبون</span><span>- {discount.toFixed(2)} ﷼</span></div>}
                <div className="flex justify-between font-bold text-lg pt-2 border-t" style={{borderColor:'var(--border-soft)'}}>
                  <span>الإجمالي</span>
                  <span className="text-accent">{grandTotal.toFixed(2)} ﷼</span>
                </div>
              </div>
            </div>
          </div>
        </div>
      </div>
    </div>
  );
}
CHECKOUT

# ============================================================
# 7. ADMIN REPORTS PAGE
# ============================================================
cat > $CLIENT/pages/admin/AdminReports.tsx << 'REPORTS'
import { useEffect, useState } from 'react';
import { TrendingUp, ShoppingBag, Users, DollarSign, Package, BarChart2 } from 'lucide-react';
import { motion } from 'framer-motion';
import AdminSidebar from './AdminSidebar';
import api from '../../lib/api';

export default function AdminReports() {
  const [data, setData] = useState<any>({});
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    api.get('/admin/reports').then(r => { setData(r.data); setLoading(false); });
  }, []);

  const statusLabel: any = { 'جديد':'جديد','قيد التنفيذ':'قيد التنفيذ','تم الشحن':'تم الشحن','مكتمل':'مكتمل','ملغي':'ملغي' };
  const statusColor: any = { 'جديد':'#00BCD4','قيد التنفيذ':'#FF9800','تم الشحن':'#9C27B0','مكتمل':'#4CAF50','ملغي':'#f44336' };
  const paymentLabel: any = { cod:'عند الاستلام', card:'بطاقة', transfer:'تحويل', applepay:'Apple Pay' };

  const kpis = [
    { label: 'إجمالي الإيرادات', val: `${(data.totalRevenue||0).toFixed(2)} ﷼`, icon: <DollarSign className="w-6 h-6"/>, color: '#10B981' },
    { label: 'إجمالي الطلبات', val: data.totalOrders||0, icon: <ShoppingBag className="w-6 h-6"/>, color: 'var(--accent)' },
    { label: 'متوسط الطلب', val: `${(data.avgOrder||0).toFixed(0)} ﷼`, icon: <TrendingUp className="w-6 h-6"/>, color: '#F59E0B' },
    { label: 'العملاء', val: data.totalCustomers||0, icon: <Users className="w-6 h-6"/>, color: '#E91E63' },
  ];

  return (
    <div className="admin-wrap">
      <AdminSidebar />
      <main className="admin-main">
        <div className="mb-8">
          <h1 className="display text-3xl font-bold mb-1 flex items-center gap-2">
            <BarChart2 className="w-7 h-7 text-accent"/> التقارير والإحصائيات
          </h1>
          <p className="text-muted text-sm">نظرة شاملة على أداء المتجر</p>
        </div>

        {/* KPIs */}
        <div className="grid-4 mb-8">
          {kpis.map((k,i) => (
            <motion.div key={i} className="glass-card p-5" initial={{opacity:0,y:20}} animate={{opacity:1,y:0}} transition={{delay:i*0.08}}>
              <div className="flex items-center justify-between mb-3">
                <div style={{color:k.color}}>{k.icon}</div>
                <div className="display text-2xl font-black" style={{color:k.color}}>{k.val}</div>
              </div>
              <div className="text-muted text-xs">{k.label}</div>
            </motion.div>
          ))}
        </div>

        <div className="grid grid-cols-1 lg:grid-cols-2 gap-6">
          {/* Sales Chart */}
          <div className="glass-card p-6">
            <h2 className="display font-bold mb-4 flex items-center gap-2">
              <TrendingUp className="w-5 h-5 text-accent"/> المبيعات (30 يوم)
            </h2>
            {(data.weeklySales||[]).length === 0 ? (
              <p className="text-muted text-center py-8">لا توجد بيانات بعد</p>
            ) : (
              <div className="space-y-2">
                {(data.weeklySales||[]).slice(-10).map((d:any) => {
                  const max = Math.max(...(data.weeklySales||[]).map((x:any)=>x.revenue), 1);
                  const pct = (d.revenue/max)*100;
                  return (
                    <div key={d.day} className="flex items-center gap-3 text-sm">
                      <span className="text-muted w-24 flex-shrink-0 text-xs">{d.day}</span>
                      <div className="flex-1 glass-sm h-7 rounded-lg overflow-hidden">
                        <div className="h-full rounded-lg flex items-center pr-2 text-xs text-white font-bold transition-all"
                          style={{width:`${Math.max(pct,8)}%`, background:'linear-gradient(90deg,var(--accent-lite),var(--accent))'}}>
                          {d.revenue > 0 && `${d.revenue.toFixed(0)} ﷼`}
                        </div>
                      </div>
                      <span className="text-muted text-xs w-12 text-center">{d.orders} طلب</span>
                    </div>
                  );
                })}
              </div>
            )}
          </div>

          {/* Order Status */}
          <div className="glass-card p-6">
            <h2 className="display font-bold mb-4 flex items-center gap-2">
              <Package className="w-5 h-5 text-accent"/> حالات الطلبات
            </h2>
            <div className="space-y-3">
              {(data.ordersByStatus||[]).map((s:any) => (
                <div key={s.status} className="flex items-center gap-3">
                  <span className="status-pill text-xs px-2 py-1 rounded-full font-bold"
                    style={{background:`${statusColor[s.status]}20`, color:statusColor[s.status], border:`1px solid ${statusColor[s.status]}40`}}>
                    {s.status}
                  </span>
                  <div className="flex-1 glass-sm h-6 rounded-lg overflow-hidden">
                    <div className="h-full rounded-lg"
                      style={{width:`${(s.count/((data.totalOrders||1)))*100}%`, background:statusColor[s.status]+'80'}} />
                  </div>
                  <span className="font-bold text-sm w-8 text-center">{s.count}</span>
                </div>
              ))}
              {(data.ordersByStatus||[]).length === 0 && <p className="text-muted text-center py-6">لا توجد طلبات بعد</p>}
            </div>
          </div>

          {/* Top Products */}
          <div className="glass-card p-6">
            <h2 className="display font-bold mb-4">أكثر المنتجات مشاهدة</h2>
            <div className="space-y-3">
              {(data.topProducts||[]).map((p:any, i:number) => (
                <div key={i} className="flex items-center gap-3 text-sm">
                  <span className="w-6 h-6 rounded-full flex items-center justify-center font-bold text-xs"
                    style={{background:'var(--accent)', color:'#fff'}}>{i+1}</span>
                  <span className="flex-1 font-medium line-clamp-1">{p.name_ar || 'منتج'}</span>
                  <span className="text-muted text-xs">{p.views} مشاهدة</span>
                </div>
              ))}
              {(data.topProducts||[]).length === 0 && <p className="text-muted text-center py-6">لا توجد بيانات</p>}
            </div>
          </div>

          {/* Payment Methods */}
          <div className="glass-card p-6">
            <h2 className="display font-bold mb-4">طرق الدفع</h2>
            <div className="space-y-3">
              {(data.paymentMethods||[]).map((p:any) => (
                <div key={p.payment_method} className="flex items-center justify-between text-sm glass-sm p-3 rounded-xl">
                  <span className="font-medium">{paymentLabel[p.payment_method] || p.payment_method}</span>
                  <div className="text-left">
                    <div className="font-bold text-accent">{(p.revenue||0).toFixed(0)} ﷼</div>
                    <div className="text-muted text-xs">{p.count} طلب</div>
                  </div>
                </div>
              ))}
              {(data.paymentMethods||[]).length === 0 && <p className="text-muted text-center py-6">لا توجد بيانات</p>}
            </div>
          </div>
        </div>
      </main>
    </div>
  );
}
REPORTS

# ============================================================
# 8. ADMIN SHIPPING PAGE
# ============================================================
cat > $CLIENT/pages/admin/AdminShipping.tsx << 'SHIPPING'
import { useEffect, useState } from 'react';
import { Plus, Edit2, Trash2, X, Truck } from 'lucide-react';
import toast from 'react-hot-toast';
import AdminSidebar from './AdminSidebar';
import api from '../../lib/api';

const EMPTY = { name_ar:'', name_en:'', logo:'🚚', cost:25, free_above:200, delivery_days:'2-5 أيام', active:true };

export default function AdminShipping() {
  const [companies, setCompanies] = useState<any[]>([]);
  const [modal, setModal] = useState(false);
  const [form, setForm] = useState<any>(EMPTY);
  const [editing, setEditing] = useState<number|null>(null);

  const load = () => api.get('/admin/shipping').then(r => setCompanies(r.data));
  useEffect(() => { load(); }, []);

  const save = async () => {
    if (!form.name_ar) { toast.error('اسم الشركة مطلوب'); return; }
    if (editing) await api.put(`/admin/shipping/${editing}`, form);
    else await api.post('/admin/shipping', form);
    toast.success('تم الحفظ ✓', {className:'liquid-toast'}); setModal(false); load();
  };

  const del = async (id:number) => {
    if (!confirm('حذف شركة الشحن؟')) return;
    await api.delete(`/admin/shipping/${id}`); toast.success('تم الحذف'); load();
  };

  return (
    <div className="admin-wrap">
      <AdminSidebar />
      <main className="admin-main">
        <div className="flex items-center justify-between mb-8">
          <div>
            <h1 className="display text-3xl font-bold mb-1 flex items-center gap-2"><Truck className="w-7 h-7 text-accent"/>الشحن والتوصيل</h1>
            <p className="text-muted text-sm">إدارة شركات الشحن وأسعار التوصيل</p>
          </div>
          <button onClick={() => { setForm(EMPTY); setEditing(null); setModal(true); }} className="accent-btn">
            <Plus className="w-4 h-4"/> إضافة شركة
          </button>
        </div>

        <div className="grid-3">
          {companies.map(c => (
            <div key={c.id} className="glass-card p-5">
              <div className="flex items-center gap-3 mb-4">
                <span className="text-4xl">{c.logo}</span>
                <div>
                  <h3 className="font-bold">{c.name_ar}</h3>
                  <p className="text-muted text-xs">{c.name_en}</p>
                </div>
                <span className={`mr-auto px-2 py-0.5 rounded-full text-xs font-bold ${c.active ? 'text-green-400 bg-green-400/20' : 'text-red-400 bg-red-400/20'}`}>
                  {c.active ? 'مفعّل' : 'معطّل'}
                </span>
              </div>
              <div className="space-y-2 text-sm mb-4">
                <div className="flex justify-between"><span className="text-muted">تكلفة الشحن</span><span className="font-bold text-accent">{c.cost} ﷼</span></div>
                <div className="flex justify-between"><span className="text-muted">شحن مجاني فوق</span><span className="font-bold">{c.free_above} ﷼</span></div>
                <div className="flex justify-between"><span className="text-muted">مدة التوصيل</span><span>{c.delivery_days}</span></div>
              </div>
              <div className="flex gap-2">
                <button onClick={() => { setForm({...c,active:!!c.active}); setEditing(c.id); setModal(true); }}
                  className="flex-1 py-2 rounded-xl text-sm font-bold bg-blue-500/20 text-blue-400 hover:bg-blue-500/30">تعديل</button>
                <button onClick={() => del(c.id)}
                  className="px-3 py-2 rounded-xl bg-red-500/20 text-red-400 hover:bg-red-500/30"><Trash2 className="w-4 h-4"/></button>
              </div>
            </div>
          ))}
        </div>

        {modal && (
          <div className="modal-overlay" onClick={e => e.target===e.currentTarget && setModal(false)}>
            <div className="modal-box">
              <div className="flex justify-between items-center mb-5">
                <h2 className="display text-xl font-bold">{editing ? 'تعديل' : 'إضافة'} شركة شحن</h2>
                <button onClick={() => setModal(false)} className="p-2 hover:bg-white/10 rounded-lg"><X className="w-4 h-4"/></button>
              </div>
              <div className="space-y-3">
                <div className="grid grid-cols-2 gap-3">
                  <div><label className="block text-xs text-muted mb-1">الاسم بالعربية *</label><input value={form.name_ar} onChange={e=>setForm({...form,name_ar:e.target.value})} placeholder="أرامكس"/></div>
                  <div><label className="block text-xs text-muted mb-1">الاسم بالإنجليزية</label><input value={form.name_en||''} onChange={e=>setForm({...form,name_en:e.target.value})} placeholder="Aramex"/></div>
                </div>
                <div><label className="block text-xs text-muted mb-1">الأيقونة (إيموجي)</label><input value={form.logo} onChange={e=>setForm({...form,logo:e.target.value})} placeholder="🚚"/></div>
                <div className="grid grid-cols-2 gap-3">
                  <div><label className="block text-xs text-muted mb-1">تكلفة الشحن (﷼)</label><input type="number" value={form.cost} onChange={e=>setForm({...form,cost:Number(e.target.value)})}/></div>
                  <div><label className="block text-xs text-muted mb-1">شحن مجاني فوق (﷼)</label><input type="number" value={form.free_above} onChange={e=>setForm({...form,free_above:Number(e.target.value)})}/></div>
                </div>
                <div><label className="block text-xs text-muted mb-1">مدة التوصيل</label><input value={form.delivery_days} onChange={e=>setForm({...form,delivery_days:e.target.value})} placeholder="2-5 أيام"/></div>
                <label className="flex items-center gap-2 cursor-pointer">
                  <input type="checkbox" checked={!!form.active} onChange={e=>setForm({...form,active:e.target.checked})} className="w-auto"/>
                  <span className="text-sm">تفعيل شركة الشحن</span>
                </label>
                <button onClick={save} className="accent-btn w-full justify-center">{editing ? 'حفظ' : 'إضافة'}</button>
              </div>
            </div>
          </div>
        )}
      </main>
    </div>
  );
}
SHIPPING

# ============================================================
# 9. ADMIN COUPONS PAGE
# ============================================================
cat > $CLIENT/pages/admin/AdminCoupons.tsx << 'COUPONS'
import { useEffect, useState } from 'react';
import { Plus, Trash2, X, Tag, Copy } from 'lucide-react';
import toast from 'react-hot-toast';
import AdminSidebar from './AdminSidebar';
import api from '../../lib/api';

const EMPTY = { code:'', type:'percent', value:10, min_order:0, max_uses:0, expires_at:'', active:true };

export default function AdminCoupons() {
  const [coupons, setCoupons] = useState<any[]>([]);
  const [modal, setModal] = useState(false);
  const [form, setForm] = useState<any>(EMPTY);
  const [editing, setEditing] = useState<number|null>(null);

  const load = () => api.get('/admin/coupons').then(r => setCoupons(r.data));
  useEffect(() => { load(); }, []);

  const save = async () => {
    if (!form.code || !form.value) { toast.error('الكود والقيمة مطلوبان'); return; }
    if (editing) await api.put(`/admin/coupons/${editing}`, form);
    else await api.post('/admin/coupons', form);
    toast.success('تم الحفظ ✓', {className:'liquid-toast'}); setModal(false); load();
  };

  const del = async (id:number) => {
    if (!confirm('حذف الكوبون؟')) return;
    await api.delete(`/admin/coupons/${id}`); toast.success('تم الحذف'); load();
  };

  const generate = () => {
    const chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
    const code = Array.from({length:8}, () => chars[Math.floor(Math.random()*chars.length)]).join('');
    setForm({...form, code});
  };

  return (
    <div className="admin-wrap">
      <AdminSidebar />
      <main className="admin-main">
        <div className="flex items-center justify-between mb-8">
          <div>
            <h1 className="display text-3xl font-bold mb-1 flex items-center gap-2"><Tag className="w-7 h-7 text-accent"/>كوبونات الخصم</h1>
            <p className="text-muted text-sm">أنشئ وأدر كوبونات الخصم لعملائك</p>
          </div>
          <button onClick={() => { setForm(EMPTY); setEditing(null); setModal(true); }} className="accent-btn">
            <Plus className="w-4 h-4"/> إضافة كوبون
          </button>
        </div>

        <div className="glass-card overflow-hidden">
          <div className="table-wrap">
            <table className="liquid-table">
              <thead><tr>
                <th>الكود</th><th>النوع</th><th>القيمة</th><th>الحد الأدنى</th><th>الاستخدام</th><th>الانتهاء</th><th>الحالة</th><th>إجراءات</th>
              </tr></thead>
              <tbody>
                {coupons.length===0 && <tr><td colSpan={8} className="text-center text-muted py-10">لا توجد كوبونات</td></tr>}
                {coupons.map(c => (
                  <tr key={c.id}>
                    <td>
                      <div className="flex items-center gap-2">
                        <span className="font-mono font-bold text-accent bg-accent/10 px-2 py-1 rounded-lg text-sm">{c.code}</span>
                        <button onClick={() => { navigator.clipboard.writeText(c.code); toast.success('تم النسخ'); }}
                          className="text-muted hover:text-accent"><Copy className="w-3.5 h-3.5"/></button>
                      </div>
                    </td>
                    <td className="text-muted text-sm">{c.type==='percent' ? 'نسبة مئوية' : 'مبلغ ثابت'}</td>
                    <td className="font-bold text-accent">{c.value}{c.type==='percent' ? '%' : ' ﷼'}</td>
                    <td className="text-muted text-sm">{c.min_order ? `${c.min_order} ﷼` : '—'}</td>
                    <td className="text-sm">{c.used_count} / {c.max_uses || '∞'}</td>
                    <td className="text-muted text-sm">{c.expires_at ? c.expires_at.split('T')[0] : '—'}</td>
                    <td><span className={`text-xs font-bold px-2 py-1 rounded-full ${c.active ? 'text-green-400 bg-green-400/20' : 'text-red-400 bg-red-400/20'}`}>{c.active ? 'فعّال' : 'معطّل'}</span></td>
                    <td>
                      <div className="flex gap-2">
                        <button onClick={() => { setForm({...c,active:!!c.active}); setEditing(c.id); setModal(true); }}
                          className="p-2 rounded-lg bg-blue-500/20 text-blue-400"><Tag className="w-3.5 h-3.5"/></button>
                        <button onClick={() => del(c.id)} className="p-2 rounded-lg bg-red-500/20 text-red-400"><Trash2 className="w-3.5 h-3.5"/></button>
                      </div>
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        </div>

        {modal && (
          <div className="modal-overlay" onClick={e=>e.target===e.currentTarget&&setModal(false)}>
            <div className="modal-box">
              <div className="flex justify-between items-center mb-5">
                <h2 className="display text-xl font-bold">{editing?'تعديل':'إضافة'} كوبون</h2>
                <button onClick={()=>setModal(false)} className="p-2 hover:bg-white/10 rounded-lg"><X className="w-4 h-4"/></button>
              </div>
              <div className="space-y-3">
                <div>
                  <label className="block text-xs text-muted mb-1">كود الخصم *</label>
                  <div className="flex gap-2">
                    <input value={form.code} onChange={e=>setForm({...form,code:e.target.value.toUpperCase()})} placeholder="SAVE10" className="flex-1"/>
                    <button onClick={generate} className="px-3 rounded-xl glass-sm text-sm font-bold hover:border-accent transition-all">توليد</button>
                  </div>
                </div>
                <div className="grid grid-cols-2 gap-3">
                  <div>
                    <label className="block text-xs text-muted mb-1">نوع الخصم</label>
                    <select value={form.type} onChange={e=>setForm({...form,type:e.target.value})}>
                      <option value="percent">نسبة مئوية %</option>
                      <option value="fixed">مبلغ ثابت ﷼</option>
                    </select>
                  </div>
                  <div>
                    <label className="block text-xs text-muted mb-1">قيمة الخصم *</label>
                    <input type="number" value={form.value} onChange={e=>setForm({...form,value:Number(e.target.value)})} placeholder={form.type==='percent'?'10':'20'}/>
                  </div>
                </div>
                <div className="grid grid-cols-2 gap-3">
                  <div>
                    <label className="block text-xs text-muted mb-1">الحد الأدنى للطلب (﷼)</label>
                    <input type="number" value={form.min_order} onChange={e=>setForm({...form,min_order:Number(e.target.value)})}/>
                  </div>
                  <div>
                    <label className="block text-xs text-muted mb-1">الحد الأقصى للاستخدام (0=بلا حد)</label>
                    <input type="number" value={form.max_uses} onChange={e=>setForm({...form,max_uses:Number(e.target.value)})}/>
                  </div>
                </div>
                <div>
                  <label className="block text-xs text-muted mb-1">تاريخ الانتهاء</label>
                  <input type="date" value={form.expires_at||''} onChange={e=>setForm({...form,expires_at:e.target.value})}/>
                </div>
                <label className="flex items-center gap-2 cursor-pointer">
                  <input type="checkbox" checked={!!form.active} onChange={e=>setForm({...form,active:e.target.checked})} className="w-auto"/>
                  <span className="text-sm">تفعيل الكوبون</span>
                </label>
                <button onClick={save} className="accent-btn w-full justify-center">{editing?'حفظ':'إضافة'} الكوبون</button>
              </div>
            </div>
          </div>
        )}
      </main>
    </div>
  );
}
COUPONS

# ============================================================
# 10. ADMIN CUSTOMERS PAGE
# ============================================================
cat > $CLIENT/pages/admin/AdminCustomers.tsx << 'CUSTOMERS'
import { useEffect, useState } from 'react';
import { Users, Phone, ShoppingBag } from 'lucide-react';
import AdminSidebar from './AdminSidebar';
import api from '../../lib/api';

export default function AdminCustomers() {
  const [customers, setCustomers] = useState<any[]>([]);
  const [search, setSearch] = useState('');

  useEffect(() => { api.get('/admin/customers').then(r => setCustomers(r.data)); }, []);

  const filtered = customers.filter(c => c.name?.includes(search) || c.phone?.includes(search));

  return (
    <div className="admin-wrap">
      <AdminSidebar />
      <main className="admin-main">
        <div className="mb-8">
          <h1 className="display text-3xl font-bold mb-1 flex items-center gap-2"><Users className="w-7 h-7 text-accent"/>العملاء</h1>
          <p className="text-muted text-sm">{customers.length} عميل مسجّل</p>
        </div>

        <div className="search-wrap mb-5">
          <svg className="search-icon w-4 h-4" fill="none" viewBox="0 0 24 24" stroke="currentColor"><path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M21 21l-6-6m2-5a7 7 0 11-14 0 7 7 0 0114 0z"/></svg>
          <input placeholder="ابحث بالاسم أو الهاتف..." value={search} onChange={e=>setSearch(e.target.value)} style={{paddingRight:'44px'}}/>
        </div>

        <div className="glass-card overflow-hidden">
          <div className="table-wrap">
            <table className="liquid-table">
              <thead><tr><th>#</th><th>الاسم</th><th>الهاتف</th><th>المدينة</th><th>الطلبات</th><th>إجمالي الإنفاق</th><th>تاريخ التسجيل</th><th>تواصل</th></tr></thead>
              <tbody>
                {filtered.length===0 && <tr><td colSpan={8} className="text-center text-muted py-10">لا يوجد عملاء</td></tr>}
                {filtered.map(c => (
                  <tr key={c.id}>
                    <td className="text-muted text-sm">#{c.id}</td>
                    <td className="font-bold">{c.name}</td>
                    <td className="text-muted text-sm font-mono">{c.phone}</td>
                    <td className="text-muted text-sm">{c.city||'—'}</td>
                    <td><span className="flex items-center gap-1"><ShoppingBag className="w-3.5 h-3.5 text-accent"/>{c.total_orders||0}</span></td>
                    <td className="font-bold text-accent">{(c.total_spent||0).toFixed(0)} ﷼</td>
                    <td className="text-muted text-xs">{c.created_at?.split('T')[0]}</td>
                    <td>
                      {c.phone && (
                        <a href={`https://wa.me/${c.phone}`} target="_blank" rel="noreferrer"
                          className="flex items-center gap-1 px-2 py-1 rounded-lg text-xs font-bold" style={{background:'#25D366',color:'#fff'}}>
                          <Phone className="w-3 h-3"/>واتساب
                        </a>
                      )}
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        </div>
      </main>
    </div>
  );
}
CUSTOMERS

# ============================================================
# 11. UPDATE APP.TSX — Add new routes
# ============================================================
cat > $CLIENT/App.tsx << 'APPTSX'
import { Routes, Route, Navigate } from 'react-router-dom';
import { AnimatePresence } from 'framer-motion';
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

function ProtectedRoute({ children }: { children: React.ReactNode }) {
  return localStorage.getItem('admin_token') ? <>{children}</> : <Navigate to="/admin/login" replace />;
}
const P = ({ children }: { children: React.ReactNode }) => <ProtectedRoute>{children}</ProtectedRoute>;

const Store = ({ children }: { children: React.ReactNode }) => (
  <><Navbar/>{children}<Footer/><WhatsAppButton/></>
);

export default function App() {
  return (
    <AnimatePresence mode="wait">
      <Routes>
        {/* Admin */}
        <Route path="/admin/login"      element={<Login />} />
        <Route path="/admin"            element={<Navigate to="/admin/dashboard" replace />} />
        <Route path="/admin/dashboard"  element={<P><Dashboard /></P>} />
        <Route path="/admin/products"   element={<P><AdminProducts /></P>} />
        <Route path="/admin/categories" element={<P><AdminCategories /></P>} />
        <Route path="/admin/banners"    element={<P><AdminBanners /></P>} />
        <Route path="/admin/orders"     element={<P><AdminOrders /></P>} />
        <Route path="/admin/customers"  element={<P><AdminCustomers /></P>} />
        <Route path="/admin/shipping"   element={<P><AdminShipping /></P>} />
        <Route path="/admin/coupons"    element={<P><AdminCoupons /></P>} />
        <Route path="/admin/reports"    element={<P><AdminReports /></P>} />
        <Route path="/admin/messages"   element={<P><AdminMessages /></P>} />
        <Route path="/admin/theme"      element={<P><AdminTheme /></P>} />
        <Route path="/admin/settings"   element={<P><AdminSettings /></P>} />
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
# 12. UPDATE ADMIN SIDEBAR — All new links
# ============================================================
cat > $CLIENT/pages/admin/AdminSidebar.tsx << 'SIDEBAR'
import { NavLink, useNavigate } from 'react-router-dom';
import { LayoutDashboard, Package, FolderOpen, Settings, Palette, MessageSquare, ShoppingBag, LogOut, ExternalLink, Image, Menu, X, Truck, Tag, Users, BarChart2 } from 'lucide-react';
import { useEffect, useState } from 'react';
import api from '../../lib/api';

const links = [
  { to:'/admin/dashboard',  icon:<LayoutDashboard className="w-4 h-4"/>, label:'الرئيسية' },
  { to:'/admin/products',   icon:<Package className="w-4 h-4"/>,         label:'المنتجات' },
  { to:'/admin/categories', icon:<FolderOpen className="w-4 h-4"/>,      label:'الفئات' },
  { to:'/admin/banners',    icon:<Image className="w-4 h-4"/>,            label:'البنرات' },
  { to:'/admin/orders',     icon:<ShoppingBag className="w-4 h-4"/>,     label:'الطلبات',  badge:'orders' },
  { to:'/admin/customers',  icon:<Users className="w-4 h-4"/>,            label:'العملاء' },
  { to:'/admin/shipping',   icon:<Truck className="w-4 h-4"/>,            label:'الشحن' },
  { to:'/admin/coupons',    icon:<Tag className="w-4 h-4"/>,              label:'الكوبونات' },
  { to:'/admin/reports',    icon:<BarChart2 className="w-4 h-4"/>,        label:'التقارير' },
  { to:'/admin/messages',   icon:<MessageSquare className="w-4 h-4"/>,   label:'الرسائل',  badge:'messages' },
  { to:'/admin/theme',      icon:<Palette className="w-4 h-4"/>,          label:'الثيم' },
  { to:'/admin/settings',   icon:<Settings className="w-4 h-4"/>,         label:'الإعدادات' },
];

export default function AdminSidebar() {
  const navigate = useNavigate();
  const [stats, setStats] = useState<any>({});
  const [open, setOpen] = useState(false);

  const logout = () => { localStorage.removeItem('admin_token'); localStorage.removeItem('admin_username'); navigate('/admin/login'); };
  useEffect(() => { api.get('/admin/stats').then(r=>setStats(r.data)).catch(()=>{}); }, []);
  const getBadge = (key:string) => {
    if (key==='messages') return stats.messagesCount>0?stats.messagesCount:null;
    if (key==='orders')   return stats.newOrders>0?stats.newOrders:null;
    return null;
  };

  return (
    <>
      <div id="admin-mobile-bar" className="admin-mobile-bar">
        <span className="display font-bold text-accent text-sm">⚙️ لوحة التحكم</span>
        <button onClick={()=>setOpen(!open)} style={{background:'none',border:'none',cursor:'pointer',color:'var(--text)',padding:'4px'}}>
          {open?<X className="w-5 h-5"/>:<Menu className="w-5 h-5"/>}
        </button>
      </div>
      <aside className={`admin-sidebar ${open?'sidebar-open':''}`}>
        <div style={{marginBottom:'20px'}}>
          <div className="display font-bold text-accent" style={{fontSize:'0.95rem',marginBottom:'2px'}}>⚙️ لوحة التحكم</div>
          <p style={{color:'var(--text-dim)',fontSize:'0.72rem'}}>حلويات الأصيل</p>
        </div>
        <nav style={{flex:1,overflowY:'auto',display:'flex',flexDirection:'column',gap:'1px'}}>
          {links.map(l => {
            const badge = l.badge?getBadge(l.badge):null;
            return (
              <NavLink key={l.to} to={l.to} onClick={()=>setOpen(false)}
                className={({isActive})=>`sidebar-link ${isActive?'active':''}`}>
                {l.icon}<span style={{flex:1}}>{l.label}</span>
                {badge&&<span className="badge-count">{badge}</span>}
              </NavLink>
            );
          })}
        </nav>
        <div style={{paddingTop:'12px',borderTop:'1px solid var(--border-soft)',display:'flex',flexDirection:'column',gap:'1px'}}>
          <a href="/" target="_blank" className="sidebar-link"><ExternalLink className="w-4 h-4"/><span>زيارة المتجر</span></a>
          <button onClick={logout} className="sidebar-link" style={{color:'#EF4444',width:'100%',background:'none',border:'none',cursor:'pointer',textAlign:'right'}}>
            <LogOut className="w-4 h-4"/><span>تسجيل خروج</span>
          </button>
        </div>
      </aside>
      {open&&<div onClick={()=>setOpen(false)} style={{position:'fixed',inset:0,background:'rgba(0,0,0,0.5)',zIndex:49,backdropFilter:'blur(4px)'}}/>}
    </>
  );
}
SIDEBAR

# Add mobile bar CSS
cat >> $CLIENT/index.css << 'MOBILE_CSS'
@media (max-width: 1023px) {
  #admin-mobile-bar { display: flex !important; }
  .admin-mobile-bar { display: flex; position: fixed; top:0; left:0; right:0; z-index:60; background:var(--bg-mid); border-bottom:1px solid var(--border-soft); padding:14px 16px; align-items:center; justify-content:space-between; }
}
MOBILE_CSS

echo ""
echo "✅ PRD كامل تم تطبيقه!"
echo ""
echo "شغّل:"
echo "cd /var/www/halawa-store/server && npm install && cd ../client && npm run build && cd .. && pm2 restart halawa-api"
