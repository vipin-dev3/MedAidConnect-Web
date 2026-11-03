import React from 'react';
import { HeartHandshake, Shield, ExternalLink } from 'lucide-react';
import Link from 'next/link';

export default function Footer() {
  return (
    <footer className="bg-white border-t border-neutral-200/80 py-16">
      <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">
        <div className="grid grid-cols-1 md:grid-cols-4 gap-10">
          <div className="md:col-span-2">
            <div className="flex items-center gap-3">
              <div className="w-10 h-10 rounded-xl gold-gradient flex items-center justify-center text-white shadow-md shadow-amber-500/20">
                <HeartHandshake className="w-6 h-6" />
              </div>
              <span className="text-xl font-extrabold text-neutral-900">
                MedAid<span className="text-amber-600">Connect</span>
              </span>
            </div>
            <p className="mt-4 text-sm text-neutral-500 max-w-sm leading-relaxed">
              India&apos;s decentralized, zero-misuse medical emergency crowdfunding protocol. Direct hospital disbursement powered by Ethereum and clinical record audits.
            </p>
          </div>

          <div>
            <h4 className="text-xs font-bold text-neutral-900 uppercase tracking-wider mb-4">
              Platform Features
            </h4>
            <ul className="space-y-2.5 text-sm text-neutral-600">
              <li>
                <Link href="#emergencies" className="hover:text-amber-600 transition-colors">
                  Emergency Feed
                </Link>
              </li>
              <li>
                <Link href="#pool" className="hover:text-amber-600 transition-colors">
                  Collective Pool
                </Link>
              </li>
              <li>
                <Link href="#transparency" className="hover:text-amber-600 transition-colors">
                  Audit Ledger
                </Link>
              </li>
            </ul>
          </div>

          <div>
            <h4 className="text-xs font-bold text-neutral-900 uppercase tracking-wider mb-4">
              Hospital Escrow
            </h4>
            <div className="p-4 rounded-2xl bg-neutral-50 border border-neutral-200/60 text-xs text-neutral-600">
              <div className="flex items-center gap-1.5 font-bold text-neutral-900 mb-1">
                <Shield className="w-4 h-4 text-emerald-600" />
                <span>Zero Misuse Guarantee</span>
              </div>
              <span>No funds are ever paid to personal accounts. All capital is transferred directly to verified hospital accounts.</span>
            </div>
          </div>
        </div>

        <div className="mt-12 pt-8 border-t border-neutral-100 flex flex-col sm:flex-row items-center justify-between text-xs text-neutral-400 gap-4">
          <p>© {new Date().getFullYear()} MedAidConnect. All rights reserved.</p>
          <div className="flex items-center gap-6">
            <span>Blockchain Smart Contract: 0x9C9F...0DDE</span>
          </div>
        </div>
      </div>
    </footer>
  );
}
