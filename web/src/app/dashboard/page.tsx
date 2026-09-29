'use client';

import { useEffect } from 'react';
import { useRouter } from 'next/navigation';
import { useAuth } from '@/context/AuthContext';
import { getDashboardPath } from '@/lib/auth-utils';

export default function DashboardIndex() {
  const router = useRouter();
  const { user, loading } = useAuth();

  useEffect(() => {
    if (!loading) {
      if (!user) {
        router.replace('/');
      } else {
        router.replace(getDashboardPath(user.role));
      }
    }
  }, [user, loading, router]);

  return (
    <div className="min-h-[50vh] flex flex-col items-center justify-center">
      <div className="w-8 h-8 border-2 border-amber-600 border-t-transparent rounded-full animate-spin mb-3" />
      <p className="text-xs text-neutral-400 font-medium">Navigating to your role workspace...</p>
    </div>
  );
}
