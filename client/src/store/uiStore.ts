import { create } from 'zustand';
interface UIStore {
  authModalOpen: boolean;
  authModalTab: 'login' | 'register';
  openLogin: () => void;
  openRegister: () => void;
  closeAuth: () => void;
}
export const useUIStore = create<UIStore>((set) => ({
  authModalOpen: false,
  authModalTab: 'login',
  openLogin: () => set({ authModalOpen: true, authModalTab: 'login' }),
  openRegister: () => set({ authModalOpen: true, authModalTab: 'register' }),
  closeAuth: () => set({ authModalOpen: false }),
}));
