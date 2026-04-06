import { Router, Request, Response } from 'express';
import bcrypt from 'bcryptjs';
import jwt from 'jsonwebtoken';
import multer from 'multer';
import path from 'path';
import fs from 'fs';
import db from '../db/database';
import { authMiddleware, AuthRequest } from '../middleware/auth';

const router = Router();
const JWT_SECRET = process.env.JWT_SECRET || 'fallback_secret';

// Multer setup
const uploadDir = path.join(__dirname, '../../uploads');
if (!fs.existsSync(uploadDir)) fs.mkdirSync(uploadDir, { recursive: true });

const storage = multer.diskStorage({
  destination: (_req, _file, cb) => cb(null, uploadDir),
  filename: (_req, file, cb) => {
    const ext = path.extname(file.originalname);
    cb(null, `${Date.now()}-${Math.random().toString(36).slice(2)}${ext}`);
  }
});

const upload = multer({
  storage,
  limits: { fileSize: 5 * 1024 * 1024 },
  fileFilter: (_req, file, cb) => {
    if (file.mimetype.startsWith('image/')) cb(null, true);
    else cb(new Error('Only images allowed'));
  }
});

// POST /api/admin/login
router.post('/login', (req: Request, res: Response) => {
  const { username, password } = req.body;
  const admin = db.prepare('SELECT * FROM admin WHERE username = ?').get(username) as
    { id: number; username: string; password_hash: string } | undefined;

  if (!admin || !bcrypt.compareSync(password, admin.password_hash)) {
    return res.status(401).json({ error: 'Invalid credentials' });
  }

  const token = jwt.sign({ id: admin.id, username: admin.username }, JWT_SECRET, { expiresIn: '7d' });
  res.json({ token, username: admin.username });
});

// All routes below require auth
router.use(authMiddleware);

// POST /api/admin/upload
router.post('/upload', upload.single('image'), (req: Request, res: Response) => {
  if (!req.file) return res.status(400).json({ error: 'No file uploaded' });
  const url = `/uploads/${req.file.filename}`;
  res.json({ url });
});

// ─── PRODUCTS ───────────────────────────────────────────────────

router.get('/products', (_req: Request, res: Response) => {
  const products = db.prepare(`
    SELECT p.*, c.name_ar as category_name_ar, c.name_en as category_name_en
    FROM products p
    LEFT JOIN categories c ON p.category_id = c.id
    ORDER BY p.created_at DESC
  `).all();
  res.json(products);
});

router.post('/products', (req: Request, res: Response) => {
  const { name_ar, name_en, description_ar, description_en, price, category_id, image_path, badge, in_stock, featured } = req.body;
  if (!name_ar || !price) return res.status(400).json({ error: 'name_ar and price are required' });

  const result = db.prepare(`
    INSERT INTO products (name_ar, name_en, description_ar, description_en, price, category_id, image_path, badge, in_stock, featured)
    VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
  `).run(name_ar, name_en || '', description_ar || '', description_en || '', price, category_id || null, image_path || '', badge || null, in_stock ? 1 : 0, featured ? 1 : 0);

  res.json({ success: true, id: result.lastInsertRowid });
});

router.put('/products/:id', (req: Request, res: Response) => {
  const { name_ar, name_en, description_ar, description_en, price, category_id, image_path, badge, in_stock, featured } = req.body;

  db.prepare(`
    UPDATE products SET
      name_ar = ?, name_en = ?, description_ar = ?, description_en = ?,
      price = ?, category_id = ?, image_path = ?, badge = ?,
      in_stock = ?, featured = ?
    WHERE id = ?
  `).run(name_ar, name_en || '', description_ar || '', description_en || '', price, category_id || null, image_path || '', badge || null, in_stock ? 1 : 0, featured ? 1 : 0, req.params.id);

  res.json({ success: true });
});

router.delete('/products/:id', (req: Request, res: Response) => {
  db.prepare('DELETE FROM products WHERE id = ?').run(req.params.id);
  res.json({ success: true });
});

// ─── CATEGORIES ─────────────────────────────────────────────────

router.get('/categories', (_req: Request, res: Response) => {
  const cats = db.prepare('SELECT * FROM categories ORDER BY sort_order').all();
  res.json(cats);
});

router.post('/categories', (req: Request, res: Response) => {
  const { name_ar, name_en, icon, sort_order } = req.body;
  const result = db.prepare('INSERT INTO categories (name_ar, name_en, icon, sort_order) VALUES (?, ?, ?, ?)').run(name_ar, name_en || '', icon || '🍬', sort_order || 0);
  res.json({ success: true, id: result.lastInsertRowid });
});

router.put('/categories/:id', (req: Request, res: Response) => {
  const { name_ar, name_en, icon, sort_order } = req.body;
  db.prepare('UPDATE categories SET name_ar=?, name_en=?, icon=?, sort_order=? WHERE id=?').run(name_ar, name_en || '', icon || '🍬', sort_order || 0, req.params.id);
  res.json({ success: true });
});

router.delete('/categories/:id', (req: Request, res: Response) => {
  db.prepare('DELETE FROM categories WHERE id = ?').run(req.params.id);
  res.json({ success: true });
});

// ─── SETTINGS ───────────────────────────────────────────────────

router.get('/settings', (_req: Request, res: Response) => {
  const rows = db.prepare('SELECT key, value FROM settings').all() as { key: string; value: string }[];
  const settings: Record<string, string> = {};
  for (const row of rows) settings[row.key] = row.value;
  res.json(settings);
});

router.put('/settings', (req: Request, res: Response) => {
  const update = db.prepare('INSERT OR REPLACE INTO settings (key, value) VALUES (?, ?)');
  const updateMany = db.transaction((data: Record<string, string>) => {
    for (const [key, value] of Object.entries(data)) {
      update.run(key, value);
    }
  });
  updateMany(req.body);
  res.json({ success: true });
});

// ─── MESSAGES ───────────────────────────────────────────────────

router.get('/messages', (_req: Request, res: Response) => {
  const messages = db.prepare('SELECT * FROM messages ORDER BY created_at DESC').all();
  res.json(messages);
});

router.patch('/messages/:id', (req: Request, res: Response) => {
  const { read } = req.body;
  db.prepare('UPDATE messages SET read = ? WHERE id = ?').run(read ? 1 : 0, req.params.id);
  res.json({ success: true });
});

router.delete('/messages/:id', (req: Request, res: Response) => {
  db.prepare('DELETE FROM messages WHERE id = ?').run(req.params.id);
  res.json({ success: true });
});

// ─── ORDERS ─────────────────────────────────────────────────────

router.get('/orders', (req: Request, res: Response) => {
  const { status } = req.query;
  let query = 'SELECT * FROM orders';
  const params: string[] = [];
  if (status) {
    query += ' WHERE status = ?';
    params.push(status as string);
  }
  query += ' ORDER BY created_at DESC';
  const orders = db.prepare(query).all(...params);
  res.json(orders);
});

router.patch('/orders/:id', (req: Request, res: Response) => {
  const { status } = req.body;
  db.prepare('UPDATE orders SET status = ? WHERE id = ?').run(status, req.params.id);
  res.json({ success: true });
});

router.delete('/orders/:id', (req: Request, res: Response) => {
  db.prepare('DELETE FROM orders WHERE id = ?').run(req.params.id);
  res.json({ success: true });
});

// ─── DASHBOARD STATS ────────────────────────────────────────────

router.get('/stats', (_req: Request, res: Response) => {
  const totalProducts = (db.prepare('SELECT COUNT(*) as c FROM products').get() as { c: number }).c;
  const totalOrders = (db.prepare('SELECT COUNT(*) as c FROM orders').get() as { c: number }).c;
  const newMessages = (db.prepare('SELECT COUNT(*) as c FROM messages WHERE read = 0').get() as { c: number }).c;
  const outOfStock = (db.prepare('SELECT COUNT(*) as c FROM products WHERE in_stock = 0').get() as { c: number }).c;
  const recentOrders = db.prepare('SELECT * FROM orders ORDER BY created_at DESC LIMIT 5').all();

  res.json({ totalProducts, totalOrders, newMessages, outOfStock, recentOrders });
});

export default router;
