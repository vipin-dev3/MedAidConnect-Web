'use client';

import React, { useState } from 'react';
import { useAuth } from '@/context/AuthContext';
import { X, Lock, User, AlertCircle, CheckCircle, Hospital } from 'lucide-react';
import { motion, AnimatePresence } from 'framer-motion';

interface AuthModalProps {
  isOpen: boolean;
  onClose: () => void;
}

export default function AuthModal({ isOpen, onClose }: AuthModalProps) {
  const { login } = useAuth();
  const [username, setUsername] = useState('vipin_donor');
  const [password, setPassword] = useState('team@7');
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState<string | null>(null);
  const [success, setSuccess] = useState<string | null>(null);

  if (!isOpen) return null;

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    setError(null);
    setSuccess(null);
    setLoading(true);

    try {
      const user = await login(username.trim(), password.trim());
      setSuccess(`Welcome back, ${user.username}!`);
      setTimeout(() => {
        onClose();
      }, 1000);
    } catch (err: any) {
      setError(
        err.response?.data?.detail ||
        err.response?.data?.error ||
        'Invalid credentials. Please check username and password.'
      );
    } finally {
      setLoading(false);
    }
  };

  const setPreset = (u: string, p: string) => {
    setUsername(u);
    setPassword(p);
    setError(null);
  };

  return (
    <AnimatePresence>
      <div className="fixed inset-0 z-50 flex items-center justify-center p-4 bg-black/40 backdrop-blur-sm">
        <motion.div
          initial={{ opacity: 0, scale: 0.95, y: 10 }}
          animate={{ opacity: 1, scale: 1, y: 0 }}
          exit={{ opacity: 0, scale: 0.95, y: 10 }}
          className="relative w-full max-w-md bg-white rounded-3xl shadow-2xl border border-neutral-100 p-8 overflow-hidden"
        >
          {/* Close button */}
          <button
            onClick={onClose}
            className="absolute top-6 right-6 p-2 rounded-full text-neutral-400 hover:text-neutral-700 hover:bg-neutral-100 transition-colors"
          >
            <X className="w-5 h-5" />
          </button>

          <div className="text-center mb-6">
            <div className="w-14 h-14 rounded-2xl gold-gradient mx-auto mb-3 flex items-center justify-center text-white shadow-lg shadow-amber-500/25">
              <Lock className="w-7 h-7" />
            </div>
            <h3 className="text-2xl font-extrabold text-neutral-900 tracking-tight">
              Sign In to Account
            </h3>
            <p className="text-sm text-neutral-500 mt-1">
              Access your donor profile or administrative portal
            </p>
          </div>

          {/* Quick Demo Credentials Switcher */}
          <div className="mb-6 p-3 bg-amber-50/70 border border-amber-200/60 rounded-2xl">
            <span className="text-[11px] font-bold text-amber-800 uppercase tracking-wider block mb-2">
              ⚡ Quick Fill Test Accounts:
            </span>
            <div className="grid grid-cols-2 gap-2 text-xs">
              <button
                type="button"
                onClick={() => setPreset('vipin_donor', 'team@7')}
                className="py-1.5 px-2 bg-white rounded-lg border border-amber-200 text-amber-900 font-semibold hover:bg-amber-100/50 transition-colors text-left"
              >
                Donor: <span className="font-mono">vipin_donor</span>
              </button>
              <button
                type="button"
                onClick={() => setPreset('hospitaladmin', 'team@7')}
                className="py-1.5 px-2 bg-white rounded-lg border border-amber-200 text-amber-900 font-semibold hover:bg-amber-100/50 transition-colors text-left"
              >
                Hospital: <span className="font-mono">hospitaladmin</span>
              </button>
              <button
                type="button"
                onClick={() => setPreset('reviewadmin', 'team@7')}
                className="py-1.5 px-2 bg-white rounded-lg border border-amber-200 text-amber-900 font-semibold hover:bg-amber-100/50 transition-colors text-left"
              >
                Reviewer: <span className="font-mono">reviewadmin</span>
              </button>
              <button
                type="button"
                onClick={() => setPreset('superadmin', 'team@7')}
                className="py-1.5 px-2 bg-white rounded-lg border border-amber-200 text-amber-900 font-semibold hover:bg-amber-100/50 transition-colors text-left"
              >
                Admin: <span className="font-mono">superadmin</span>
              </button>
            </div>
          </div>

          {error && (
            <div className="mb-4 p-3 bg-red-50 border border-red-200 rounded-xl flex items-center gap-2.5 text-red-700 text-xs font-medium">
              <AlertCircle className="w-4 h-4 shrink-0" />
              <span>{error}</span>
            </div>
          )}

          {success && (
            <div className="mb-4 p-3 bg-emerald-50 border border-emerald-200 rounded-xl flex items-center gap-2.5 text-emerald-700 text-xs font-semibold">
              <CheckCircle className="w-4 h-4 shrink-0" />
              <span>{success}</span>
            </div>
          )}

          <form onSubmit={handleSubmit} className="space-y-4">
            <div>
              <label className="block text-xs font-bold text-neutral-700 uppercase tracking-wider mb-1.5">
                Username
              </label>
              <div className="relative">
                <User className="absolute left-3.5 top-1/2 -translate-y-1/2 w-4 h-4 text-neutral-400" />
                <input
                  type="text"
                  required
                  value={username}
                  onChange={(e) => setUsername(e.target.value)}
                  className="w-full pl-10 pr-4 py-3 bg-neutral-50 border border-neutral-200 rounded-xl text-sm focus:outline-none focus:ring-2 focus:ring-amber-500/20 focus:border-amber-500 transition-all"
                  placeholder="Enter username"
                />
              </div>
            </div>

            <div>
              <label className="block text-xs font-bold text-neutral-700 uppercase tracking-wider mb-1.5">
                Password
              </label>
              <div className="relative">
                <Lock className="absolute left-3.5 top-1/2 -translate-y-1/2 w-4 h-4 text-neutral-400" />
                <input
                  type="password"
                  required
                  value={password}
                  onChange={(e) => setPassword(e.target.value)}
                  className="w-full pl-10 pr-4 py-3 bg-neutral-50 border border-neutral-200 rounded-xl text-sm focus:outline-none focus:ring-2 focus:ring-amber-500/20 focus:border-amber-500 transition-all"
                  placeholder="Enter password"
                />
              </div>
            </div>

            <button
              type="submit"
              disabled={loading}
              className="w-full py-3.5 mt-2 bg-amber-600 hover:bg-amber-700 text-white font-bold rounded-xl shadow-lg shadow-amber-600/25 hover:shadow-xl transition-all duration-200 disabled:opacity-50 text-sm flex items-center justify-center gap-2"
            >
              {loading ? (
                <div className="w-5 h-5 border-2 border-white/30 border-t-white rounded-full animate-spin" />
              ) : (
                'Sign In to MedAidConnect'
              )}
            </button>
          </form>
        </motion.div>
      </div>
    </AnimatePresence>
  );
}
