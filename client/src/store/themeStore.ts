import { create } from 'zustand';

export type Theme = string;

interface ThemeStore {
  theme: Theme;
  setTheme: (t: Theme) => void;
}

function applyTheme(theme: string) {
  try {
    const el = document.documentElement;
    el.className = el.className
      .split(' ')
      .filter(c => !c.startsWith('theme-'))
      .join(' ');
    if (theme && theme !== 'velvet') {
      el.classList.add(`theme-${theme}`);
    }
  } catch {}
}

const saved = localStorage.getItem('theme') || 'velvet';
applyTheme(saved);

export const useThemeStore = create<ThemeStore>((set) => ({
  theme: saved,
  setTheme: (theme) => {
    applyTheme(theme);
    localStorage.setItem('theme', theme);
    set({ theme });
  }
}));
