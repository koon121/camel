import type { Config } from 'tailwindcss';
export default {
  content: ['./index.html', './src/**/*.{js,ts,jsx,tsx}'],
  theme: {
    extend: {
      colors: {
        accent: 'var(--accent)',
        'bg-deep': 'var(--bg-deep)',
        'bg-mid': 'var(--bg-mid)',
      },
      fontFamily: {
        display: ['"El Messiri"', 'serif'],
        arabic: ['Tajawal', 'sans-serif'],
      },
      backdropBlur: { xl: '20px' }
    }
  },
  plugins: []
} satisfies Config;
