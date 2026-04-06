import { Router } from 'express';
import { getDb } from '../db/setup';

const router = Router();

router.get('/products', (req, res) => {
  const db = getDb();
  const { category, search, sort, page = '1', limit = '12' } = req.query as any;
  let q = `SELECT p.*, c.name_ar as category_name FROM products p LEFT JOIN categories c ON p.category_id=c.id WHERE 1=1`;
  const params: any[] = [];
  if (category) { q += ` AND p.category_id=?`; params.push(category); }
  if (search)   { q += ` AND (p.name_ar LIKE ? OR p.name_en LIKE ?)`; params.push(`%${search}%`,`%${search}%`); }
  const sortMap: any = { newest:'p.created_at DESC', cheapest:'p.price ASC', expensive:'p.price DESC', featured:'p.featured DESC,p.created_at DESC' };
  q += ` ORDER BY ${sortMap[sort]||'p.created_at DESC'}`;
  const countRow = db.prepare(q.replace('SELECT p.*, c.name_ar as category_name','SELECT COUNT(*) as c')).get(...params) as any;
  const total = countRow?.c || 0;
  const offset = (parseInt(page)-1)*parseInt(limit);
  q += ` LIMIT ? OFFSET ?`;
  const products = db.prepare(q).all(...params, parseInt(limit), offset);
  db.close();
  res.json({ products, total, page: parseInt(page), limit: parseInt(limit) });
});

router.get('/products/:id', (req, res) => {
  const db = getDb();
  const product = db.prepare(`SELECT p.*, c.name_ar as category_name FROM products p LEFT JOIN categories c ON p.category_id=c.id WHERE p.id=?`).get(req.params.id);
  if (!product) return res.status(404).json({ error: 'المنتج غير موجود' });
  const related = db.prepare(`SELECT * FROM products WHERE category_id=(SELECT category_id FROM products WHERE id=?) AND id!=? LIMIT 4`).all(req.params.id, req.params.id);
  db.close();
  res.json({ product, related });
});

router.get('/categories', (req, res) => {
  const db = getDb();
  const categories = db.prepare(`SELECT * FROM categories ORDER BY sort_order`).all();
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

router.post('/messages', (req, res) => {
  const { name, phone, message } = req.body;
  if (!name || !message) return res.status(400).json({ error: 'الاسم والرسالة مطلوبان' });
  const db = getDb();
  db.prepare(`INSERT INTO messages (name,phone,message) VALUES (?,?,?)`).run(name, phone, message);
  db.close();
  res.json({ success: true });
});

router.post('/orders', (req, res) => {
  const { customer_name, customer_phone, items_json, total } = req.body;
  const db = getDb();
  db.prepare(`INSERT INTO orders (customer_name,customer_phone,items_json,total) VALUES (?,?,?,?)`).run(customer_name, customer_phone, items_json, total);
  db.close();
  res.json({ success: true });
});

export default router;
