import bcrypt from 'bcryptjs';
import db, { initDB } from './database';

initDB();

// Seed categories
const categories = [
  { name_ar: 'كيك وتورتات', name_en: 'Cakes & Tortes', icon: '🎂', sort_order: 1 },
  { name_ar: 'مكسرات فاخرة', name_en: 'Premium Nuts', icon: '🥜', sort_order: 2 },
  { name_ar: 'حلوى سعودية', name_en: 'Saudi Sweets', icon: '🍮', sort_order: 3 },
  { name_ar: 'شوكولاتة', name_en: 'Chocolate', icon: '🍫', sort_order: 4 },
  { name_ar: 'تمور فاخرة', name_en: 'Premium Dates', icon: '🌴', sort_order: 5 },
];

const insertCategory = db.prepare(
  'INSERT OR IGNORE INTO categories (name_ar, name_en, icon, sort_order) VALUES (?, ?, ?, ?)'
);

for (const cat of categories) {
  insertCategory.run(cat.name_ar, cat.name_en, cat.icon, cat.sort_order);
}

console.log('✅ Categories seeded');

// Get category IDs
const getCatId = (name_en: string) => {
  const row = db.prepare('SELECT id FROM categories WHERE name_en = ?').get(name_en) as { id: number };
  return row?.id;
};

// Seed products
const products = [
  // Cakes
  {
    name_ar: 'كيك الشوكولاتة الملكي',
    name_en: 'Royal Chocolate Cake',
    description_ar: 'كيك شوكولاتة فاخر بطبقات الكريمة الغنية والغاناش البلجيكي، مزين بورق الذهب الصالح للأكل',
    description_en: 'Luxurious chocolate cake with rich cream layers and Belgian ganache, decorated with edible gold leaf',
    price: 185,
    category: 'Cakes & Tortes',
    image_path: 'https://picsum.photos/seed/cake1/600/400',
    badge: 'مميز',
    in_stock: 1,
    featured: 1
  },
  {
    name_ar: 'تورتة الفراولة الفرنسية',
    name_en: 'French Strawberry Torte',
    description_ar: 'تورتة فرنسية كلاسيكية مع كريمة الشانتيه الطازجة وشرائح الفراولة الطازجة',
    description_en: 'Classic French torte with fresh chantilly cream and fresh strawberry slices',
    price: 145,
    category: 'Cakes & Tortes',
    image_path: 'https://picsum.photos/seed/cake2/600/400',
    badge: 'جديد',
    in_stock: 1,
    featured: 0
  },
  {
    name_ar: 'كيك التمر والقهوة',
    name_en: 'Date & Coffee Cake',
    description_ar: 'كيك سعودي أصيل بنكهة التمر والقهوة العربية، مغطى بكريمة القهوة المخملية',
    description_en: 'Authentic Saudi cake with date and Arabic coffee flavor, topped with velvety coffee cream',
    price: 165,
    category: 'Cakes & Tortes',
    image_path: 'https://picsum.photos/seed/cake3/600/400',
    badge: 'مميز',
    in_stock: 1,
    featured: 1
  },
  {
    name_ar: 'كيك الريد فيلفيت',
    name_en: 'Red Velvet Cake',
    description_ar: 'كيك الريد فيلفيت الكلاسيكي مع كريمة الجبن الكريمي الناعمة',
    description_en: 'Classic red velvet cake with smooth cream cheese frosting',
    price: 155,
    category: 'Cakes & Tortes',
    image_path: 'https://picsum.photos/seed/cake4/600/400',
    badge: null,
    in_stock: 1,
    featured: 0
  },
  // Nuts
  {
    name_ar: 'مكسرات مشكلة فاخرة',
    name_en: 'Premium Mixed Nuts',
    description_ar: 'تشكيلة فاخرة من الكاجو واللوز والفستق والجوز المحمص بزبدة البحر',
    description_en: 'Premium selection of cashews, almonds, pistachios, and sea-butter roasted walnuts',
    price: 89,
    category: 'Premium Nuts',
    image_path: 'https://picsum.photos/seed/nuts1/600/400',
    badge: 'مميز',
    in_stock: 1,
    featured: 1
  },
  {
    name_ar: 'فستق حلبي محمص',
    name_en: 'Roasted Aleppo Pistachios',
    description_ar: 'فستق حلبي أصيل محمص طازجاً بالملح الصخري الهيمالايا',
    description_en: 'Authentic Aleppo pistachios freshly roasted with Himalayan rock salt',
    price: 75,
    category: 'Premium Nuts',
    image_path: 'https://picsum.photos/seed/nuts2/600/400',
    badge: null,
    in_stock: 1,
    featured: 0
  },
  {
    name_ar: 'لوز مغطى بالشوكولاتة',
    name_en: 'Chocolate Coated Almonds',
    description_ar: 'لوز طازج مغطى بالشوكولاتة البلجيكية الداكنة ومرش بمسحوق الكاكاو',
    description_en: 'Fresh almonds coated in dark Belgian chocolate and dusted with cocoa powder',
    price: 65,
    category: 'Premium Nuts',
    image_path: 'https://picsum.photos/seed/nuts3/600/400',
    badge: 'جديد',
    in_stock: 1,
    featured: 0
  },
  // Saudi Sweets
  {
    name_ar: 'بسبوسة الأصيل',
    name_en: 'Al-Aseel Basbousa',
    description_ar: 'بسبوسة سعودية أصيلة بالسميد والقشطة، مغموسة بقطر العسل والماء الزهر',
    description_en: 'Authentic Saudi basbousa with semolina and cream, soaked in honey and rose water syrup',
    price: 45,
    category: 'Saudi Sweets',
    image_path: 'https://picsum.photos/seed/sweet1/600/400',
    badge: 'مميز',
    in_stock: 1,
    featured: 1
  },
  {
    name_ar: 'كنافة نابلسية',
    name_en: 'Nabulsi Kunafa',
    description_ar: 'كنافة نابلسية أصيلة بجبن عكاوي طازج، مقرمشة من الخارج وطرية من الداخل',
    description_en: 'Authentic Nabulsi kunafa with fresh Akawi cheese, crispy outside and soft inside',
    price: 55,
    category: 'Saudi Sweets',
    image_path: 'https://picsum.photos/seed/sweet2/600/400',
    badge: null,
    in_stock: 1,
    featured: 0
  },
  {
    name_ar: 'لقيمات بالعسل',
    name_en: 'Luqaimat with Honey',
    description_ar: 'لقيمات ذهبية مقرمشة من الخارج مع العسل الأصفر الطبيعي وبذور السمسم',
    description_en: 'Golden crispy luqaimat with natural amber honey and sesame seeds',
    price: 35,
    category: 'Saudi Sweets',
    image_path: 'https://picsum.photos/seed/sweet3/600/400',
    badge: 'جديد',
    in_stock: 1,
    featured: 1
  },
  {
    name_ar: 'قرص عقيلي',
    name_en: "Aqili Qurs",
    description_ar: 'قرص عقيلي سعودي تقليدي بالهيل والزعفران، مزين بالمكسرات والزبيب',
    description_en: 'Traditional Saudi Aqili Qurs with cardamom and saffron, topped with nuts and raisins',
    price: 40,
    category: 'Saudi Sweets',
    image_path: 'https://picsum.photos/seed/sweet4/600/400',
    badge: null,
    in_stock: 1,
    featured: 0
  },
  {
    name_ar: 'مهلبية الورد',
    name_en: 'Rose Water Muhallabia',
    description_ar: 'مهلبية كريمية ناعمة بماء الزهر والهيل، مزينة بالفستق الحلبي المطحون',
    description_en: 'Smooth creamy muhallabia with rose water and cardamom, garnished with ground pistachios',
    price: 30,
    category: 'Saudi Sweets',
    image_path: 'https://picsum.photos/seed/sweet5/600/400',
    badge: null,
    in_stock: 0,
    featured: 0
  },
  // Chocolate
  {
    name_ar: 'شوكولاتة بلجيكية فاخرة',
    name_en: 'Premium Belgian Chocolate',
    description_ar: 'مجموعة شوكولاتة بلجيكية فاخرة بنكهات متعددة: حليب، داكنة، بيضاء',
    description_en: 'Premium Belgian chocolate collection in multiple flavors: milk, dark, white',
    price: 120,
    category: 'Chocolate',
    image_path: 'https://picsum.photos/seed/choc1/600/400',
    badge: 'مميز',
    in_stock: 1,
    featured: 1
  },
  {
    name_ar: 'ترفل الشوكولاتة',
    name_en: 'Chocolate Truffles',
    description_ar: 'ترفل شوكولاتة فاخرة محشوة بكريمة الجاناش والمكسرات المحمصة',
    description_en: 'Luxurious chocolate truffles filled with ganache cream and roasted nuts',
    price: 95,
    category: 'Chocolate',
    image_path: 'https://picsum.photos/seed/choc2/600/400',
    badge: null,
    in_stock: 1,
    featured: 0
  },
  {
    name_ar: 'شوكولاتة الزعفران',
    name_en: 'Saffron Chocolate',
    description_ar: 'شوكولاتة بيضاء فاخرة بالزعفران الإيراني الأصيل وورق الذهب',
    description_en: 'Premium white chocolate with authentic Iranian saffron and gold leaf',
    price: 135,
    category: 'Chocolate',
    image_path: 'https://picsum.photos/seed/choc3/600/400',
    badge: 'جديد',
    in_stock: 1,
    featured: 0
  },
  {
    name_ar: 'شوكولاتة التمر والقرفة',
    name_en: 'Date & Cinnamon Chocolate',
    description_ar: 'شوكولاتة داكنة محشوة بمعجون التمر والقرفة السيلانية الأصيلة',
    description_en: 'Dark chocolate filled with date paste and authentic Ceylon cinnamon',
    price: 110,
    category: 'Chocolate',
    image_path: 'https://picsum.photos/seed/choc4/600/400',
    badge: null,
    in_stock: 1,
    featured: 1
  },
  // Dates
  {
    name_ar: 'تمر مجدول ملكي',
    name_en: 'Royal Medjool Dates',
    description_ar: 'تمر مجدول فلسطيني أصيل كبير الحجم، طري وحلو بشكل استثنائي',
    description_en: 'Authentic large Palestinian Medjool dates, exceptionally soft and sweet',
    price: 85,
    category: 'Premium Dates',
    image_path: 'https://picsum.photos/seed/dates1/600/400',
    badge: 'مميز',
    in_stock: 1,
    featured: 1
  },
  {
    name_ar: 'تمر صفاوي بالمكسرات',
    name_en: 'Safawi Dates with Nuts',
    description_ar: 'تمر صفاوي منزوع النواة محشو بالمكسرات المتنوعة واللوز الكامل',
    description_en: 'Pitted Safawi dates stuffed with assorted nuts and whole almonds',
    price: 75,
    category: 'Premium Dates',
    image_path: 'https://picsum.photos/seed/dates2/600/400',
    badge: null,
    in_stock: 1,
    featured: 0
  },
  {
    name_ar: 'تمر سكري فاخر',
    name_en: 'Premium Sukkari Dates',
    description_ar: 'تمر سكري قصيمي أصيل، ذهبي اللون وحلو كالعسل، يذوب في الفم',
    description_en: 'Authentic Qassimi Sukkari dates, golden colored and honey-sweet, melts in your mouth',
    price: 70,
    category: 'Premium Dates',
    image_path: 'https://picsum.photos/seed/dates3/600/400',
    badge: 'جديد',
    in_stock: 1,
    featured: 0
  },
  {
    name_ar: 'هدية التمور الملكية',
    name_en: 'Royal Dates Gift Box',
    description_ar: 'صندوق هدايا فاخر يضم تشكيلة من أجود أنواع التمر السعودي في علبة ذهبية أنيقة',
    description_en: 'Luxurious gift box with a selection of the finest Saudi dates in an elegant gold box',
    price: 195,
    category: 'Premium Dates',
    image_path: 'https://picsum.photos/seed/dates4/600/400',
    badge: 'مميز',
    in_stock: 1,
    featured: 1
  },
  {
    name_ar: 'تمر عجوة المدينة',
    name_en: 'Madinah Ajwa Dates',
    description_ar: 'تمر عجوة المدينة المنورة الأصيل، معروف بفوائده الصحية العظيمة',
    description_en: 'Authentic Madinah Ajwa dates, known for their great health benefits',
    price: 95,
    category: 'Premium Dates',
    image_path: 'https://picsum.photos/seed/dates5/600/400',
    badge: null,
    in_stock: 1,
    featured: 0
  },
];

const insertProduct = db.prepare(`
  INSERT OR IGNORE INTO products
  (name_ar, name_en, description_ar, description_en, price, category_id, image_path, badge, in_stock, featured)
  VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
`);

for (const p of products) {
  const catId = getCatId(p.category);
  insertProduct.run(p.name_ar, p.name_en, p.description_ar, p.description_en, p.price, catId, p.image_path, p.badge || null, p.in_stock, p.featured);
}

console.log('✅ Products seeded');

// Seed admin user
const adminPass = process.env.ADMIN_PASS || 'admin123';
const hash = bcrypt.hashSync(adminPass, 10);

db.prepare('INSERT OR IGNORE INTO admin (username, password_hash) VALUES (?, ?)').run('admin', hash);

console.log('✅ Admin user seeded');
console.log('🎉 Database seeded successfully!');

function getCatId(name_en: string) {
  const row = db.prepare('SELECT id FROM categories WHERE name_en = ?').get(name_en) as { id: number } | undefined;
  return row?.id;
}
