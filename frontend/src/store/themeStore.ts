import { create } from 'zustand';
import { Theme } from '../types';

interface ThemeStore {
  theme: Theme;
  setTheme: (theme: Theme) => void;
}

export const useThemeStore = create<ThemeStore>((set) => ({
  theme: 'gold',
  setTheme: (theme) => {
    set({ theme });
    document.documentElement.setAttribute('data-theme', theme === 'gold' ? 'gold' : theme === 'turquoise' ? 'turquoise' : 'rose');
  },
}));

export const themeConfig = {
  gold: {
    name: 'الذهبي الملكي',
    nameEn: 'Royal Gold',
    bg: '#0a0608',
    accent: '#D4AF37',
    accent2: '#8B1A1A',
    gradient: 'from-yellow-900/50 to-red-950/50',
    heroGradient: 'from-yellow-400/20 via-transparent to-red-900/20',
  },
  turquoise: {
    name: 'الفيروزي الهادئ',
    nameEn: 'Calm Turquoise',
    bg: '#030d1a',
    accent: '#00BCD4',
    accent2: '#1a6b3a',
    gradient: 'from-cyan-900/50 to-emerald-950/50',
    heroGradient: 'from-cyan-400/20 via-transparent to-emerald-900/20',
  },
  rose: {
    name: 'الوردي العربي',
    nameEn: 'Arabian Rose',
    bg: '#0d0510',
    accent: '#E91E63',
    accent2: '#C9A84C',
    gradient: 'from-pink-900/50 to-purple-950/50',
    heroGradient: 'from-pink-400/20 via-transparent to-purple-900/20',
  },
};
