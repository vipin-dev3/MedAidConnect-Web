import axios, { isAxiosError } from 'axios';

const getApiBaseUrl = () => {
  const raw = process.env.NEXT_PUBLIC_API_URL || 'http://127.0.0.1:8000/api';
  const trimmed = raw.trim().replace(/\/+$/, '');
  return trimmed.endsWith('/api') ? trimmed : `${trimmed}/api`;
};

export const API_BASE_URL = getApiBaseUrl();

export function getApiErrorMessage(err: unknown, fallback: string): string {
  if (isAxiosError(err)) {
    const data = err.response?.data as Record<string, unknown> | undefined;
    if (typeof data?.detail === 'string') return data.detail;
    if (typeof data?.error === 'string') return data.error;
    if (data && Object.keys(data).length > 0) return JSON.stringify(data);
  }
  if (err instanceof Error && err.message) return err.message;
  return fallback;
}

export const api = axios.create({
  baseURL: API_BASE_URL,
  headers: {
    'Content-Type': 'application/json',
  },
});

// Attach JWT access token automatically
api.interceptors.request.use((config) => {
  if (typeof window !== 'undefined') {
    const token = localStorage.getItem('mac_access_token');
    if (token) {
      config.headers.Authorization = `Bearer ${token}`;
    }
  }
  return config;
});

// Auto refresh on 401
api.interceptors.response.use(
  (response) => response,
  async (error) => {
    const originalRequest = error.config;
    if (error.response?.status === 401 && !originalRequest._retry) {
      originalRequest._retry = true;
      if (typeof window !== 'undefined') {
        const refresh = localStorage.getItem('mac_refresh_token');
        if (refresh) {
          try {
            const { data } = await axios.post(`${API_BASE_URL}/refresh/`, { refresh });
            localStorage.setItem('mac_access_token', data.access);
            originalRequest.headers.Authorization = `Bearer ${data.access}`;
            return api(originalRequest);
          } catch {
            localStorage.removeItem('mac_access_token');
            localStorage.removeItem('mac_refresh_token');
            localStorage.removeItem('mac_user');
          }
        }
      }
    }
    return Promise.reject(error);
  }
);
