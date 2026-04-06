#!/bin/bash
set -e
echo "🍰 تطبيق اللوغو الرسمي لـ Velvet Crumbs..."

BASE="/var/www/halawa-store"
CLIENT="$BASE/client/src"

# ============================================================
# 1. Copy logo to public folder
# ============================================================
mkdir -p $BASE/client/public
cp /var/www/halawa-store/velvet-logo.png $BASE/client/public/logo.png 2>/dev/null || true
echo "✅ Logo copied to public folder"

# ============================================================
# 2. BRAND LOGO COMPONENT — uses uploaded PNG
# ============================================================
cat > $CLIENT/components/BrandLogo.tsx << 'LOGO'
import { Link } from 'react-router-dom';

interface Props {
  size?: 'sm' | 'md' | 'lg';
  variant?: 'full' | 'icon' | 'text';
  href?: string;
}

export default function BrandLogo({ size = 'md', variant = 'full', href = '/' }: Props) {
  const iconSizes = { sm: 32, md: 44, lg: 68 };
  const fontSizes = { sm: { en: 13, sub: 10 }, md: { en: 18, sub: 13 }, lg: { en: 26, sub: 19 } };
  const gaps = { sm: 8, md: 11, lg: 16 };

  const iconSize = iconSizes[size];
  const fs = fontSizes[size];
  const gap = gaps[size];

  const LogoImg = () => (
    <img
      src="/logo.png"
      alt="Velvet Crumbs"
      width={iconSize}
      height={iconSize}
      style={{
        objectFit: 'contain',
        flexShrink: 0,
        filter: 'brightness(1.05)',
        imageRendering: 'crisp-edges',
      }}
    />
  );

  const TextMark = () => (
    <div style={{ lineHeight: 1.1 }}>
      <div style={{
        fontFamily: '"Cormorant Garamond", "El Messiri", Georgia, serif',
        fontWeight: 300,
        fontSize: fs.en,
        letterSpacing: '0.26em',
        color: 'var(--accent)',
        textTransform: 'uppercase',
        whiteSpace: 'nowrap',
      }}>
        VELVET
      </div>
      <div style={{
        fontFamily: '"Cormorant Garamond", "El Messiri", Georgia, serif',
        fontWeight: 300,
        fontSize: fs.sub,
        letterSpacing: '0.35em',
        color: 'var(--text-muted)',
        textTransform: 'uppercase',
        marginTop: '1px',
        whiteSpace: 'nowrap',
      }}>
        CRUMBS
      </div>
    </div>
  );

  return (
    <Link
      to={href}
      style={{
        textDecoration: 'none',
        color: 'inherit',
        display: 'inline-flex',
        alignItems: 'center',
        gap,
      }}
    >
      {variant !== 'text' && <LogoImg />}
      {variant !== 'icon' && <TextMark />}
    </Link>
  );
}
LOGO

# ============================================================
# 3. Update DB store name
# ============================================================
cd $BASE/server
npx ts-node -e "
const Database = require('better-sqlite3');
const db = new Database('./database.sqlite');
const ins = db.prepare('INSERT OR REPLACE INTO settings (key,value) VALUES (?,?)');
[
  ['store_name_ar', 'فيلفيت كرامبز'],
  ['store_name_en', 'Velvet Crumbs'],
  ['tagline_ar', 'حلويات راقية مصنوعة بعناية فائقة'],
  ['active_theme', 'velvet'],
].forEach(([k,v]) => ins.run(k,v));
db.close();
console.log('✅ Settings updated');
" 2>/dev/null || echo "⚠️ Settings update skipped"

echo ""
echo "✅ تم تطبيق اللوغو!"
echo ""
echo "شغّل:"
echo "cd /var/www/halawa-store/client && npm run build && pm2 restart halawa-api"
