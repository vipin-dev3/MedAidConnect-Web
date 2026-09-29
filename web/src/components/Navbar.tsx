'use client';

import React, { useState } from 'react';
import Link from 'next/link';
import { useAuth } from '@/context/AuthContext';
import { HeartHandshake, ShieldCheck, LogIn, User as UserIcon, LogOut, Menu, X } from 'lucide-react';
import AuthModal from './AuthModal';

export default function Navbar() {
  const { user, logout } = useAuth();
  const [authModalOpen, setAuthModalOpen] = useState(false);
  const [mobileMenuOpen, setMobileMenuOpen] = useState(false);

  return (
    <>
      <header className="sticky top-0 z-50 glass-panel border-b border-black/[0.06] backdrop-blur-md">
        <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 h-20 flex items-center justify-between">
          {/* Brand Logo */}
          <Link href="/" className="flex items-center gap-3 group">
            <div className="w-12 h-12 rounded-2xl gold-gradient flex items-center justify-center text-white shadow-md shadow-amber-500/20 group-hover:scale-105 transition-transform duration-200">
              <HeartHandshake className="w-7 h-7" />
            </div>
            <div>
              <span className="text-2xl font-extrabold tracking-tight text-neutral-900 group-hover:text-amber-700 transition-colors">
                MedAid<span className="text-amber-600">Connect</span>
              </span>
              <p className="text-[11px] font-medium text-neutral-500 hidden sm:block">
                Zero-Misuse Emergency Healthcare
              </p>
            </div>
          </Link>

          {/* Desktop Navigation Links */}
          <nav className="hidden md:flex items-center gap-8 font-medium text-sm text-neutral-700">
            <Link href="#emergencies" className="hover:text-amber-600 transition-colors">
              Active Emergencies
            </Link>
            <Link href="#pool" className="hover:text-amber-600 transition-colors">
              Medical Pool
            </Link>
            <Link href="#transparency" className="hover:text-amber-600 transition-colors flex items-center gap-1.5">
              <ShieldCheck className="w-4 h-4 text-emerald-600" />
              Audit Ledger
            </Link>
          </nav>

          {/* Auth State & Action Button */}
          <div className="hidden md:flex items-center gap-4">
            {user ? (
              <div className="flex items-center gap-3">
                <div className="px-4 py-2 rounded-xl bg-amber-50 border border-amber-200/60 flex items-center gap-2">
                  <UserIcon className="w-4 h-4 text-amber-700" />
                  <span className="text-xs font-bold text-amber-900">
                    {user.username} ({user.role})
                  </span>
                </div>
                <button
                  onClick={logout}
                  className="p-2 text-neutral-500 hover:text-red-600 rounded-xl hover:bg-neutral-100 transition-colors"
                  title="Logout"
                >
                  <LogOut className="w-5 h-5" />
                </button>
              </div>
            ) : (
              <button
                onClick={() => setAuthModalOpen(true)}
                className="flex items-center gap-2 px-5 py-2.5 rounded-xl bg-amber-600 hover:bg-amber-700 text-white font-semibold text-sm shadow-md shadow-amber-600/20 hover:shadow-lg transition-all duration-200"
              >
                <LogIn className="w-4 h-4" />
                Sign In
              </button>
            )}
          </div>

          {/* Mobile Menu Button */}
          <button
            onClick={() => setMobileMenuOpen(!mobileMenuOpen)}
            className="md:hidden p-2 text-neutral-600 hover:text-neutral-900"
          >
            {mobileMenuOpen ? <X className="w-6 h-6" /> : <Menu className="w-6 h-6" />}
          </button>
        </div>

        {/* Mobile Dropdown */}
        {mobileMenuOpen && (
          <div className="md:hidden bg-white border-b border-neutral-200 px-6 py-4 space-y-3">
            <Link
              href="#emergencies"
              onClick={() => setMobileMenuOpen(false)}
              className="block text-neutral-700 font-medium py-2"
            >
              Active Emergencies
            </Link>
            <Link
              href="#pool"
              onClick={() => setMobileMenuOpen(false)}
              className="block text-neutral-700 font-medium py-2"
            >
              Medical Pool
            </Link>
            <Link
              href="#transparency"
              onClick={() => setMobileMenuOpen(false)}
              className="block text-neutral-700 font-medium py-2"
            >
              Audit Ledger
            </Link>
            <div className="pt-2 border-t border-neutral-100">
              {user ? (
                <div className="flex items-center justify-between py-2">
                  <span className="text-sm font-bold text-neutral-800">
                    {user.username} ({user.role})
                  </span>
                  <button onClick={logout} className="text-red-600 text-sm font-semibold">
                    Logout
                  </button>
                </div>
              ) : (
                <button
                  onClick={() => {
                    setMobileMenuOpen(false);
                    setAuthModalOpen(true);
                  }}
                  className="w-full py-3 bg-amber-600 text-white rounded-xl font-semibold text-sm shadow"
                >
                  Sign In
                </button>
              )}
            </div>
          </div>
        )}
      </header>

      {/* Auth Modal */}
      <AuthModal isOpen={authModalOpen} onClose={() => setAuthModalOpen(false)} />
    </>
  );
}
