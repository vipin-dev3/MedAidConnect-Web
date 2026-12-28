'use client';

import React, { useState } from 'react';
import Link from 'next/link';
import { useAuth } from '@/context/AuthContext';
import { getDashboardPath } from '@/lib/auth-utils';
import {
  HeartHandshake,
  LogIn,
  LogOut,
  Menu,
  X,
  LayoutDashboard,
} from 'lucide-react';
import AuthModal from './AuthModal';
import ThemeToggle from './ThemeToggle';

export default function Navbar() {
  const { user, logout } = useAuth();
  const [authModalOpen, setAuthModalOpen] = useState(false);
  const [mobileMenuOpen, setMobileMenuOpen] = useState(false);

  const dashboardPath = user ? getDashboardPath(user.role) : '/';

  const navLinks = [
    { href: '/', label: 'Home' },
    { href: '/emergencies', label: 'Emergency Cases' },
    { href: '/#pool', label: 'Medical Pool' },
    { href: '/about', label: 'About Platform' },
    { href: '/contact', label: 'Contact & Support' },
  ];

  return (
    <>
      <header className="sticky top-0 z-50 glass-panel border-b border-black/[0.06] dark:border-[#262B36] bg-white/92 dark:bg-[#0B0D11]/90 safe-top-header">
        <div className="max-w-7xl mx-auto px-3.5 sm:px-6 lg:px-8 min-h-[72px] sm:min-h-[80px] flex items-center justify-between gap-2">
          {/* Brand Logo */}
          <Link href="/" className="flex items-center gap-2.5 sm:gap-3 group min-h-[44px] min-w-0">
            <div className="w-9 h-9 sm:w-11 sm:h-11 rounded-2xl gold-gradient flex items-center justify-center text-white shadow-md shadow-amber-500/20 group-hover:scale-105 transition-transform duration-200 shrink-0">
              <HeartHandshake className="w-5 h-5 sm:w-6 sm:h-6" />
            </div>
            <div className="min-w-0">
              <span className="text-base sm:text-2xl font-black tracking-tight text-neutral-900 dark:text-neutral-50 group-hover:text-amber-700 dark:group-hover:text-amber-300 transition-colors block whitespace-nowrap">
                MedAid<span className="text-amber-600 dark:text-amber-400">Connect</span>
              </span>
              <p className="text-[10px] font-bold text-neutral-500 dark:text-neutral-400 uppercase tracking-wider hidden sm:block">
                Zero-Misuse Emergency Healthcare
              </p>
            </div>
          </Link>

          {/* Desktop Navigation Links */}
          <nav className="hidden lg:flex items-center gap-5 font-semibold text-xs text-neutral-700 dark:text-neutral-300 uppercase tracking-wider" aria-label="Main navigation">
            {navLinks.map((link) => (
              <Link
                key={link.href}
                href={link.href}
                className="min-h-[44px] px-2 flex items-center hover:text-amber-700 dark:hover:text-amber-300 transition-colors whitespace-nowrap"
              >
                {link.label}
              </Link>
            ))}
          </nav>

          {/* Tablet + Desktop Auth Actions & Mobile Hamburger */}
          <div className="flex items-center gap-2 shrink-0">
            <ThemeToggle />
            <div className="hidden md:flex items-center gap-2.5">
              {user ? (
                <>
                  <Link
                    href={dashboardPath}
                    className="min-h-[44px] flex items-center gap-2 px-4 py-2 rounded-xl gold-gradient text-white font-bold text-xs shadow-md shadow-amber-500/20 hover:shadow-lg transition-all whitespace-nowrap"
                  >
                    <LayoutDashboard className="w-4 h-4 shrink-0" />
                    <span>{user.role.replace('_', ' ')} Dashboard</span>
                  </Link>

                  <div className="min-h-[44px] px-3 rounded-xl bg-neutral-100 dark:bg-[#1B202C] border border-neutral-200/80 dark:border-[#2A303E] hidden xl:flex items-center gap-2">
                    <div className="w-6 h-6 rounded-full bg-amber-500/20 text-amber-800 dark:text-amber-300 font-black text-[11px] flex items-center justify-center">
                      {user.username.slice(0, 1).toUpperCase()}
                    </div>
                    <span className="text-xs font-bold text-neutral-800 dark:text-neutral-200">
                      {user.username}
                    </span>
                  </div>

                  <button
                    type="button"
                    onClick={logout}
                    className="min-w-[44px] min-h-[44px] flex items-center justify-center text-neutral-500 dark:text-neutral-400 hover:text-red-600 dark:hover:text-red-400 rounded-xl hover:bg-neutral-100 dark:hover:bg-[#1B202C] transition-colors"
                    title="Sign Out"
                    aria-label="Sign out"
                  >
                    <LogOut className="w-4 h-4" />
                  </button>
                </>
              ) : (
                <button
                  type="button"
                  onClick={() => setAuthModalOpen(true)}
                  className="min-h-[44px] flex items-center gap-2 px-5 py-2.5 rounded-xl gold-gradient text-white font-bold text-xs shadow-md shadow-amber-600/20 hover:shadow-lg transition-all whitespace-nowrap"
                >
                  <LogIn className="w-4 h-4" />
                  Sign In / Register
                </button>
              )}
            </div>

            {/* Compact mobile quick Sign In pill when logged out on < md */}
            {!user && (
              <button
                type="button"
                onClick={() => setAuthModalOpen(true)}
                className="md:hidden min-h-[44px] px-3 rounded-xl gold-gradient text-white font-bold text-xs shadow-sm flex items-center gap-1 whitespace-nowrap"
              >
                <LogIn className="w-3.5 h-3.5 shrink-0" />
                <span>Sign In</span>
              </button>
            )}

            {/* Mobile / Tablet Menu Button */}
            <button
              type="button"
              onClick={() => setMobileMenuOpen((prev) => !prev)}
              aria-expanded={mobileMenuOpen}
              aria-label={mobileMenuOpen ? 'Close navigation menu' : 'Open navigation menu'}
              className="lg:hidden min-w-[44px] min-h-[44px] rounded-xl text-neutral-700 dark:text-neutral-200 hover:text-neutral-950 dark:hover:text-white hover:bg-neutral-100 dark:hover:bg-[#1B202C] flex items-center justify-center transition-colors"
            >
              {mobileMenuOpen ? <X className="w-6 h-6" /> : <Menu className="w-6 h-6" />}
            </button>
          </div>
        </div>

        {/* Mobile / Tablet Collapsible Navigation Drawer */}
        {mobileMenuOpen && (
          <div className="lg:hidden bg-white dark:bg-[#131720] border-t border-neutral-200/80 dark:border-[#262B36] px-4 py-4 space-y-1.5 font-semibold text-sm max-h-[calc(100svh-4.5rem)] overflow-y-auto overscroll-contain safe-bottom-sheet">
            {navLinks.map((link) => (
              <Link
                key={link.href}
                href={link.href}
                onClick={() => setMobileMenuOpen(false)}
                className="flex items-center min-h-[44px] px-3 rounded-xl text-neutral-800 dark:text-neutral-200 hover:bg-neutral-50 dark:hover:bg-[#1B202C] hover:text-amber-700 dark:hover:text-amber-300 transition-colors"
              >
                {link.label}
              </Link>
            ))}

            <div className="pt-3 mt-2 border-t border-neutral-100 dark:border-[#262B36] space-y-2">
              {user ? (
                <>
                  <Link
                    href={dashboardPath}
                    onClick={() => setMobileMenuOpen(false)}
                    className="w-full min-h-[44px] px-4 gold-gradient text-white rounded-xl font-bold text-xs flex items-center justify-center gap-2"
                  >
                    <LayoutDashboard className="w-4 h-4" />
                    Enter {user.role.replace('_', ' ')} Dashboard
                  </Link>
                  <button
                    type="button"
                    onClick={() => {
                      logout();
                      setMobileMenuOpen(false);
                    }}
                    className="w-full min-h-[44px] rounded-xl border border-red-200 dark:border-red-500/30 text-red-600 dark:text-red-400 font-bold text-xs hover:bg-red-50 dark:hover:bg-red-500/10 transition-colors"
                  >
                    Sign Out ({user.username})
                  </button>
                </>
              ) : (
                <button
                  type="button"
                  onClick={() => {
                    setMobileMenuOpen(false);
                    setAuthModalOpen(true);
                  }}
                  className="w-full min-h-[44px] gold-gradient text-white rounded-xl font-bold text-xs flex items-center justify-center gap-2"
                >
                  <LogIn className="w-4 h-4" />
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
