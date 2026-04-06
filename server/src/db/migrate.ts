import { getDb } from './setup';

export function migrate() {
  const db = getDb();
  const sa = (sql: string) => { try { db.prepare(sql).run(); } catch {} };
  db.exec(`
    CREATE TABLE IF NOT EXISTS users (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      name TEXT NOT NULL,
      email TEXT UNIQUE NOT NULL,
      phone TEXT DEFAULT '',
      password_hash TEXT NOT NULL,
      role TEXT DEFAULT 'customer',
      city TEXT DEFAULT '',
      active INTEGER DEFAULT 1,
      created_at TEXT DEFAULT (datetime('now'))
    );
    CREATE TABLE IF NOT EXISTS shipping_companies (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      name_ar TEXT NOT NULL, logo TEXT DEFAULT '🚚',
      cost REAL DEFAULT 25, free_above REAL DEFAULT 200,
      delivery_days TEXT DEFAULT '2-5 أيام', active INTEGER DEFAULT 1
    );
    CREATE TABLE IF NOT EXISTS coupons (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      code TEXT UNIQUE NOT NULL, type TEXT DEFAULT 'percent',
      value REAL NOT NULL, min_order REAL DEFAULT 0,
      max_uses INTEGER DEFAULT 0, used_count INTEGER DEFAULT 0,
      active INTEGER DEFAULT 1, created_at TEXT DEFAULT (datetime('now'))
    );
  `);
  sa('ALTER TABLE products ADD COLUMN stock_quantity INTEGER DEFAULT 999');
  sa('ALTER TABLE orders ADD COLUMN order_number TEXT');
  sa('ALTER TABLE orders ADD COLUMN subtotal REAL DEFAULT 0');
  sa('ALTER TABLE orders ADD COLUMN shipping_cost REAL DEFAULT 0');
  sa('ALTER TABLE orders ADD COLUMN discount REAL DEFAULT 0');
  sa('ALTER TABLE orders ADD COLUMN payment_method TEXT DEFAULT cod');
  sa('ALTER TABLE orders ADD COLUMN notes TEXT');
  db.close();
  console.log('✅ migrate done');
}
