import axios from 'axios'

const API_URL = process.env.NEXT_PUBLIC_API_URL || 'http://localhost:8080'

export const api = axios.create({
  baseURL: API_URL,
  headers: {
    'Content-Type': 'application/json',
  },
})

// Request interceptor - Add JWT token to requests
api.interceptors.request.use(
  (config) => {
    const token = localStorage.getItem('token')
    if (token) {
      config.headers.Authorization = `Bearer ${token}`
    }
    return config
  },
  (error) => {
    return Promise.reject(error)
  }
)

// Response interceptor - Handle errors
api.interceptors.response.use(
  (response) => response,
  (error) => {
    if (error.response?.status === 401) {
      localStorage.removeItem('token')
      localStorage.removeItem('user')
      window.location.href = '/login'
    }
    return Promise.reject(error)
  }
)

// Auth API
export const authApi = {
  register: (data: {
    username: string
    email: string
    password: string
    firstName: string
    lastName: string
    phoneNumber?: string
  }) => api.post('/api/auth/register', data),
  
  login: (data: { email: string; password: string }) =>
    api.post('/api/auth/login', data),
}

// User API
export const userApi = {
  getProfile: () => api.get('/api/users/me'),
  
  updateProfile: (data: {
    username?: string
    email?: string
    firstName?: string
    lastName?: string
    phoneNumber?: string
  }) => api.put('/api/users/me', data),
}

// Product API
export const productApi = {
  getAll: (params?: { page?: number; size?: number }) =>
    api.get('/api/products', { params }),
  
  getById: (id: number) => api.get(`/api/products/${id}`),
  
  create: (data: {
    name: string
    description: string
    price: number
    stock: number
    category: string
    brand?: string
    imageUrl?: string
  }) => api.post('/api/products', data),
  
  update: (id: number, data: Partial<{
    name: string
    description: string
    price: number
    stock: number
    category: string
    brand: string
    imageUrl: string
  }>) => api.put(`/api/products/${id}`, data),
  
  search: (keyword: string) =>
    api.get('/api/products/search', { params: { keyword } }),
  
  getByCategory: (category: string) =>
    api.get(`/api/products/category/${category}`),
}

// Inventory API
export const inventoryApi = {
  getByProductId: (productId: number) =>
    api.get(`/api/inventory/product/${productId}`),
  
  checkAvailability: (productId: number, quantity: number) =>
    api.get('/api/inventory/check', { params: { productId, quantity } }),
  
  create: (data: {
    productId: number
    quantity: number
    warehouseLocation?: string
  }) => api.post('/api/inventory', data),
  
  reserve: (data: { productId: number; quantity: number }) =>
    api.post('/api/inventory/reserve', data),
  
  release: (data: { productId: number; quantity: number }) =>
    api.post('/api/inventory/release', data),
}

// Order API
export const orderApi = {
  create: (data: {
    userId: number
    items: Array<{ productId: number; quantity: number }>
    shippingAddress: string
    notes?: string
  }) => api.post('/api/orders', data),
  
  getById: (id: number) => api.get(`/api/orders/${id}`),
  
  getByUserId: (userId: number) =>
    api.get(`/api/orders/user/${userId}`),
  
  updateStatus: (id: number, status: string) =>
    api.patch(`/api/orders/${id}/status`, { status }),
  
  cancel: (id: number) => api.post(`/api/orders/${id}/cancel`),
}

export default api
