import React from 'react';
import { HeartHandshake, Shield } from 'lucide-react';
import Link from 'next/link';

export default function Footer() {
  return (
    <footer className="bg-white dark:bg-[#0E1117] border-t border-neutral-200/80 dark:border-[#262B36] pt-12 sm:pt-16 pb-[calc(2.5rem+env(safe-area-inset-bottom))]">
      <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">
        <div className="grid grid-cols-1 md:grid-cols-4 gap-8 sm:gap-10">
          <div className="md:col-span-2">
            <div className="flex items-center gap-3">
              <div className="w-10 h-10 rounded-xl gold-gradient flex items-center justify-center text-white shadow-md shadow-amber-500/20 shrink-0">
                <HeartHandshake className="w-6 h-6" />
              </div>
              <span className="text-xl font-extrabold text-neutral-900 dark:text-neutral-50">
                MedAid<span className="text-amber-600 dark:text-amber-400">Connect</span>
              </span>
            </div>
            <p className="mt-4 text-sm text-neutral-600 dark:text-neutral-400 max-w-sm leading-relaxed">
              India&apos;s decentralized, zero-misuse medical emergency crowdfunding protocol. Direct hospital disbursement powered by Ethereum and clinical record audits.
            </p>
          </div>

          <div>
            <h4 className="text-xs font-bold text-neutral-900 dark:text-neutral-100 uppercase tracking-wider mb-3">
              Platform Features
            </h4>
            <ul className="space-y-1 text-sm text-neutral-600 dark:text-neutral-400">
              <li>
                <Link href="/#emergencies" className="inline-flex items-center min-h-[44px] hover:text-amber-700 dark:hover:text-amber-300 transition-colors">
                  Emergency Feed
                </Link>
              </li>
              <li>
                <Link href="/#pool" className="inline-flex items-center min-h-[44px] hover:text-amber-700 dark:hover:text-amber-300 transition-colors">
                  Collective Pool
                </Link>
              </li>
              <li>
                <Link href="/#transparency" className="inline-flex items-center min-h-[44px] hover:text-amber-700 dark:hover:text-amber-300 transition-colors">
                  Audit Ledger
                </Link>
              </li>
            </ul>
          </div>

          <div>
            <h4 className="text-xs font-bold text-neutral-900 dark:text-neutral-100 uppercase tracking-wider mb-3">
              Hospital Escrow
            </h4>
            <div className="p-4 rounded-2xl bg-neutral-50 dark:bg-[#131720] border border-neutral-200/60 dark:border-[#262B36] text-xs text-neutral-600 dark:text-neutral-400 leading-relaxed">
              <div className="flex items-center gap-1.5 font-bold text-neutral-900 dark:text-neutral-100 mb-1.5">
                <Shield className="w-4 h-4 text-emerald-600 dark:text-emerald-400 shrink-0" />
                <span>Zero Misuse Guarantee</span>
              </div>
              <span>No funds are ever paid to personal accounts. All capital is transferred directly to verified hospital accounts.</span>
            </div>
          </div>
        </div>

        <div className="mt-10 pt-6 border-t border-neutral-100 dark:border-[#262B36] flex flex-col sm:flex-row items-start sm:items-center justify-between text-xs text-neutral-500 dark:text-neutral-400 gap-3">
          <p>© {new Date().getFullYear()} MedAidConnect. All rights reserved.</p>
          <div className="flex items-center gap-4 font-mono tabular-nums">
            <span>Blockchain Smart Contract: 0x9C9F...0DDE</span>
          </div>
        </div>
      </div>
    </footer>
  );
}
