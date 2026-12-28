'use client';

import React from 'react';
import { motion } from 'framer-motion';
import { ShieldCheck, ArrowRight, Heart, Building2, LockKeyhole, CheckCircle2 } from 'lucide-react';

export default function Hero() {
  return (
    <section className="relative overflow-hidden pt-10 pb-16 sm:pt-16 sm:pb-24 md:pt-20 md:pb-28">
      {/* Background Radial Glows */}
      <div className="absolute top-1/4 left-1/2 -translate-x-1/2 -translate-y-1/2 w-[360px] h-[360px] sm:w-[640px] sm:h-[640px] bg-amber-400/10 dark:bg-amber-500/12 rounded-full blur-3xl pointer-events-none -z-10" />

      <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 text-center">
        {/* Trust Pill */}
        <motion.div
          initial={{ opacity: 0, y: -10 }}
          animate={{ opacity: 1, y: 0 }}
          transition={{ duration: 0.5 }}
          className="inline-flex flex-wrap items-center justify-center gap-x-2 gap-y-1 px-4 py-2 rounded-full bg-amber-50 dark:bg-amber-500/10 border border-amber-200/80 dark:border-amber-400/30 text-amber-900 dark:text-amber-200 text-xs sm:text-sm font-semibold mb-6 shadow-sm max-w-full"
        >
          <CheckCircle2 className="w-4 h-4 text-amber-600 dark:text-amber-400 shrink-0" />
          <span>India&apos;s Zero-Misuse Healthcare Protocol</span>
          <span className="hidden sm:inline-block w-1.5 h-1.5 rounded-full bg-amber-600 dark:bg-amber-400" />
          <span className="text-amber-800/90 dark:text-amber-300/90 font-medium">Blockchain Audited</span>
        </motion.div>

        {/* Main Headline */}
        <motion.h1
          initial={{ opacity: 0, y: 15 }}
          animate={{ opacity: 1, y: 0 }}
          transition={{ duration: 0.6, delay: 0.1 }}
          className="text-fluid-display font-extrabold tracking-tight text-neutral-900 dark:text-neutral-50 max-w-5xl mx-auto"
        >
          Pooling Humanity For{' '}
          <span className="gold-gradient-text">Emergency Healthcare</span>
        </motion.h1>

        {/* Subtitle */}
        <motion.p
          initial={{ opacity: 0, y: 15 }}
          animate={{ opacity: 1, y: 0 }}
          transition={{ duration: 0.6, delay: 0.2 }}
          className="mt-5 sm:mt-6 text-fluid-body text-neutral-600 dark:text-neutral-400 max-w-3xl mx-auto font-normal"
        >
          A decentralized, high-transparency platform connecting verified hospitals, audited medical emergencies, and benevolent donors. Every rupee is accounted for with zero intermediary leakage.
        </motion.p>

        {/* CTA Buttons */}
        <motion.div
          initial={{ opacity: 0, y: 15 }}
          animate={{ opacity: 1, y: 0 }}
          transition={{ duration: 0.6, delay: 0.3 }}
          className="mt-8 sm:mt-10 flex flex-col sm:flex-row items-stretch sm:items-center justify-center gap-3.5 sm:gap-4 max-w-md sm:max-w-none mx-auto"
        >
          <a
            href="#pool"
            className="w-full sm:w-auto min-h-[52px] px-7 py-3.5 rounded-2xl gold-gradient text-white font-bold text-base shadow-xl shadow-amber-500/25 hover:shadow-2xl hover:scale-[1.02] transition-all flex items-center justify-center gap-2"
          >
            <Heart className="w-5 h-5 fill-white shrink-0" />
            <span>Support Medical Pool</span>
            <ArrowRight className="w-4 h-4 ml-1 shrink-0" />
          </a>

          <a
            href="#emergencies"
            className="w-full sm:w-auto min-h-[52px] px-7 py-3.5 rounded-2xl bg-white dark:bg-[#131720] border border-neutral-200/90 dark:border-[#2A303E] text-neutral-800 dark:text-neutral-100 font-bold text-base hover:bg-neutral-50 dark:hover:bg-[#1B202C] hover:border-neutral-300 dark:hover:border-amber-400/40 transition-all flex items-center justify-center gap-2 shadow-sm"
          >
            View Active Emergencies
          </a>
        </motion.div>

        {/* Trust Metric Badges */}
        <motion.div
          initial={{ opacity: 0, y: 20 }}
          animate={{ opacity: 1, y: 0 }}
          transition={{ duration: 0.7, delay: 0.4 }}
          className="mt-12 sm:mt-16 grid grid-cols-1 md:grid-cols-3 gap-4 sm:gap-6 max-w-4xl mx-auto"
        >
          <div className="p-5 sm:p-6 rounded-2xl bg-white dark:bg-[#131720] border border-neutral-100 dark:border-[#262B36] shadow-sm flex items-center gap-4 text-left hover:border-amber-200 dark:hover:border-amber-500/40 transition-colors">
            <div className="w-12 h-12 rounded-xl bg-amber-50 dark:bg-amber-500/12 flex items-center justify-center text-amber-700 dark:text-amber-300 shrink-0">
              <ShieldCheck className="w-6 h-6" />
            </div>
            <div className="min-w-0">
              <h4 className="font-bold text-neutral-900 dark:text-neutral-100 text-sm">Direct Disbursement</h4>
              <p className="text-xs text-neutral-500 dark:text-neutral-400 mt-0.5 leading-relaxed">Funds release directly to partner hospital bank accounts only</p>
            </div>
          </div>

          <div className="p-5 sm:p-6 rounded-2xl bg-white dark:bg-[#131720] border border-neutral-100 dark:border-[#262B36] shadow-sm flex items-center gap-4 text-left hover:border-amber-200 dark:hover:border-amber-500/40 transition-colors">
            <div className="w-12 h-12 rounded-xl bg-amber-50 dark:bg-amber-500/12 flex items-center justify-center text-amber-700 dark:text-amber-300 shrink-0">
              <LockKeyhole className="w-6 h-6" />
            </div>
            <div className="min-w-0">
              <h4 className="font-bold text-neutral-900 dark:text-neutral-100 text-sm">Immutable Ledger</h4>
              <p className="text-xs text-neutral-500 dark:text-neutral-400 mt-0.5 leading-relaxed">Every rupee recorded cryptographically on Ethereum blockchain</p>
            </div>
          </div>

          <div className="p-5 sm:p-6 rounded-2xl bg-white dark:bg-[#131720] border border-neutral-100 dark:border-[#262B36] shadow-sm flex items-center gap-4 text-left hover:border-amber-200 dark:hover:border-amber-500/40 transition-colors">
            <div className="w-12 h-12 rounded-xl bg-amber-50 dark:bg-amber-500/12 flex items-center justify-center text-amber-700 dark:text-amber-300 shrink-0">
              <Building2 className="w-6 h-6" />
            </div>
            <div className="min-w-0">
              <h4 className="font-bold text-neutral-900 dark:text-neutral-100 text-sm">Doctor & Clinically Audited</h4>
              <p className="text-xs text-neutral-500 dark:text-neutral-400 mt-0.5 leading-relaxed">Automated document verification and clinical audit boards verify diagnosis legitimacy</p>
            </div>
          </div>
        </motion.div>
      </div>
    </section>
  );
}
