# 🍰 حلويات الأصيل - Al-Aseel Sweets

متجر حلويات سعودي متكامل Fullstack

## التشغيل السريع

```bash
# 1. تثبيت جميع المكتبات
npm run install:all

# 2. تهيئة قاعدة البيانات وإضافة البيانات التجريبية
cd server && npm run seed && cd ..

# 3. تشغيل المشروع
npm run dev
```

## الروابط
- المتجر: http://localhost:5173
- لوحة التحكم: http://localhost:5173/admin
- الـ API: http://localhost:3001/api

## بيانات الدخول
- المستخدم: `admin`
- كلمة المرور: `admin123`

## التقنيات
- **Frontend**: React 18 + Vite + TypeScript + Tailwind CSS + Framer Motion
- **Backend**: Node.js + Express + TypeScript
- **Database**: SQLite (better-sqlite3)
- **Auth**: JWT
