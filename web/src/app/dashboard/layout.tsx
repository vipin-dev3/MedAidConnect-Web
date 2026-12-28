'use client';

import React, { Suspense, useEffect, useState } from 'react';
import DashboardSidebar from '@/components/DashboardSidebar';
import { useAuth } from '@/context/AuthContext';
import { getDashboardNavItems, getDefaultTabForRole } from '@/lib/dashboard-nav';
import { Menu, X, MoreHorizontal } from 'lucide-react';
import ThemeToggle from '@/components/ThemeToggle';
import Link from 'next/link';
import { usePathname, useSearchParams } from 'next/navigation';

function MobileBottomTabBar({ onOpenDrawer }: { onOpenDrawer: () => void }) {
  const { user } = useAuth();
  const pathname = usePathname();
  const searchParams = useSearchParams();

  if (!user) return null;

  const items = getDashboardNavItems(user.role);
  if (items.length === 0) return null;

  const currentTab = searchParams.get('tab') || getDefaultTabForRole(user.role);
  const maxDirectTabs = items.length > 4 ? 4 : items.length;
  const visibleTabs = items.slice(0, maxDirectTabs);
  const hasOverflowTabs = items.length > 4;
  const overflowActive = items
    .slice(4)
    .some((item) => pathname === item.href.split('?')[0] && currentTab === item.tab);

  return (
    <nav
      aria-label="Mobile dashboard quick navigation"
      className="fixed bottom-0 inset-x-0 z-40 md:hidden bg-white/95 dark:bg-[#131720]/95 backdrop-blur-md border-t border-neutral-200/90 dark:border-[#262B36] shadow-[0_-4px_20px_rgba(0,0,0,0.05)] dark:shadow-[0_-4px_24px_rgba(0,0,0,0.45)] safe-bottom-bar pt-1.5"
    >
      <div className={`grid gap-1 max-w-lg mx-auto ${hasOverflowTabs ? 'grid-cols-5' : 'grid-cols-4'}`}>
        {visibleTabs.map((item) => {
          const Icon = item.icon;
          const basePath = item.href.split('?')[0];
          const isActive = pathname === basePath && currentTab === item.tab;

          return (
            <Link
              key={item.name}
              href={item.href}
              className={`min-h-[48px] px-1 py-1 rounded-xl flex flex-col items-center justify-center gap-0.5 text-[11px] font-semibold transition-colors ${
                isActive
                  ? 'text-amber-800 dark:text-amber-300 bg-amber-50/90 dark:bg-amber-500/15 font-bold'
                  : 'text-neutral-500 dark:text-zinc-400 hover:text-neutral-900 dark:hover:text-zinc-100'
              }`}
            >
              <Icon className={`w-4 h-4 ${isActive ? 'text-amber-700 dark:text-amber-400' : 'text-neutral-400 dark:text-zinc-500'}`} />
              <span className="truncate max-w-full leading-tight">{item.mobileLabel}</span>
            </Link>
          );
        })}

        {hasOverflowTabs && (
          <button
            type="button"
            onClick={onOpenDrawer}
            aria-label="Open full navigation menu"
            className={`min-h-[48px] px-1 py-1 rounded-xl flex flex-col items-center justify-center gap-0.5 text-[11px] font-semibold transition-colors ${
              overflowActive
                ? 'text-amber-800 dark:text-amber-300 bg-amber-50/90 dark:bg-amber-500/15 font-bold'
                : 'text-neutral-500 dark:text-zinc-400 hover:text-neutral-900 dark:hover:text-zinc-100'
            }`}
          >
            <MoreHorizontal className={`w-4 h-4 ${overflowActive ? 'text-amber-700 dark:text-amber-400' : 'text-neutral-400 dark:text-zinc-500'}`} />
            <span className="leading-tight">More</span>
          </button>
        )}
      </div>
    </nav>
  );
}

export default function DashboardLayout({
  children,
}: {
  children: React.ReactNode;
}) {
  const [mobileMenuOpen, setMobileMenuOpen] = useState(false);
  const { user } = useAuth();

  useEffect(() => {
    if (!mobileMenuOpen) return;
    const onKeyDown = (e: KeyboardEvent) => {
      if (e.key === 'Escape') setMobileMenuOpen(false);
    };
    window.addEventListener('keydown', onKeyDown);
    return () => window.removeEventListener('keydown', onKeyDown);
  }, [mobileMenuOpen]);

  return (
    <div className="min-h-dvh bg-neutral-50/60 dark:bg-[#0B0D11] flex transition-colors overflow-x-clip">
      {/* Desktop Sidebar */}
      <div className="hidden md:block shrink-0">
        <DashboardSidebar />
      </div>

      {/* Collapsible Mobile Drawer Sheet */}
      {mobileMenuOpen && (
        <div
          className="fixed inset-0 z-50 md:hidden flex h-dvh"
          role="dialog"
          aria-modal="true"
          aria-label="Dashboard navigation drawer"
        >
          <div
            className="fixed inset-0 bg-black/45 backdrop-blur-xs"
            onClick={() => setMobileMenuOpen(false)}
          />
          <div className="relative z-10 w-72 max-w-[85vw] bg-white dark:bg-[#131720] border-r border-transparent dark:border-[#262B36] flex flex-col h-svh shadow-2xl">
            <button
              type="button"
              onClick={() => setMobileMenuOpen(false)}
              aria-label="Close navigation menu"
              className="absolute top-3 right-3 z-20 min-w-[44px] min-h-[44px] rounded-xl text-neutral-500 dark:text-zinc-400 hover:text-neutral-800 dark:hover:text-zinc-100 hover:bg-neutral-100 dark:hover:bg-white/5 flex items-center justify-center"
            >
              <X className="w-5 h-5" />
            </button>
            <DashboardSidebar onNavigate={() => setMobileMenuOpen(false)} />
          </div>
        </div>
      )}

      {/* Main Content Area */}
      <div className="flex-1 flex flex-col min-w-0">
        {/* Top Header */}
        <header className="sticky top-0 z-30 bg-white/90 dark:bg-[#131720]/90 backdrop-blur-md border-b border-neutral-200/70 dark:border-[#262B36] safe-top-header">
          <div className="min-h-[64px] px-3 sm:px-6 lg:px-8 flex items-center justify-between gap-3">
            <div className="flex items-center gap-2.5 min-w-0">
              <button
                type="button"
                onClick={() => setMobileMenuOpen(true)}
                aria-label="Open dashboard menu"
                className="md:hidden min-w-[44px] min-h-[44px] text-neutral-700 dark:text-zinc-200 hover:bg-neutral-100 dark:hover:bg-white/5 rounded-xl flex items-center justify-center shrink-0"
              >
                <Menu className="w-5 h-5" />
              </button>
              <span className="text-xs font-semibold text-neutral-500 dark:text-zinc-400 whitespace-nowrap">
                <span className="hidden sm:inline">MedAidConnect </span>Portal
              </span>
            </div>

            <div className="flex items-center gap-2 sm:gap-3 shrink-0">
              <ThemeToggle />
              <Link
                href="/"
                className="min-h-[44px] md:min-h-[38px] inline-flex items-center text-xs font-semibold text-amber-800 dark:text-amber-300 hover:text-amber-900 dark:hover:text-amber-200 bg-amber-50/90 dark:bg-amber-500/15 px-3 sm:px-3.5 rounded-xl border border-amber-200/70 dark:border-amber-500/25 transition-colors whitespace-nowrap"
              >
                Main Website
              </Link>
              <div
                aria-label={user?.username || 'User avatar'}
                className="w-10 h-10 md:w-9 md:h-9 rounded-full bg-neutral-100 dark:bg-[#1B202C] flex items-center justify-center text-neutral-800 dark:text-zinc-100 font-bold text-xs border border-neutral-200 dark:border-[#2A3140] shrink-0"
              >
                {user?.username?.slice(0, 1).toUpperCase() || 'U'}
              </div>
            </div>
          </div>
        </header>

        {/* Dashboard Children (padded above mobile bottom tab bar) */}
        <main className="flex-1 px-3.5 py-5 sm:p-6 lg:p-8 pb-[calc(5.75rem+env(safe-area-inset-bottom))] md:pb-8 max-w-7xl w-full mx-auto">
          {children}
        </main>
      </div>

      {/* Compact Mobile Bottom Tab Bar */}
      <Suspense fallback={null}>
        <MobileBottomTabBar onOpenDrawer={() => setMobileMenuOpen(true)} />
      </Suspense>
    </div>
  );
}
