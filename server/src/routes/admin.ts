import { Router } from 'express';
import bcrypt from 'bcryptjs';
import jwt from 'jsonwebtoken';
import multer from 'multer';
import path from 'path';
import { getDb } from '../db/setup';
import { authMiddleware } from '../middleware/auth';

const router = Router();
const storage = multer.diskStorage({
  destination: path.join(__dirname, '../../uploads'),
  filename: (_, file, cb) => cb(null, `${Date.now()}-${file.originalname.replace(/\s/g,'-')}`)
});
const upload = multer({ storage, limits: { fileSize: 10*1024*1024 } });

router.post('/login', (req, res) => {
  const { username, password } = req.body;
  const db = getDb();
  const admin = db.prepare(`SELECT * FROM admins WHERE username=?`).get(username) as any;
  db.close();
  if (!admin || !bcrypt.compareSync(password, admin.password_hash))
    return res.status(401).json({ error: 'بيانات الدخول غير صحيحة' });
  const token = jwt.sign({ id: admin.id, username: admin.username }, process.env.JWT_SECRET||'secret', { expiresIn: '7d' });
  res.json({ token, username: admin.username });
});

router.use(authMiddleware);

// ---- Products ----
router.get('/products', (req, res) => {
  const db = getDb();
  const products = db.prepare(`SELECT p.*, c.name_ar as category_name FROM products p LEFT JOIN categories c ON p.category_id=c.id ORDER BY p.created_at DESC`).all();
  db.close(); res.json(products);
});
router.post('/products', (req, res) => {
  const { name_ar,name_en,description_ar,price,category_id,image_path,badge,in_stock,featured } = req.body;
  const db = getDb();
  const r = db.prepare(`INSERT INTO products (name_ar,name_en,description_ar,price,category_id,image_path,badge,in_stock,featured) VALUES (?,?,?,?,?,?,?,?,?)`).run(name_ar,name_en,description_ar,price,category_id,image_path,badge,in_stock?1:0,featured?1:0);
  db.close(); res.json({ id: r.lastInsertRowid });
});
router.put('/products/:id', (req, res) => {
  const { name_ar,name_en,description_ar,price,category_id,image_path,badge,in_stock,featured } = req.body;
  const db = getDb();
  db.prepare(`UPDATE products SET name_ar=?,name_en=?,description_ar=?,price=?,category_id=?,image_path=?,badge=?,in_stock=?,featured=? WHERE id=?`).run(name_ar,name_en,description_ar,price,category_id,image_path,badge,in_stock?1:0,featured?1:0,req.params.id);
  db.close(); res.json({ success: true });
});
router.delete('/products/:id', (req, res) => {
  const db = getDb();
  db.prepare(`DELETE FROM products WHERE id=?`).run(req.params.id);
  db.close(); res.json({ success: true });
});

// ---- Categories ----
router.get('/categories', (req, res) => {
  const db = getDb();
  const cats = db.prepare(`SELECT * FROM categories ORDER BY sort_order`).all();
  db.close(); res.json(cats);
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

// ---- Banners ----
router.get('/banners', (req, res) => {
  const db = getDb();
  const banners = db.prepare(`SELECT * FROM banners ORDER BY sort_order`).all();
  db.close(); res.json(banners);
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

// ---- Settings ----
router.get('/settings', (req, res) => {
  const db = getDb();
  const rows = db.prepare(`SELECT * FROM settings`).all() as any[];
  const settings: any = {};
  rows.forEach(r => { settings[r.key] = r.value; });
  db.close(); res.json(settings);
});
router.put('/settings', (req, res) => {
  const db = getDb();
  const ins = db.prepare(`INSERT OR REPLACE INTO settings (key,value) VALUES (?,?)`);
  Object.entries(req.body).forEach(([k,v]) => ins.run(k, String(v)));
  db.close(); res.json({ success: true });
});

// ---- Messages ----
router.get('/messages', (req, res) => {
  const db = getDb();
  const msgs = db.prepare(`SELECT * FROM messages ORDER BY created_at DESC`).all();
  db.close(); res.json(msgs);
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

// ---- Orders ----
router.get('/orders', (req, res) => {
  const db = getDb();
  const orders = db.prepare(`SELECT * FROM orders ORDER BY created_at DESC`).all();
  db.close(); res.json(orders);
});
router.patch('/orders/:id', (req, res) => {
  const db = getDb();
  db.prepare(`UPDATE orders SET status=? WHERE id=?`).run(req.body.status, req.params.id);
  db.close(); res.json({ success: true });
});

// ---- Upload ----
router.post('/upload', upload.single('image'), (req, res) => {
  if (!req.file) return res.status(400).json({ error: 'لم يتم رفع صورة' });
  res.json({ path: `/uploads/${req.file.filename}` });
});

// ---- Stats ----
router.get('/stats', (req, res) => {
  const db = getDb();
  const productsCount   = (db.prepare(`SELECT COUNT(*) as c FROM products`).get() as any).c;
  const ordersCount     = (db.prepare(`SELECT COUNT(*) as c FROM orders`).get() as any).c;
  const messagesCount   = (db.prepare(`SELECT COUNT(*) as c FROM messages WHERE read=0`).get() as any).c;
  const outOfStock      = (db.prepare(`SELECT COUNT(*) as c FROM products WHERE in_stock=0`).get() as any).c;
  const recentOrders    = db.prepare(`SELECT * FROM orders ORDER BY created_at DESC LIMIT 5`).all();
  db.close();
  res.json({ productsCount, ordersCount, messagesCount, outOfStock, recentOrders });
});

export default router;

// Change Password
router.post('/change-password', async (req: any, res: any) => {
  const { current, newPass } = req.body;
  const db = getDb();
  const admin = db.prepare(`SELECT * FROM admins WHERE id=?`).get(req.admin.id) as any;
  if (!admin || !bcrypt.compareSync(current, admin.password_hash)) {
    db.close(); return res.status(400).json({ error: 'كلمة المرور الحالية غير صحيحة' });
  }
  const hash = bcrypt.hashSync(newPass, 10);
  db.prepare(`UPDATE admins SET password_hash=? WHERE id=?`).run(hash, req.admin.id);
  db.close();
  res.json({ success: true });
});
