'use client';

import React from 'react';
import { motion } from 'framer-motion';
import { ShieldCheck, ArrowRight, Heart, Building2, LockKeyhole, CheckCircle2 } from 'lucide-react';

export default function Hero() {
  return (
    <section className="relative overflow-hidden pt-12 pb-20 md:pt-20 md:pb-28">
      {/* Background Radial Glows */}
      <div className="absolute top-1/4 left-1/2 -translate-x-1/2 -translate-y-1/2 w-[600px] h-[600px] bg-amber-400/10 rounded-full blur-3xl pointer-events-none -z-10" />

      <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 text-center">
        {/* Trust Pill */}
        <motion.div
          initial={{ opacity: 0, y: -10 }}
          animate={{ opacity: 1, y: 0 }}
          transition={{ duration: 0.5 }}
          className="inline-flex items-center gap-2 px-4 py-2 rounded-full bg-amber-50 border border-amber-200/80 text-amber-900 text-xs sm:text-sm font-semibold mb-6 shadow-sm"
        >
          <CheckCircle2 className="w-4 h-4 text-amber-600" />
          <span>India&apos;s Zero-Misuse Healthcare Protocol</span>
          <span className="w-1.5 h-1.5 rounded-full bg-amber-600" />
          <span className="text-amber-700/80 font-medium">Blockchain Audited</span>
        </motion.div>

        {/* Main Headline */}
        <motion.h1
          initial={{ opacity: 0, y: 15 }}
          animate={{ opacity: 1, y: 0 }}
          transition={{ duration: 0.6, delay: 0.1 }}
          className="text-4xl sm:text-6xl lg:text-7xl font-extrabold tracking-tight text-neutral-900 leading-[1.1] max-w-5xl mx-auto"
        >
          Pooling Humanity For{' '}
          <span className="gold-gradient-text">Emergency Healthcare</span>
        </motion.h1>

        {/* Subtitle */}
        <motion.p
          initial={{ opacity: 0, y: 15 }}
          animate={{ opacity: 1, y: 0 }}
          transition={{ duration: 0.6, delay: 0.2 }}
          className="mt-6 text-lg sm:text-xl text-neutral-600 max-w-3xl mx-auto font-normal leading-relaxed"
        >
          A decentralized, high-transparency platform connecting verified hospitals, audited medical emergencies, and benevolent donors. Every rupee is accounted for with zero intermediary leakage.
        </motion.p>

        {/* CTA Buttons */}
        <motion.div
          initial={{ opacity: 0, y: 15 }}
          animate={{ opacity: 1, y: 0 }}
          transition={{ duration: 0.6, delay: 0.3 }}
          className="mt-10 flex flex-col sm:flex-row items-center justify-center gap-4"
        >
          <a
            href="#pool"
            className="w-full sm:w-auto px-8 py-4 rounded-2xl gold-gradient text-white font-bold text-base shadow-xl shadow-amber-500/25 hover:shadow-2xl hover:scale-[1.02] transition-all flex items-center justify-center gap-2"
          >
            <Heart className="w-5 h-5 fill-white" />
            Support Medical Pool
            <ArrowRight className="w-4 h-4 ml-1" />
          </a>

          <a
            href="#emergencies"
            className="w-full sm:w-auto px-8 py-4 rounded-2xl bg-white border border-neutral-200/80 text-neutral-800 font-bold text-base hover:bg-neutral-50 hover:border-neutral-300 transition-all flex items-center justify-center gap-2 shadow-sm"
          >
            View Active Emergencies
          </a>
        </motion.div>

        {/* Trust Metric Badges */}
        <motion.div
          initial={{ opacity: 0, y: 20 }}
          animate={{ opacity: 1, y: 0 }}
          transition={{ duration: 0.7, delay: 0.4 }}
          className="mt-16 grid grid-cols-1 md:grid-cols-3 gap-6 max-w-4xl mx-auto"
        >
          <div className="p-6 rounded-2xl bg-white border border-neutral-100 shadow-sm flex items-center gap-4 text-left hover:border-amber-200 transition-colors">
            <div className="w-12 h-12 rounded-xl bg-amber-50 flex items-center justify-center text-amber-700 shrink-0">
              <ShieldCheck className="w-6 h-6" />
            </div>
            <div>
              <h4 className="font-bold text-neutral-900 text-sm">Direct Disbursement</h4>
              <p className="text-xs text-neutral-500 mt-0.5">Funds release directly to partner hospital bank accounts only</p>
            </div>
          </div>

          <div className="p-6 rounded-2xl bg-white border border-neutral-100 shadow-sm flex items-center gap-4 text-left hover:border-amber-200 transition-colors">
            <div className="w-12 h-12 rounded-xl bg-amber-50 flex items-center justify-center text-amber-700 shrink-0">
              <LockKeyhole className="w-6 h-6" />
            </div>
            <div>
              <h4 className="font-bold text-neutral-900 text-sm">Immutable Ledger</h4>
              <p className="text-xs text-neutral-500 mt-0.5">Every rupee recorded cryptographically on Ethereum blockchain</p>
            </div>
          </div>

          <div className="p-6 rounded-2xl bg-white border border-neutral-100 shadow-sm flex items-center gap-4 text-left hover:border-amber-200 transition-colors">
            <div className="w-12 h-12 rounded-xl bg-amber-50 flex items-center justify-center text-amber-700 shrink-0">
              <Building2 className="w-6 h-6" />
            </div>
            <div>
              <h4 className="font-bold text-neutral-900 text-sm">Doctor & Clinically Audited</h4>
              <p className="text-xs text-neutral-500 mt-0.5">Automated document verification and clinical audit boards verify diagnosis legitimacy</p>
            </div>
          </div>
        </motion.div>
      </div>
    </section>
  );
}
