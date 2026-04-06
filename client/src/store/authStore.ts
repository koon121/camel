import { create } from 'zustand';
import { persist } from 'zustand/middleware';

export interface User {
  id: number;
  name: string;
  email: string;
  phone?: string;
  city?: string;
  address?: string;
  role: 'admin' | 'customer';
}

interface AuthStore {
  user: User | null;
  token: string | null;
  isAdmin: () => boolean;
  isLoggedIn: () => boolean;
  login: (token: string, user: User) => void;
  logout: () => void;
  updateUser: (user: Partial<User>) => void;
}

export const useAuthStore = create<AuthStore>()(
  persist(
    (set, get) => ({
      user: null,
      token: null,
      isAdmin: () => get().user?.role === 'admin',
      isLoggedIn: () => !!get().token,
      login: (token, user) => {
        localStorage.setItem('auth_token', token);
        if (user.role === 'admin') {
          localStorage.setItem('admin_token', token);
          localStorage.setItem('admin_username', user.name);
        }
        set({ token, user });
      },
      logout: () => {
        localStorage.removeItem('auth_token');
        localStorage.removeItem('admin_token');
        localStorage.removeItem('admin_username');
        set({ token: null, user: null });
      },
      updateUser: (updates) => set(s => ({ user: s.user ? { ...s.user, ...updates } : null })),
    }),
    { name: 'auth-store', partialize: s => ({ token: s.token, user: s.user }) }
  )
);
