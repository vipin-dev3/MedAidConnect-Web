'use client';

import React, { useState } from 'react';
import Link from 'next/link';
import { useAuth } from '@/context/AuthContext';
import { getDashboardPath, getRoleLabel } from '@/lib/auth-utils';
import {
  HeartHandshake,
  ShieldCheck,
  LogIn,
  User as UserIcon,
  LogOut,
  Menu,
  X,
  LayoutDashboard,
  ArrowRight,
} from 'lucide-react';
import AuthModal from './AuthModal';

export default function Navbar() {
  const { user, logout } = useAuth();
  const [authModalOpen, setAuthModalOpen] = useState(false);
  const [mobileMenuOpen, setMobileMenuOpen] = useState(false);

  const dashboardPath = user ? getDashboardPath(user.role) : '/';
  const roleName = user ? getRoleLabel(user.role) : '';

  return (
    <>
      <header className="sticky top-0 z-50 glass-panel border-b border-black/[0.06] backdrop-blur-md bg-white/90">
        <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 h-20 flex items-center justify-between">
          {/* Brand Logo */}
          <Link href="/" className="flex items-center gap-3 group">
            <div className="w-11 h-11 rounded-2xl gold-gradient flex items-center justify-center text-white shadow-md shadow-amber-500/20 group-hover:scale-105 transition-transform duration-200">
              <HeartHandshake className="w-6 h-6" />
            </div>
            <div>
              <span className="text-xl sm:text-2xl font-black tracking-tight text-neutral-900 group-hover:text-amber-700 transition-colors">
                MedAid<span className="text-amber-600">Connect</span>
              </span>
              <p className="text-[10px] font-bold text-neutral-400 uppercase tracking-wider hidden sm:block">
                Zero-Misuse Emergency Healthcare
              </p>
            </div>
          </Link>

          {/* Desktop Navigation Links */}
          <nav className="hidden lg:flex items-center gap-7 font-semibold text-xs text-neutral-700 uppercase tracking-wider">
            <Link href="/" className="hover:text-amber-600 transition-colors">
              Home
            </Link>
            <Link href="/emergencies" className="hover:text-amber-600 transition-colors">
              Emergency Cases
            </Link>
            <Link href="/#pool" className="hover:text-amber-600 transition-colors">
              Medical Pool
            </Link>
            <Link href="/about" className="hover:text-amber-600 transition-colors">
              About Platform
            </Link>
            <Link href="/contact" className="hover:text-amber-600 transition-colors">
              Contact & Support
            </Link>
          </nav>

          {/* Auth State & Action Button */}
          <div className="hidden md:flex items-center gap-3">
            {user ? (
              <div className="flex items-center gap-2.5">
                <Link
                  href={dashboardPath}
                  className="flex items-center gap-2 px-4 py-2 rounded-xl gold-gradient text-white font-bold text-xs shadow-md shadow-amber-500/20 hover:shadow-lg transition-all"
                >
                  <LayoutDashboard className="w-4 h-4" />
                  <span>Go to {user.role.replace('_', ' ')} Dashboard</span>
                </Link>

                <div className="px-3 py-1.5 rounded-xl bg-neutral-100 border border-neutral-200/80 flex items-center gap-2">
                  <div className="w-6 h-6 rounded-full bg-amber-500/20 text-amber-800 font-black text-[11px] flex items-center justify-center">
                    {user.username.slice(0, 1).toUpperCase()}
                  </div>
                  <span className="text-xs font-bold text-neutral-800">
                    {user.username}
                  </span>
                </div>

                <button
                  onClick={logout}
                  className="p-2 text-neutral-400 hover:text-red-600 rounded-xl hover:bg-neutral-100 transition-colors"
                  title="Sign Out"
                >
                  <LogOut className="w-4 h-4" />
                </button>
              </div>
            ) : (
              <button
                onClick={() => setAuthModalOpen(true)}
                className="flex items-center gap-2 px-5 py-2.5 rounded-xl gold-gradient text-white font-bold text-xs shadow-md shadow-amber-600/20 hover:shadow-lg transition-all"
              >
                <LogIn className="w-4 h-4" />
                Sign In / Register
              </button>
            )}
          </div>

          {/* Mobile Menu Button */}
          <button
            onClick={() => setMobileMenuOpen(!mobileMenuOpen)}
            className="lg:hidden p-2 text-neutral-600 hover:text-neutral-900"
          >
            {mobileMenuOpen ? <X className="w-6 h-6" /> : <Menu className="w-6 h-6" />}
          </button>
        </div>

        {/* Mobile Dropdown */}
        {mobileMenuOpen && (
          <div className="lg:hidden bg-white border-b border-neutral-200 px-6 py-4 space-y-3 font-semibold text-xs">
            <Link
              href="/"
              onClick={() => setMobileMenuOpen(false)}
              className="block text-neutral-700 py-1.5"
            >
              Home
            </Link>
            <Link
              href="/emergencies"
              onClick={() => setMobileMenuOpen(false)}
              className="block text-neutral-700 py-1.5"
            >
              Emergency Cases
            </Link>
            <Link
              href="/#pool"
              onClick={() => setMobileMenuOpen(false)}
              className="block text-neutral-700 py-1.5"
            >
              Medical Pool
            </Link>
            <Link
              href="/about"
              onClick={() => setMobileMenuOpen(false)}
              className="block text-neutral-700 py-1.5"
            >
              About Platform
            </Link>
            <Link
              href="/contact"
              onClick={() => setMobileMenuOpen(false)}
              className="block text-neutral-700 py-1.5"
            >
              Contact & Support
            </Link>

            <div className="pt-3 border-t border-neutral-100">
              {user ? (
                <div className="space-y-2">
                  <Link
                    href={dashboardPath}
                    onClick={() => setMobileMenuOpen(false)}
                    className="w-full py-2.5 gold-gradient text-white rounded-xl font-bold flex items-center justify-center gap-2"
                  >
                    <LayoutDashboard className="w-4 h-4" />
                    Enter {user.role.replace('_', ' ')} Dashboard
                  </Link>
                  <button
                    onClick={() => {
                      logout();
                      setMobileMenuOpen(false);
                    }}
                    className="w-full text-red-600 py-2 text-center font-bold"
                  >
                    Sign Out
                  </button>
                </div>
              ) : (
                <button
                  onClick={() => {
                    setMobileMenuOpen(false);
                    setAuthModalOpen(true);
                  }}
                  className="w-full py-2.5 gold-gradient text-white rounded-xl font-bold"
                >
                  Sign In / Register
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
