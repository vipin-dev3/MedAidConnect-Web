'use client';

import React from 'react';
import Navbar from '@/components/Navbar';
import Footer from '@/components/Footer';
import { ShieldCheck, Lock, Eye, FileText, HeartHandshake } from 'lucide-react';
import Link from 'next/link';

export default function AboutPage() {
  return (
    <div className="min-h-dvh bg-[#FAFAFA] dark:bg-[#0B0D11] flex flex-col transition-colors overflow-x-clip">
      <Navbar />

      <main className="flex-1 py-12 sm:py-16">
        <div className="max-w-5xl mx-auto px-4 sm:px-6 lg:px-8">
          {/* Header */}
          <div className="text-center max-w-3xl mx-auto mb-12 sm:mb-16">
            <div className="inline-flex items-center gap-1.5 px-3 py-1 rounded-full bg-amber-50 dark:bg-amber-500/15 text-amber-800 dark:text-amber-300 border border-amber-200/70 dark:border-amber-500/25 text-xs font-bold uppercase tracking-wider mb-3">
              <HeartHandshake className="w-3.5 h-3.5 text-amber-600 dark:text-amber-400 shrink-0" />
              <span>Humanitarian Healthcare Mission</span>
            </div>
            <h1 className="text-fluid-h1 font-black text-neutral-900 dark:text-zinc-100 tracking-tight">
              Rebuilding Trust in Medical Philanthropy
            </h1>
            <p className="mt-4 text-fluid-body text-neutral-600 dark:text-zinc-400">
              Traditional healthcare crowdfunding often suffers from fund diversion, fraudulent claims, and opacity.
              MedAidConnect was engineered to guarantee zero misuse through direct hospital disbursement and immutable blockchain ledgering.
            </p>
          </div>

          {/* Core Pillars */}
          <div className="grid grid-cols-1 md:grid-cols-2 gap-5 sm:gap-8 mb-12 sm:mb-16">
            <div className="bg-white dark:bg-[#131720] rounded-3xl border border-neutral-200/80 dark:border-[#262B36] p-6 sm:p-8 shadow-xs">
              <div className="w-12 h-12 rounded-2xl bg-amber-50 dark:bg-amber-500/15 flex items-center justify-center text-amber-600 dark:text-amber-400 mb-5">
                <Lock className="w-6 h-6" />
              </div>
              <h3 className="text-xl font-bold text-neutral-900 dark:text-zinc-100 mb-2">Direct Hospital Escrow</h3>
              <p className="text-sm text-neutral-600 dark:text-zinc-400 leading-relaxed">
                Donations never touch patient personal bank accounts. All funds are deposited into verified partner hospital escrow accounts to pay for approved surgeries, ICU admissions, and critical therapies directly.
              </p>
            </div>

            <div className="bg-white dark:bg-[#131720] rounded-3xl border border-neutral-200/80 dark:border-[#262B36] p-6 sm:p-8 shadow-xs">
              <div className="w-12 h-12 rounded-2xl bg-emerald-50 dark:bg-emerald-500/15 flex items-center justify-center text-emerald-600 dark:text-emerald-400 mb-5">
                <ShieldCheck className="w-6 h-6" />
              </div>
              <h3 className="text-xl font-bold text-neutral-900 dark:text-zinc-100 mb-2">4-Tier Clinical Verification</h3>
              <p className="text-sm text-neutral-600 dark:text-zinc-400 leading-relaxed">
                Every emergency request is cross-checked against registered medical council doctor credentials, verified with OCR image processing, and reviewed by clinical administration before reaching donors.
              </p>
            </div>

            <div className="bg-white dark:bg-[#131720] rounded-3xl border border-neutral-200/80 dark:border-[#262B36] p-6 sm:p-8 shadow-xs">
              <div className="w-12 h-12 rounded-2xl bg-purple-50 dark:bg-purple-500/15 flex items-center justify-center text-purple-600 dark:text-purple-400 mb-5">
                <Eye className="w-6 h-6" />
              </div>
              <h3 className="text-xl font-bold text-neutral-900 dark:text-zinc-100 mb-2">Immutable Ethereum Ledger</h3>
              <p className="text-sm text-neutral-600 dark:text-zinc-400 leading-relaxed">
                Every single donation and subsequent hospital fund release is cryptographically timestamped on Ethereum, enabling public auditability without exposing sensitive patient health details.
              </p>
            </div>

            <div className="bg-white dark:bg-[#131720] rounded-3xl border border-neutral-200/80 dark:border-[#262B36] p-6 sm:p-8 shadow-xs">
              <div className="w-12 h-12 rounded-2xl bg-blue-50 dark:bg-blue-500/15 flex items-center justify-center text-blue-600 dark:text-blue-400 mb-5">
                <FileText className="w-6 h-6" />
              </div>
              <h3 className="text-xl font-bold text-neutral-900 dark:text-zinc-100 mb-2">IPFS Document Provenance</h3>
              <p className="text-sm text-neutral-600 dark:text-zinc-400 leading-relaxed">
                Clinical diagnosis reports and hospital discharge bills are cryptographically fingerprinted using decentralized IPFS content identifiers (CIDs), preventing retroactive document tampering.
              </p>
            </div>
          </div>

          {/* CTA Box */}
          <div className="bg-neutral-900 dark:bg-[#131720] border border-neutral-800 dark:border-[#262B36] text-white rounded-3xl p-6 sm:p-12 text-center relative overflow-hidden">
            <div className="relative z-10 max-w-2xl mx-auto">
              <h2 className="text-fluid-h2 font-extrabold mb-3">Join the Zero-Misuse Movement</h2>
              <p className="text-sm text-neutral-300 mb-8 leading-relaxed">
                Whether you are a donor wanting 100% of your gift to save a life, or a certified hospital looking to partner, MedAidConnect welcomes you.
              </p>
              <div className="flex flex-col sm:flex-row items-stretch sm:items-center justify-center gap-3">
                <Link
                  href="/emergencies"
                  className="w-full sm:w-auto min-h-[48px] px-6 py-3 gold-gradient text-white font-bold rounded-xl shadow-lg flex items-center justify-center"
                >
                  View Active Emergencies
                </Link>
                <Link
                  href="/contact"
                  className="w-full sm:w-auto min-h-[48px] px-6 py-3 bg-neutral-800 hover:bg-neutral-700 text-neutral-100 font-bold rounded-xl border border-neutral-700 flex items-center justify-center"
                >
                  Partner With Us
                </Link>
              </div>
            </div>
          </div>
        </div>
      </main>

      <Footer />
    </div>
  );
}
