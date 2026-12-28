'use client';

import React from 'react';
import Navbar from '@/components/Navbar';
import EmergencyFeed from '@/components/EmergencyFeed';
import Footer from '@/components/Footer';

export default function EmergenciesPage() {
  return (
    <div className="min-h-dvh bg-[#FAFAFA] dark:bg-[#0B0D11] flex flex-col transition-colors overflow-x-clip">
      <Navbar />
      <main className="flex-1 pt-8 sm:pt-10">
        <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">
          <h1 className="text-fluid-h1 font-black text-neutral-900 dark:text-zinc-100 tracking-tight">
            Verified Emergency Medical Cases
          </h1>
          <p className="text-sm text-neutral-600 dark:text-zinc-400 mt-1.5">
            Browse active life-saving treatments funded directly into partner hospital escrows.
          </p>
        </div>
        <EmergencyFeed />
      </main>
      <Footer />
    </div>
  );
}
