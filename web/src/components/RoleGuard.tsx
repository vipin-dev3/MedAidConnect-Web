'use client';

import React from 'react';
import { useAuth } from '@/context/AuthContext';
import { UserRole } from '@/types';
import { getDashboardPath, getRoleLabel } from '@/lib/auth-utils';
import Link from 'next/link';
import { ShieldAlert, LogIn, ArrowRight } from 'lucide-react';

interface RoleGuardProps {
  children: React.ReactNode;
  allowedRoles: UserRole[];
}

export default function RoleGuard({ children, allowedRoles }: RoleGuardProps) {
  const { user, loading } = useAuth();

  if (loading) {
    return (
      <div className="min-h-[60svh] flex flex-col items-center justify-center px-4">
        <div className="w-10 h-10 border-3 border-amber-500 border-t-transparent rounded-full animate-spin mb-4" />
        <p className="text-sm text-neutral-600 dark:text-neutral-400 font-medium text-center">Verifying security credentials...</p>
      </div>
    );
  }

  // Not authenticated
  if (!user) {
    return (
      <div className="min-h-[65svh] flex items-center justify-center p-4 sm:p-6">
        <div className="max-w-md w-full bg-white dark:bg-[#131720] rounded-3xl border border-neutral-200/80 dark:border-[#262B36] p-6 sm:p-8 shadow-xl text-center">
          <div className="w-14 h-14 mx-auto rounded-2xl bg-amber-50 dark:bg-amber-500/15 border border-amber-100 dark:border-amber-500/30 flex items-center justify-center text-amber-600 dark:text-amber-300 mb-5">
            <LogIn className="w-7 h-7" />
          </div>
          <h2 className="text-xl sm:text-2xl font-black text-neutral-900 dark:text-neutral-50 mb-2">Authentication Required</h2>
          <p className="text-sm text-neutral-600 dark:text-neutral-400 mb-6 leading-relaxed">
            You must be signed in to access this healthcare dashboard. Please log in with your authorized credentials.
          </p>
          <Link
            href="/"
            className="inline-flex items-center justify-center gap-2 w-full min-h-[48px] px-4 gold-gradient text-white rounded-xl font-bold shadow-md hover:shadow-lg transition-all text-sm"
          >
            Go to Sign In
            <ArrowRight className="w-4 h-4" />
          </Link>
        </div>
      </div>
    );
  }

  // Role not permitted
  if (!allowedRoles.includes(user.role)) {
    const userRolePath = getDashboardPath(user.role);
    const userRoleName = getRoleLabel(user.role);
    const requiredRoleNames = allowedRoles.map(getRoleLabel).join(' or ');

    return (
      <div className="min-h-[65svh] flex items-center justify-center p-4 sm:p-6">
        <div className="max-w-md w-full bg-white dark:bg-[#131720] rounded-3xl border border-red-200 dark:border-red-500/30 p-6 sm:p-8 shadow-xl text-center">
          <div className="w-14 h-14 mx-auto rounded-2xl bg-red-50 dark:bg-red-500/15 border border-red-100 dark:border-red-500/30 flex items-center justify-center text-red-600 dark:text-red-400 mb-5">
            <ShieldAlert className="w-7 h-7" />
          </div>
          <span className="px-3 py-1 rounded-full text-xs font-bold uppercase tracking-wider bg-red-100 dark:bg-red-500/15 text-red-800 dark:text-red-300 mb-3 inline-block">
            Access Restricted (RBAC 403)
          </span>
          <h2 className="text-xl sm:text-2xl font-black text-neutral-900 dark:text-neutral-50 mb-2">Unauthorized Area</h2>
          <p className="text-sm text-neutral-700 dark:text-neutral-300 mb-4">
            This module requires <strong>{requiredRoleNames}</strong> privileges.
          </p>
          <p className="text-xs text-neutral-500 dark:text-neutral-400 mb-6">
            You are currently signed in as <strong>{user.username}</strong> ({userRoleName}).
          </p>
          <Link
            href={userRolePath}
            className="inline-flex items-center justify-center gap-2 w-full min-h-[48px] px-4 gold-gradient text-white rounded-xl font-bold shadow-md hover:shadow-lg transition-all text-sm"
          >
            Go to Your {userRoleName} Dashboard
            <ArrowRight className="w-4 h-4" />
          </Link>
        </div>
      </div>
    );
  }

  return <>{children}</>;
}
