import bcrypt from 'bcryptjs';
import { getDb, initDb } from './setup';

initDb();
const db = getDb();

// مسح بالترتيب الصحيح
db.pragma('foreign_keys = OFF');
db.exec(`
  DELETE FROM products;
  DELETE FROM orders;
  DELETE FROM messages;
  DELETE FROM banners;
  DELETE FROM categories;
  DELETE FROM settings;
  DELETE FROM admins;
`);
db.pragma('foreign_keys = ON');

// Categories
const cats = [
  { name_ar: 'الهدايا الفاخرة', name_en: 'Luxury Gifts', icon: '🎁', sort_order: 1 },
  { name_ar: 'الكيك', name_en: 'Cake', icon: '🎂', sort_order: 2 },
  { name_ar: 'صواني الشوكولاتة', name_en: 'Chocolate Trays', icon: '🍫', sort_order: 3 },
  { name_ar: 'حلوى سعودية', name_en: 'Saudi Sweets', icon: '🍮', sort_order: 4 },
  { name_ar: 'تمور فاخرة', name_en: 'Premium Dates', icon: '🌴', sort_order: 5 },
  { name_ar: 'مكسرات', name_en: 'Nuts', icon: '🥜', sort_order: 6 },
];
const insertCat = db.prepare(`INSERT INTO categories (name_ar,name_en,icon,sort_order) VALUES (?,?,?,?)`);
cats.forEach(c => insertCat.run(c.name_ar, c.name_en, c.icon, c.sort_order));

// Products
const products = [
  { ar: 'صينية شوكولاتة ذهبية', en: 'Gold Chocolate Tray', desc: 'صينية فاخرة من أجود أنواع الشوكولاتة البلجيكية', price: 280, cat: 3, badge: 'مميز', featured: 1 },
  { ar: 'طقم هدايا فاخر', en: 'Luxury Gift Set', desc: 'طقم هدايا متكامل بتغليف بنفسجي فاخر', price: 350, cat: 1, badge: 'جديد', featured: 1 },
  { ar: 'تورتة الشوكولاتة الداكنة', en: 'Dark Chocolate Cake', desc: 'تورتة بطبقات الشوكولاتة الداكنة والكريمة الناعمة', price: 185, cat: 2, badge: 'مميز', featured: 1 },
  { ar: 'تورتة الورد الوردي', en: 'Rose Pink Cake', desc: 'تورتة زهرية أنيقة مزينة بورود السكر', price: 210, cat: 2, badge: '', featured: 1 },
  { ar: 'صينية الكنافة الملكية', en: 'Royal Kunafa Tray', desc: 'كنافة نابلسية بالجبن العكاوي والقطر العربي', price: 120, cat: 4, badge: 'مميز', featured: 0 },
  { ar: 'بقلاوة بالفستق', en: 'Pistachio Baklava', desc: 'بقلاوة سورية أصيلة بالفستق الحلبي والعسل', price: 95, cat: 4, badge: '', featured: 0 },
  { ar: 'طقم تمور مجدول', en: 'Medjool Dates Box', desc: 'تمر مجدول فاخر في علبة هدايا حصرية', price: 165, cat: 5, badge: 'مميز', featured: 1 },
  { ar: 'تمر سكري بالمكسرات', en: 'Stuffed Sukari Dates', desc: 'تمر سكري محشو باللوز والكاشو والفستق', price: 140, cat: 5, badge: 'جديد', featured: 0 },
  { ar: 'صينية مكسرات فاخرة', en: 'Luxury Nuts Tray', desc: 'صينية من أجود المكسرات المحمصة', price: 175, cat: 6, badge: '', featured: 0 },
  { ar: 'لوز بالشوكولاتة البيضاء', en: 'White Chocolate Almonds', desc: 'لوز طازج مغطى بالشوكولاتة البيضاء', price: 95, cat: 6, badge: 'جديد', featured: 0 },
  { ar: 'صينية شوكولاتة متنوعة', en: 'Mixed Chocolate Tray', desc: 'تشكيلة شوكولاتة فاخرة متنوعة الأشكال', price: 220, cat: 3, badge: 'مميز', featured: 1 },
  { ar: 'شوكولاتة بلجيكية', en: 'Belgian Chocolate Box', desc: 'صندوق شوكولاتة بلجيكية بنكهات متنوعة', price: 195, cat: 3, badge: '', featured: 0 },
  { ar: 'كيك تيراميسو عربي', en: 'Arabic Tiramisu Cake', desc: 'تيراميسو بالهيل والقهوة السعودية', price: 155, cat: 2, badge: 'جديد', featured: 0 },
  { ar: 'طقم هدايا رمضان', en: 'Ramadan Gift Set', desc: 'طقم هدايا رمضاني فاخر بتصميم إسلامي', price: 385, cat: 1, badge: 'مميز', featured: 1 },
  { ar: 'هريس بالسمن البلدي', en: 'Harees with Butter', desc: 'هريس سعودي تقليدي بالسمن والهيل', price: 65, cat: 4, badge: '', featured: 0 },
  { ar: 'لقيمات عسل وسمسم', en: 'Honey Luqaimat', desc: 'لقيمات ذهبية بالعسل الطبيعي والسمسم', price: 45, cat: 4, badge: '', featured: 0 },
  { ar: 'صندوق هدايا الأعمال', en: 'Corporate Gift Box', desc: 'صندوق هدايا راقٍ للشركات والمناسبات', price: 420, cat: 1, badge: 'مميز', featured: 0 },
  { ar: 'تورتة عيد الميلاد', en: 'Birthday Cake', desc: 'تورتة احتفالية بكريمة الشانتيه والفراولة', price: 175, cat: 2, badge: '', featured: 0 },
  { ar: 'طقم تمور وقهوة', en: 'Dates & Coffee Set', desc: 'طقم ضيافة سعودي فاخر بالتمور والقهوة', price: 195, cat: 5, badge: 'جديد', featured: 0 },
  { ar: 'مكسرات شامية مشكلة', en: 'Syrian Mixed Nuts', desc: 'أجود المكسرات الشامية الطازجة', price: 130, cat: 6, badge: '', featured: 0 },
];
const ins = db.prepare(`INSERT INTO products (name_ar,name_en,description_ar,price,category_id,image_path,badge,in_stock,featured) VALUES (?,?,?,?,?,?,?,1,?)`);
products.forEach((p, i) => ins.run(p.ar, p.en, p.desc, p.price, p.cat, `https://picsum.photos/seed/sw${i+1}/600/600`, p.badge, p.featured));

// Banners
const banners = [
  { title: 'الهدايا الفاخرة', sub: 'اكتشف تشكيلتنا الحصرية للمناسبات الراقية', img: 'https://images.unsplash.com/photo-1549465220-1a8b9238cd48?w=1400&q=80', link: '/products?category=1', pos: 'start', order: 1 },
  { title: 'رمضان كريم', sub: 'أرقى الحلويات السعودية لأجمل المناسبات', img: 'https://images.unsplash.com/photo-1578985545062-69928b1d9587?w=1400&q=80', link: '/products?category=4', pos: 'end', order: 2 },
  { title: 'صواني الشوكولاتة', sub: 'شوكولاتة بلجيكية فاخرة بتصاميم حصرية', img: 'https://images.unsplash.com/photo-1606312619070-d48b4c652a52?w=1400&q=80', link: '/products?category=3', pos: 'start', order: 3 },
  { title: 'الكيك الاحتفالي', sub: 'تورتة أحلامك بتصميم مخصص لكل مناسبة', img: 'https://images.unsplash.com/photo-1464349095431-e9a21285b5f3?w=1400&q=80', link: '/products?category=2', pos: 'center', order: 4 },
];
const insB = db.prepare(`INSERT INTO banners (title_ar,subtitle_ar,image_path,link,text_position,sort_order,active) VALUES (?,?,?,?,?,?,1)`);
banners.forEach(b => insB.run(b.title, b.sub, b.img, b.link, b.pos, b.order));

// Settings
const settings = [
  ['store_name_ar','حلويات الأصيل'], ['store_name_en','Al-Aseel Sweets'],
  ['tagline_ar','أرقى حلويات الجزيرة العربية'], ['whatsapp','966500000000'],
  ['phone','0500000000'], ['instagram','alaseel_sweets'],
  ['snapchat','alaseel'], ['address','الرياض - حي النزهة'],
  ['working_hours','السبت - الخميس: 9 صباحاً - 11 مساءً'],
  ['maps_url','https://maps.google.com'], ['active_theme','violet'], ['logo_path',''],
];
const insSetting = db.prepare(`INSERT OR REPLACE INTO settings (key,value) VALUES (?,?)`);
settings.forEach(([k,v]) => insSetting.run(k,v));

// Admin
const hash = bcrypt.hashSync('admin123', 10);
db.prepare(`INSERT OR REPLACE INTO admins (username,password_hash) VALUES (?,?)`).run('admin', hash);

db.close();
console.log('✅ تم بنجاح!');
console.log('👤 admin / admin123');
