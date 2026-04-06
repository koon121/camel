import { Link } from 'react-router-dom';

interface Props {
  size?: 'xs' | 'sm' | 'md' | 'lg' | 'xl';
  variant?: 'full' | 'icon' | 'text';
  href?: string;
}

function CupcakeSVG({ size }: { size: number }) {
  return (
    <svg
      width={size}
      height={size}
      viewBox="0 0 120 140"
      fill="none"
      xmlns="http://www.w3.org/2000/svg"
      style={{ flexShrink: 0, display: 'block' }}
    >
      {/* ── FROSTING FILL (light cream) ── */}
      <path
        d="M18 72
           C14 56 16 42 24 32
           C30 22 40 16 60 16
           C80 16 90 22 96 32
           C104 42 106 56 102 72 Z"
        fill="var(--accent)"
        opacity="0.12"
      />

      {/* ── CUP BODY FILL ── */}
      <path
        d="M24 72 L30 108 Q36 118 60 118 Q84 118 90 108 L96 72 Z"
        fill="var(--accent)"
        opacity="0.08"
      />

      {/* ── CUP wrapper ── */}
      <path
        d="M24 72 L30 108 Q36 118 60 118 Q84 118 90 108 L96 72 Z"
        stroke="var(--accent)"
        strokeWidth="2"
        strokeLinejoin="round"
        fill="none"
      />

      {/* Vertical pleats on cup */}
      <line x1="36" y1="74" x2="32" y2="114" stroke="var(--accent)" strokeWidth="0.8" opacity="0.4"/>
      <line x1="48" y1="72" x2="46" y2="116" stroke="var(--accent)" strokeWidth="0.8" opacity="0.4"/>
      <line x1="60" y1="72" x2="60" y2="117" stroke="var(--accent)" strokeWidth="0.8" opacity="0.4"/>
      <line x1="72" y1="72" x2="74" y2="116" stroke="var(--accent)" strokeWidth="0.8" opacity="0.4"/>
      <line x1="84" y1="74" x2="88" y2="114" stroke="var(--accent)" strokeWidth="0.8" opacity="0.4"/>

      {/* Top edge of cup */}
      <path d="M24 72 Q60 66 96 72" stroke="var(--accent)" strokeWidth="1.2" fill="none" opacity="0.6"/>

      {/* ── CAKE BODY (between cup & frosting) ── */}
      <path
        d="M20 72 Q18 58 22 52 Q36 44 60 44 Q84 44 98 52 Q102 58 100 72 Z"
        stroke="var(--accent)"
        strokeWidth="2"
        strokeLinejoin="round"
        fill="none"
      />

      {/* ── FROSTING LAYER 1 (wide base) ── */}
      <path
        d="M22 52
           Q18 38 26 28
           Q36 16 60 16
           Q84 16 94 28
           Q102 38 98 52"
        stroke="var(--accent)"
        strokeWidth="2.2"
        fill="none"
        strokeLinecap="round"
      />

      {/* ── FROSTING LAYER 2 ── */}
      <path
        d="M34 28
           Q28 14 38 6
           Q46 0 60 0
           Q74 0 82 6
           Q92 14 86 28"
        stroke="var(--accent)"
        strokeWidth="2"
        fill="none"
        strokeLinecap="round"
      />

      {/* ── FROSTING LAYER 3 (narrow top) ── */}
      <path
        d="M44 6
           Q40 -6 50 -12
           Q54 -16 60 -16
           Q66 -16 70 -12
           Q80 -6 76 6"
        stroke="var(--accent)"
        strokeWidth="1.8"
        fill="none"
        strokeLinecap="round"
      />

      {/* Peak tip */}
      <path
        d="M52 -12 Q56 -20 60 -22 Q64 -20 68 -12"
        stroke="var(--accent)"
        strokeWidth="1.5"
        fill="none"
        strokeLinecap="round"
      />

      {/* ── CHERRY ON TOP ── */}
      <circle cx="60" cy="-26" r="5" stroke="var(--accent)" strokeWidth="1.8" fill="var(--accent)" opacity="0.3"/>
      <circle cx="60" cy="-26" r="5" stroke="var(--accent)" strokeWidth="1.8" fill="none"/>
      {/* Cherry stem */}
      <path d="M60 -21 Q63 -16 60 -14" stroke="var(--accent)" strokeWidth="1.2" fill="none" strokeLinecap="round"/>

      {/* ── SPRINKLE DOTS on frosting ── */}
      <circle cx="36" cy="40" r="2.5" fill="var(--accent)" opacity="0.7"/>
      <circle cx="84" cy="40" r="2.5" fill="var(--accent)" opacity="0.7"/>
      <circle cx="44" cy="16" r="2"   fill="var(--accent)" opacity="0.6"/>
      <circle cx="76" cy="16" r="2"   fill="var(--accent)" opacity="0.6"/>
      <circle cx="50" cy="4"  r="1.8" fill="var(--accent)" opacity="0.55"/>
      <circle cx="70" cy="4"  r="1.8" fill="var(--accent)" opacity="0.55"/>
      <circle cx="30" cy="56" r="2.2" fill="var(--accent)" opacity="0.5"/>
      <circle cx="90" cy="56" r="2.2" fill="var(--accent)" opacity="0.5"/>
    </svg>
  );
}

export default function BrandLogo({ size = 'md', variant = 'full', href = '/' }: Props) {
  const iconSizes = { xs: 28, sm: 34, md: 46, lg: 60, xl: 84 };
  const textSizes = {
    xs: { main: 11, sub: 8,  gap: 7  },
    sm: { main: 13, sub: 10, gap: 8  },
    md: { main: 17, sub: 12, gap: 10 },
    lg: { main: 22, sub: 15, gap: 13 },
    xl: { main: 30, sub: 21, gap: 18 },
  };

  const iconSize = iconSizes[size];
  const ts = textSizes[size];

  return (
    <Link
      to={href}
      style={{ textDecoration: 'none', color: 'inherit', display: 'inline-flex', alignItems: 'center', gap: ts.gap }}
    >
      {variant !== 'text' && <CupcakeSVG size={iconSize} />}

      {variant !== 'icon' && (
        <div style={{ lineHeight: 1.15, userSelect: 'none' }}>
          <div style={{
            fontFamily: '"Cormorant Garamond", "El Messiri", Georgia, serif',
            fontWeight: 300,
            fontSize: ts.main,
            letterSpacing: '0.28em',
            color: 'var(--accent)',
            textTransform: 'uppercase',
            whiteSpace: 'nowrap',
          }}>
            VELVET
          </div>
          <div style={{
            fontFamily: '"Cormorant Garamond", "El Messiri", Georgia, serif',
            fontWeight: 300,
            fontSize: ts.sub,
            letterSpacing: '0.38em',
            color: 'var(--text-muted)',
            textTransform: 'uppercase',
            whiteSpace: 'nowrap',
          }}>
            CRUMBS
          </div>
        </div>
      )}
    </Link>
  );
}
