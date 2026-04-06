import { Router, Request, Response, NextFunction } from 'express';
import bcrypt from 'bcryptjs';
import jwt from 'jsonwebtoken';
import { getDb } from '../db/setup';

const router = Router();
const SECRET = process.env.JWT_SECRET || 'secret';

export function userAuth(req: any, res: Response, next: NextFunction) {
  const header = req.headers.authorization;
  if (!header?.startsWith('Bearer ')) return res.status(401).json({ error: 'غير مصرح' });
  try { req.user = jwt.verify(header.split(' ')[1], SECRET); next(); }
  catch { return res.status(401).json({ error: 'رمز غير صالح' }); }
}

router.post('/register', async (req, res) => {
  const { name, email, phone, password, city } = req.body;
  if (!name || !email || !password) return res.status(400).json({ error: 'الاسم والبريد وكلمة المرور مطلوبة' });
  if (password.length < 6) return res.status(400).json({ error: 'كلمة المرور 6 أحرف على الأقل' });
  const db = getDb();
  const existing = db.prepare('SELECT id FROM users WHERE email=?').get(email);
  if (existing) { db.close(); return res.status(400).json({ error: 'البريد مستخدم مسبقاً' }); }
  const hash = bcrypt.hashSync(password, 10);
  const r = db.prepare('INSERT INTO users (name,email,phone,password_hash,role,city) VALUES (?,?,?,?,?,?)').run(name, email, phone||'', hash, 'customer', city||'');
  const token = jwt.sign({ id: r.lastInsertRowid, email, role: 'customer', name }, SECRET, { expiresIn: '30d' });
  db.close();
  res.json({ token, user: { id: r.lastInsertRowid, name, email, role: 'customer' } });
});

router.post('/login', (req, res) => {
  const { email, password } = req.body;
  if (!email || !password) return res.status(400).json({ error: 'البريد وكلمة المرور مطلوبان' });
  const db = getDb();
  // Check admin
  const admin = db.prepare('SELECT * FROM admins WHERE username=?').get(email) as any;
  if (admin && bcrypt.compareSync(password, admin.password_hash)) {
    const token = jwt.sign({ id: admin.id, username: admin.username, role: 'admin', name: admin.username }, SECRET, { expiresIn: '30d' });
    db.close();
    return res.json({ token, user: { id: admin.id, name: admin.username, email, role: 'admin' } });
  }
  // Check user
  const user = db.prepare('SELECT * FROM users WHERE email=? AND active=1').get(email) as any;
  if (!user || !bcrypt.compareSync(password, user.password_hash)) {
    db.close();
    return res.status(401).json({ error: 'البريد أو كلمة المرور غير صحيحة' });
  }
  const token = jwt.sign({ id: user.id, email: user.email, role: user.role, name: user.name }, SECRET, { expiresIn: '30d' });
  db.close();
  res.json({ token, user: { id: user.id, name: user.name, email: user.email, role: user.role } });
});

router.get('/profile', userAuth, (req: any, res) => {
  const db = getDb();
  const user = db.prepare('SELECT id,name,email,phone,city,role FROM users WHERE id=?').get(req.user.id);
  db.close();
  if (!user) return res.status(404).json({ error: 'غير موجود' });
  res.json(user);
});

export default router;
