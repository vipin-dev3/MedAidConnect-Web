'use client';

import React, { createContext, useContext, useState, useEffect } from 'react';
import { User } from '@/types';
import { api } from '@/lib/api';

interface AuthContextType {
  user: User | null;
  loading: boolean;
  login: (username: string, password: string) => Promise<User>;
  loginWithGoogle: (token: string) => Promise<User>;
  logout: () => void;
  refreshProfile: () => Promise<void>;
}

const AuthContext = createContext<AuthContextType | undefined>(undefined);

export function AuthProvider({ children }: { children: React.ReactNode }) {
  const [user, setUser] = useState<User | null>(null);
  const [loading, setLoading] = useState(true);

  const refreshProfile = async () => {
    try {
      const token = localStorage.getItem('mac_access_token');
      if (!token) {
        setUser(null);
        setLoading(false);
        return;
      }
      const res = await api.get('/profile/');
      setUser(res.data);
      localStorage.setItem('mac_user', JSON.stringify(res.data));
    } catch (err) {
      setUser(null);
      localStorage.removeItem('mac_access_token');
      localStorage.removeItem('mac_refresh_token');
      localStorage.removeItem('mac_user');
    } finally {
      setLoading(false);
    }
  };

  useEffect(() => {
    refreshProfile();
  }, []);

  const login = async (username: string, password: string): Promise<User> => {
    const res = await api.post('/login/', { username, password });
    localStorage.setItem('mac_access_token', res.data.access);
    localStorage.setItem('mac_refresh_token', res.data.refresh);
    
    // Fetch profile
    const profileRes = await api.get('/profile/');
    setUser(profileRes.data);
    localStorage.setItem('mac_user', JSON.stringify(profileRes.data));
    return profileRes.data;
  };

  const loginWithGoogle = async (token: string): Promise<User> => {
    const res = await api.post('/login/google/', { token });
    localStorage.setItem('mac_access_token', res.data.access);
    localStorage.setItem('mac_refresh_token', res.data.refresh);

    const profileRes = await api.get('/profile/');
    setUser(profileRes.data);
    localStorage.setItem('mac_user', JSON.stringify(profileRes.data));
    return profileRes.data;
  };

  const logout = () => {
    localStorage.removeItem('mac_access_token');
    localStorage.removeItem('mac_refresh_token');
    localStorage.removeItem('mac_user');
    setUser(null);
  };

  return (
    <AuthContext.Provider value={{ user, loading, login, loginWithGoogle, logout, refreshProfile }}>
      {children}
    </AuthContext.Provider>
  );
}

export function useAuth() {
  const context = useContext(AuthContext);
  if (!context) {
    throw new Error('useAuth must be used within an AuthProvider');
  }
  return context;
}
