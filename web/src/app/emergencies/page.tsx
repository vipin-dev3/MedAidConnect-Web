'use client';

import React from 'react';
import Navbar from '@/components/Navbar';
import EmergencyFeed from '@/components/EmergencyFeed';
import Footer from '@/components/Footer';

export default function EmergenciesPage() {
  return (
    <div className="min-h-screen bg-white flex flex-col">
      <Navbar />
      <main className="flex-1 py-10">
        <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 mb-6">
          <h1 className="text-3xl sm:text-4xl font-black text-neutral-900 tracking-tight">
            Verified Emergency Medical Cases
          </h1>
          <p className="text-xs sm:text-sm text-neutral-500 mt-1">
            Browse active life-saving treatments funded directly into partner hospital escrows.
          </p>
        </div>
        <EmergencyFeed />
      </main>
      <Footer />
    </div>
  );
}
