import { Router, Request, Response } from 'express';
import db from '../db/database';

const router = Router();

// GET /api/products
router.get('/products', (req: Request, res: Response) => {
  const { category, search, sort, featured, page = '1', limit = '20' } = req.query;
  const offset = (parseInt(page as string) - 1) * parseInt(limit as string);

  let query = `
    SELECT p.*, c.name_ar as category_name_ar, c.name_en as category_name_en, c.icon as category_icon
    FROM products p
    LEFT JOIN categories c ON p.category_id = c.id
    WHERE 1=1
  `;
  const params: (string | number)[] = [];

  if (category) {
    query += ` AND p.category_id = ?`;
    params.push(category as string);
  }

  if (search) {
    query += ` AND (p.name_ar LIKE ? OR p.name_en LIKE ? OR p.description_ar LIKE ?)`;
    const s = `%${search}%`;
    params.push(s, s, s);
  }

  if (featured === 'true') {
    query += ` AND p.featured = 1`;
  }

  switch (sort) {
    case 'price_asc':
      query += ` ORDER BY p.price ASC`;
      break;
    case 'price_desc':
      query += ` ORDER BY p.price DESC`;
      break;
    case 'popular':
      query += ` ORDER BY p.featured DESC, p.id DESC`;
      break;
    default:
      query += ` ORDER BY p.created_at DESC`;
  }

  query += ` LIMIT ? OFFSET ?`;
  params.push(parseInt(limit as string), offset);

  const products = db.prepare(query).all(...params);

  const countQuery = `
    SELECT COUNT(*) as total FROM products p WHERE 1=1
    ${category ? 'AND p.category_id = ?' : ''}
    ${search ? 'AND (p.name_ar LIKE ? OR p.name_en LIKE ? OR p.description_ar LIKE ?)' : ''}
    ${featured === 'true' ? 'AND p.featured = 1' : ''}
  `;
  const countParams: (string | number)[] = [];
  if (category) countParams.push(category as string);
  if (search) {
    const s = `%${search}%`;
    countParams.push(s, s, s);
  }

  const { total } = db.prepare(countQuery).get(...countParams) as { total: number };

  res.json({ products, total, page: parseInt(page as string), limit: parseInt(limit as string) });
});

// GET /api/products/:id
router.get('/products/:id', (req: Request, res: Response) => {
  const product = db.prepare(`
    SELECT p.*, c.name_ar as category_name_ar, c.name_en as category_name_en
    FROM products p
    LEFT JOIN categories c ON p.category_id = c.id
    WHERE p.id = ?
  `).get(req.params.id);

  if (!product) return res.status(404).json({ error: 'Product not found' });

  const related = db.prepare(`
    SELECT * FROM products
    WHERE category_id = (SELECT category_id FROM products WHERE id = ?)
    AND id != ?
    LIMIT 4
  `).all(req.params.id, req.params.id);

  res.json({ product, related });
});

// GET /api/categories
router.get('/categories', (_req: Request, res: Response) => {
  const categories = db.prepare(`
    SELECT c.*, COUNT(p.id) as product_count
    FROM categories c
    LEFT JOIN products p ON c.id = p.category_id AND p.in_stock = 1
    GROUP BY c.id
    ORDER BY c.sort_order
  `).all();
  res.json(categories);
});

// GET /api/settings/public
router.get('/settings/public', (_req: Request, res: Response) => {
  const rows = db.prepare('SELECT key, value FROM settings').all() as { key: string; value: string }[];
  const settings: Record<string, string> = {};
  for (const row of rows) {
    settings[row.key] = row.value;
  }
  res.json(settings);
});

// POST /api/messages
router.post('/messages', (req: Request, res: Response) => {
  const { name, phone, message } = req.body;
  if (!name || !message) return res.status(400).json({ error: 'Name and message are required' });

  const result = db.prepare('INSERT INTO messages (name, phone, message) VALUES (?, ?, ?)').run(name, phone || '', message);
  res.json({ success: true, id: result.lastInsertRowid });
});

// POST /api/orders
router.post('/orders', (req: Request, res: Response) => {
  const { customer_name, customer_phone, items, total } = req.body;
  if (!items || !total) return res.status(400).json({ error: 'Items and total are required' });

  const result = db.prepare(
    'INSERT INTO orders (customer_name, customer_phone, items_json, total) VALUES (?, ?, ?, ?)'
  ).run(customer_name || '', customer_phone || '', JSON.stringify(items), total);

  res.json({ success: true, id: result.lastInsertRowid });
});

export default router;
