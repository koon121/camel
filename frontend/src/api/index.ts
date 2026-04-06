import axios from 'axios';
import { useAuthStore } from '../store/authStore';

const api = axios.create({
  baseURL: '/api',
  headers: { 'Content-Type': 'application/json' },
});

// Add auth header for admin requests
api.interceptors.request.use((config) => {
  const token = useAuthStore.getState().token;
  if (token && config.url?.startsWith('/admin')) {
    config.headers.Authorization = `Bearer ${token}`;
  }
  return config;
});

api.interceptors.response.use(
  (res) => res,
  (err) => {
    if (err.response?.status === 401 && window.location.pathname.startsWith('/admin')) {
      useAuthStore.getState().logout();
      window.location.href = '/admin/login';
    }
    return Promise.reject(err);
  }
);

export default api;

// Public API
export const publicApi = {
  getProducts: (params?: Record<string, string>) => api.get('/products', { params }),
  getProduct: (id: number) => api.get(`/products/${id}`),
  getCategories: () => api.get('/categories'),
  getSettings: () => api.get('/settings/public'),
  sendMessage: (data: { name: string; phone: string; message: string }) => api.post('/messages', data),
  createOrder: (data: { customer_name: string; customer_phone: string; items: unknown[]; total: number }) =>
    api.post('/orders', data),
};

// Admin API
export const adminApi = {
  login: (username: string, password: string) => api.post('/admin/login', { username, password }),
  getStats: () => api.get('/admin/stats'),

  // Products
  getProducts: () => api.get('/admin/products'),
  createProduct: (data: FormData | Record<string, unknown>) => api.post('/admin/products', data),
  updateProduct: (id: number, data: Record<string, unknown>) => api.put(`/admin/products/${id}`, data),
  deleteProduct: (id: number) => api.delete(`/admin/products/${id}`),

  // Categories
  getCategories: () => api.get('/admin/categories'),
  createCategory: (data: Record<string, unknown>) => api.post('/admin/categories', data),
  updateCategory: (id: number, data: Record<string, unknown>) => api.put(`/admin/categories/${id}`, data),
  deleteCategory: (id: number) => api.delete(`/admin/categories/${id}`),

  // Settings
  getSettings: () => api.get('/admin/settings'),
  updateSettings: (data: Record<string, string>) => api.put('/admin/settings', data),

  // Messages
  getMessages: () => api.get('/admin/messages'),
  markMessage: (id: number, read: boolean) => api.patch(`/admin/messages/${id}`, { read }),
  deleteMessage: (id: number) => api.delete(`/admin/messages/${id}`),

  // Orders
  getOrders: (status?: string) => api.get('/admin/orders', { params: status ? { status } : {} }),
  updateOrderStatus: (id: number, status: string) => api.patch(`/admin/orders/${id}`, { status }),
  deleteOrder: (id: number) => api.delete(`/admin/orders/${id}`),

  // Upload
  uploadImage: (file: File) => {
    const form = new FormData();
    form.append('image', file);
    return api.post('/admin/upload', form, { headers: { 'Content-Type': 'multipart/form-data' } });
  },
};
