export interface Product {
  id: number;
  name_ar: string;
  name_en: string;
  description_ar?: string;
  description_en?: string;
  price: number;
  category_id: number;
  category_name_ar?: string;
  category_name_en?: string;
  category_icon?: string;
  image_path?: string;
  badge?: string | null;
  in_stock: number;
  featured: number;
  created_at?: string;
}

export interface Category {
  id: number;
  name_ar: string;
  name_en: string;
  icon: string;
  sort_order: number;
  product_count?: number;
}

export interface CartItem {
  product: Product;
  quantity: number;
}

export interface StoreSettings {
  store_name_ar?: string;
  store_name_en?: string;
  tagline_ar?: string;
  tagline_en?: string;
  whatsapp?: string;
  phone?: string;
  instagram?: string;
  snapchat?: string;
  address_ar?: string;
  working_hours_ar?: string;
  maps_url?: string;
  active_theme?: string;
  logo_path?: string;
}

export interface Message {
  id: number;
  name: string;
  phone: string;
  message: string;
  read: number;
  created_at: string;
}

export interface Order {
  id: number;
  customer_name: string;
  customer_phone: string;
  items_json: string;
  total: number;
  status: string;
  created_at: string;
}

export type Theme = 'gold' | 'turquoise' | 'rose';
