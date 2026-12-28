'use client';

import React, { useEffect, useState } from 'react';
import { Server } from 'lucide-react';

interface SkeletonProps {
  className?: string;
  dark?: boolean;
}

export function Skeleton({ className = '', dark = false }: SkeletonProps) {
  return (
    <div
      aria-hidden="true"
      className={`${dark ? 'skeleton-dark' : 'skeleton'} rounded-xl ${className}`}
    />
  );
}

/**
 * Appears only if initial fetch exceeds threshold (e.g. Render free-tier cold start).
 */
export function ColdStartNotice({
  active,
  delayMs = 3500,
  dark = false,
}: {
  active: boolean;
  delayMs?: number;
  dark?: boolean;
}) {
  const [visible, setVisible] = useState(false);

  useEffect(() => {
    if (!active) {
      const resetTimer = setTimeout(() => setVisible(false), 0);
      return () => clearTimeout(resetTimer);
    }
    const timer = setTimeout(() => setVisible(true), delayMs);
    return () => clearTimeout(timer);
  }, [active, delayMs]);

  if (!active || !visible) return null;

  return (
    <div
      role="status"
      aria-live="polite"
      className={`mb-5 px-4 py-3 rounded-2xl border flex items-center gap-3 text-xs font-medium ${
        dark
          ? 'bg-amber-500/10 border-amber-500/30 text-amber-200'
          : 'bg-amber-50/90 dark:bg-amber-500/10 border-amber-200/80 dark:border-amber-500/30 text-amber-900 dark:text-amber-200'
      }`}
    >
      <Server className="w-4 h-4 text-amber-600 dark:text-amber-400 shrink-0 animate-pulse motion-reduce:animate-none" />
      <span>
        Waking up secure backend service — initial connection after idle periods typically takes 20–40 seconds.
      </span>
    </div>
  );
}

export function EmergencyCardSkeleton({ count = 3 }: { count?: number }) {
  return (
    <div
      aria-label="Loading active medical cases"
      role="status"
      className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-5 sm:gap-6"
    >
      {Array.from({ length: count }).map((_, idx) => (
        <div
          key={idx}
          className="bg-white dark:bg-[#131720] rounded-3xl border border-neutral-200/70 dark:border-[#262B36] p-5 sm:p-6 shadow-xs space-y-5"
        >
          <div className="flex items-center justify-between">
            <Skeleton className="h-6 w-20 rounded-full" />
            <Skeleton className="h-6 w-20 rounded-md" />
          </div>

          <div className="space-y-2.5">
            <Skeleton className="h-6 w-3/4" />
            <Skeleton className="h-4 w-1/2" />
            <Skeleton className="h-4 w-2/3" />
          </div>

          <div className="space-y-2 pt-2">
            <div className="flex justify-between">
              <Skeleton className="h-3.5 w-20" />
              <Skeleton className="h-3.5 w-24" />
            </div>
            <Skeleton className="h-2.5 w-full rounded-full" />
            <div className="flex justify-end">
              <Skeleton className="h-3 w-16" />
            </div>
          </div>

          <div className="pt-3 border-t border-neutral-100 dark:border-[#262B36]">
            <Skeleton className="h-12 w-full rounded-xl" />
          </div>
        </div>
      ))}
    </div>
  );
}

export function LedgerSkeleton({ rows = 4 }: { rows?: number }) {
  return (
    <div role="status" aria-label="Loading ledger records" className="divide-y divide-neutral-100 dark:divide-[#262B36]">
      {Array.from({ length: rows }).map((_, idx) => (
        <div key={idx} className="p-4 sm:px-6 sm:py-4 flex flex-col sm:flex-row sm:items-center justify-between gap-3">
          <div className="space-y-2 flex-1 min-w-0">
            <div className="flex items-center gap-2">
              <Skeleton className="h-4 w-28" />
              <Skeleton className="h-4 w-20" />
            </div>
            <Skeleton className="h-3.5 w-48 max-w-full" />
          </div>
          <div className="flex items-center gap-3 shrink-0">
            <Skeleton className="h-8 w-36 rounded-lg" />
            <Skeleton className="h-6 w-20 rounded-full" />
          </div>
        </div>
      ))}
    </div>
  );
}

export function KpiSkeletonGrid({ count = 4 }: { count?: number }) {
  const colsClass =
    count === 3 ? 'grid-cols-1 sm:grid-cols-3' : 'grid-cols-1 sm:grid-cols-2 lg:grid-cols-4';
  return (
    <div role="status" aria-label="Loading dashboard metrics" className={`grid ${colsClass} gap-4 sm:gap-5`}>
      {Array.from({ length: count }).map((_, idx) => (
        <div key={idx} className="bg-white dark:bg-[#131720] rounded-2xl border border-neutral-200/80 dark:border-[#262B36] p-5 shadow-xs space-y-3">
          <div className="flex items-center justify-between">
            <Skeleton className="h-3.5 w-24" />
            <Skeleton className="h-4 w-4 rounded-md" />
          </div>
          <Skeleton className="h-8 w-28" />
          <Skeleton className="h-3 w-32" />
        </div>
      ))}
    </div>
  );
}

export function DashboardPageSkeleton({ kpiCount = 4 }: { kpiCount?: number }) {
  return (
    <div className="space-y-6 sm:space-y-8" role="status" aria-label="Loading dashboard">
      <div className="bg-white dark:bg-[#131720] rounded-3xl border border-neutral-200/80 dark:border-[#262B36] p-5 sm:p-8 shadow-xs space-y-3">
        <Skeleton className="h-6 w-44 rounded-full" />
        <Skeleton className="h-8 w-64 max-w-full" />
        <Skeleton className="h-4 w-80 max-w-full" />
      </div>
      <KpiSkeletonGrid count={kpiCount} />
      <div className="bg-white dark:bg-[#131720] rounded-3xl border border-neutral-200/80 dark:border-[#262B36] shadow-xs overflow-hidden">
        <div className="p-5 sm:p-6 border-b border-neutral-100 dark:border-[#262B36] space-y-2">
          <Skeleton className="h-6 w-52" />
          <Skeleton className="h-3.5 w-72 max-w-full" />
        </div>
        <LedgerSkeleton rows={4} />
      </div>
    </div>
  );
}
