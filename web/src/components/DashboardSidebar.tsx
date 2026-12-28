'use client';

import React, { Suspense } from 'react';
import Link from 'next/link';
import { usePathname, useSearchParams } from 'next/navigation';
import { useAuth } from '@/context/AuthContext';
import { getRoleLabel } from '@/lib/auth-utils';
import { getDashboardNavItems, getDefaultTabForRole } from '@/lib/dashboard-nav';
import {
  HeartHandshake,
  LogOut,
  ExternalLink,
} from 'lucide-react';

interface DashboardSidebarProps {
  onNavigate?: () => void;
}

function DashboardSidebarInner({ onNavigate }: DashboardSidebarProps) {
  const pathname = usePathname();
  const searchParams = useSearchParams();
  const { user, logout } = useAuth();

  if (!user) return null;

  const navItems = getDashboardNavItems(user.role);
  const currentTab = searchParams.get('tab') || getDefaultTabForRole(user.role);
  const roleLabel = getRoleLabel(user.role);

  return (
    <aside className="w-64 sm:w-68 md:w-64 bg-white dark:bg-[#131720] border-r border-neutral-200/80 dark:border-[#262B36] flex flex-col justify-between shrink-0 h-svh sticky top-0 overflow-y-auto overscroll-contain">
      <div>
        {/* Brand */}
        <div className="p-4 sm:p-5 border-b border-neutral-100 dark:border-[#262B36] flex items-center justify-between safe-top-header">
          <Link href="/" onClick={onNavigate} className="flex items-center gap-2.5 min-h-[44px]">
            <div className="w-9 h-9 rounded-xl gold-gradient flex items-center justify-center shadow-md shadow-amber-500/20 shrink-0">
              <HeartHandshake className="w-5 h-5 text-white" />
            </div>
            <div>
              <span className="font-extrabold text-base tracking-tight text-neutral-900 dark:text-zinc-100 block leading-tight">
                MedAid<span className="text-amber-700 dark:text-amber-400">Connect</span>
              </span>
              <span className="text-[10px] uppercase font-bold text-neutral-400 dark:text-zinc-500 tracking-wider">
                Healthcare Portal
              </span>
            </div>
          </Link>
        </div>

        {/* User Badge */}
        <div className="p-3.5 mx-3 my-3 bg-neutral-50/80 dark:bg-[#1B202C] rounded-2xl border border-neutral-200/60 dark:border-[#262B36]">
          <div className="flex items-center gap-2.5">
            <div className="w-9 h-9 rounded-xl bg-amber-500/10 dark:bg-amber-500/15 border border-amber-500/20 dark:border-amber-500/25 flex items-center justify-center text-amber-700 dark:text-amber-400 font-black text-sm shrink-0">
              {user.username.slice(0, 2).toUpperCase()}
            </div>
            <div className="min-w-0">
              <span className="block text-xs font-bold text-neutral-900 dark:text-zinc-100 truncate">
                {user.username}
              </span>
              <span className="inline-block px-1.5 py-0.5 rounded text-[10px] font-bold uppercase bg-amber-100/80 dark:bg-amber-500/15 text-amber-900 dark:text-amber-300 tracking-wider">
                {roleLabel}
              </span>
            </div>
          </div>
        </div>

        {/* Navigation Items */}
        <nav className="px-3 space-y-1.5 mt-2" aria-label="Dashboard navigation">
          {navItems.map((item) => {
            const Icon = item.icon;
            const basePath = item.href.split('?')[0];
            const isActive = pathname === basePath && currentTab === item.tab;

            return (
              <Link
                key={item.name}
                href={item.href}
                onClick={onNavigate}
                className={`flex items-center gap-3 px-3.5 min-h-[44px] py-2 rounded-xl text-xs font-semibold transition-all ${
                  isActive
                    ? 'bg-amber-50 dark:bg-amber-500/15 text-amber-900 dark:text-amber-300 font-bold border border-amber-200/70 dark:border-amber-500/25 shadow-xs'
                    : 'text-neutral-600 dark:text-zinc-400 hover:text-neutral-900 dark:hover:text-zinc-100 hover:bg-neutral-50 dark:hover:bg-white/5'
                }`}
              >
                <Icon className={`w-4 h-4 shrink-0 ${isActive ? 'text-amber-700 dark:text-amber-400' : 'text-neutral-400 dark:text-zinc-500'}`} />
                <span className="truncate">{item.name}</span>
              </Link>
            );
          })}
        </nav>
      </div>

      {/* Footer Controls */}
      <div className="p-3 border-t border-neutral-100 dark:border-[#262B36] space-y-1.5 safe-bottom-sheet md:pb-3">
        <Link
          href="/"
          onClick={onNavigate}
          className="flex items-center gap-2.5 px-3.5 min-h-[44px] rounded-xl text-xs font-medium text-neutral-600 dark:text-zinc-400 hover:text-neutral-900 dark:hover:text-zinc-100 hover:bg-neutral-50 dark:hover:bg-white/5 transition-colors"
        >
          <ExternalLink className="w-4 h-4 text-neutral-400 dark:text-zinc-500 shrink-0" />
          <span>Public Website</span>
        </Link>
        <button
          type="button"
          onClick={() => {
            onNavigate?.();
            logout();
          }}
          className="w-full flex items-center gap-2.5 px-3.5 min-h-[44px] rounded-xl text-xs font-semibold text-red-600 dark:text-rose-400 hover:bg-red-50 dark:hover:bg-rose-500/10 transition-colors"
        >
          <LogOut className="w-4 h-4 text-red-500 dark:text-rose-400 shrink-0" />
          <span>Sign Out</span>
        </button>
      </div>
    </aside>
  );
}

export default function DashboardSidebar(props: DashboardSidebarProps) {
  return (
    <Suspense fallback={<aside className="w-64 bg-white dark:bg-[#131720] border-r border-neutral-200/80 dark:border-[#262B36] h-svh shrink-0" />}>
      <DashboardSidebarInner {...props} />
    </Suspense>
  );
}
