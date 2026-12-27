'use client';

import React, { useState, useEffect, useCallback } from 'react';
import { api } from '@/lib/api';
import { BlockchainLog } from '@/types';
import { ShieldCheck, CheckCircle, RefreshCw } from 'lucide-react';
import HashBadge from './HashBadge';
import { LedgerSkeleton } from './LoadingSkeleton';

export default function BlockchainLedger() {
  const [logs, setLogs] = useState<BlockchainLog[]>([]);
  const [loading, setLoading] = useState(true);

  const fetchLogs = useCallback(async () => {
    try {
      setLoading(true);
      const res = await api.get('/blockchain/logs/');
      setLogs(res.data);
    } catch (err) {
      console.error('Failed to load blockchain logs:', err);
    } finally {
      setLoading(false);
    }
  }, []);

  useEffect(() => {
    let active = true;
    const load = async () => {
      try {
        const res = await api.get('/blockchain/logs/');
        if (active) setLogs(res.data);
      } catch (err) {
        console.error('Failed to load blockchain logs:', err);
      } finally {
        if (active) setLoading(false);
      }
    };
    void load();
    return () => {
      active = false;
    };
  }, []);

  const formatCurrency = (val: number) => {
    return new Intl.NumberFormat('en-IN', {
      style: 'currency',
      currency: 'INR',
      maximumFractionDigits: 0,
    }).format(val);
  };

  const formatDate = (timestamp: number) => {
    return new Date(timestamp * 1000).toLocaleString('en-IN', {
      month: 'short',
      day: 'numeric',
      hour: '2-digit',
      minute: '2-digit',
    });
  };

  const visibleLogs = logs.slice(0, 8);

  return (
    <section id="transparency" className="py-16 sm:py-20 bg-neutral-50/70 border-t border-neutral-200/60">
      <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">
        <div className="flex flex-col md:flex-row md:items-end justify-between gap-4 sm:gap-6 mb-10 sm:mb-12">
          <div>
            <div className="inline-flex items-center gap-1.5 px-3 py-1 rounded-full bg-emerald-50 text-emerald-800 text-xs font-bold uppercase tracking-wider mb-2">
              <ShieldCheck className="w-3.5 h-3.5 text-emerald-600 shrink-0" />
              <span>100% Immutable Public Audit</span>
            </div>
            <h2 className="text-fluid-h2 font-extrabold text-neutral-900 tracking-tight">
              Blockchain Transparency Ledger
            </h2>
            <p className="text-sm text-neutral-600 mt-1">
              Every donation and hospital disbursement is cryptographically recorded on Ethereum
            </p>
          </div>
          <button
            type="button"
            onClick={fetchLogs}
            disabled={loading}
            className="min-h-[44px] px-4 py-2 rounded-xl border border-amber-200/80 bg-white text-xs font-bold text-amber-800 hover:bg-amber-50 transition-colors self-start md:self-end inline-flex items-center gap-2 shadow-2xs disabled:opacity-60"
          >
            <RefreshCw className={`w-3.5 h-3.5 ${loading ? 'animate-spin' : ''}`} />
            <span>{loading ? 'Refreshing...' : 'Refresh Ledger Data'}</span>
          </button>
        </div>

        {/* Mobile Stacked Cards (< md) */}
        <div className="md:hidden space-y-3">
          {loading ? (
            <div className="bg-white rounded-2xl border border-neutral-200/80 overflow-hidden shadow-xs">
              <LedgerSkeleton rows={4} />
            </div>
          ) : visibleLogs.length === 0 ? (
            <div className="bg-white rounded-2xl border border-neutral-200/80 p-8 text-center text-sm text-neutral-500">
              No blockchain records found yet.
            </div>
          ) : (
            visibleLogs.map((log, index) => (
              <div
                key={index}
                className="bg-white rounded-2xl border border-neutral-200/80 p-4 shadow-xs space-y-3"
              >
                <div className="flex items-start justify-between gap-2">
                  <div className="min-w-0">
                    <div className="flex items-center gap-2 text-xs font-bold text-neutral-900">
                      <span className="w-2 h-2 rounded-full bg-emerald-500 shrink-0" />
                      <span className="truncate">{log.type.replace('_', ' ')}</span>
                    </div>
                    <p className="text-sm font-bold text-neutral-900 mt-1">
                      {log.emergency || log.donor || 'Global Pool'}
                    </p>
                    {log.hospital && (
                      <p className="text-xs text-neutral-500 truncate">{log.hospital}</p>
                    )}
                  </div>
                  <div className="text-right shrink-0">
                    <div className="text-base font-extrabold text-neutral-900 tabular-nums">
                      {formatCurrency(log.amount)}
                    </div>
                    <span className="inline-flex items-center gap-1 px-2 py-0.5 rounded-full bg-emerald-50 text-emerald-700 text-[11px] font-bold mt-1">
                      <CheckCircle className="w-3 h-3" />
                      Verified
                    </span>
                  </div>
                </div>

                <div className="pt-2.5 border-t border-neutral-100 space-y-2">
                  <div className="flex items-center justify-between text-xs text-neutral-500 tabular-nums">
                    <span>Timestamp</span>
                    <span>{formatDate(log.timestamp)}</span>
                  </div>
                  <div>
                    <span className="block text-[11px] font-semibold text-neutral-400 uppercase tracking-wider mb-1">
                      Transaction Hash
                    </span>
                    <HashBadge hash={log.tx_hash} />
                  </div>
                </div>
              </div>
            ))
          )}
        </div>

        {/* Desktop & Tablet Table (>= md) */}
        <div className="hidden md:block bg-white rounded-3xl border border-neutral-200/80 shadow-sm overflow-hidden">
          <div className="touch-scroll-x">
            <table className="w-full text-left text-xs lg:text-sm">
              <thead className="bg-neutral-50/80 text-neutral-500 font-semibold text-xs uppercase tracking-wider border-b border-neutral-200">
                <tr>
                  <th className="px-6 py-4">Transaction Type</th>
                  <th className="px-6 py-4">Entity / Beneficiary</th>
                  <th className="px-6 py-4">Amount</th>
                  <th className="px-6 py-4">Timestamp</th>
                  <th className="px-6 py-4">Transaction Hash</th>
                  <th className="px-6 py-4 text-right">Verification</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-neutral-100 font-medium text-neutral-700">
                {loading ? (
                  <tr>
                    <td colSpan={6} className="p-0">
                      <LedgerSkeleton rows={4} />
                    </td>
                  </tr>
                ) : visibleLogs.length === 0 ? (
                  <tr>
                    <td colSpan={6} className="px-6 py-12 text-center text-neutral-400">
                      No blockchain records found yet.
                    </td>
                  </tr>
                ) : (
                  visibleLogs.map((log, index) => (
                    <tr key={index} className="hover:bg-neutral-50/60 transition-colors">
                      <td className="px-6 py-4 font-bold text-neutral-900">
                        <div className="flex items-center gap-2 whitespace-nowrap">
                          <span className="w-2 h-2 rounded-full bg-emerald-500 shrink-0" />
                          <span>{log.type.replace('_', ' ')}</span>
                        </div>
                      </td>
                      <td className="px-6 py-4">
                        {log.emergency ? (
                          <span>
                            <strong className="text-neutral-900">{log.emergency}</strong>
                            <span className="text-neutral-500 block text-xs">{log.hospital}</span>
                          </span>
                        ) : (
                          <span>{log.donor || 'Global Pool'}</span>
                        )}
                      </td>
                      <td className="px-6 py-4 font-bold text-neutral-900 tabular-nums whitespace-nowrap">
                        {formatCurrency(log.amount)}
                      </td>
                      <td className="px-6 py-4 text-xs text-neutral-500 tabular-nums whitespace-nowrap">
                        {formatDate(log.timestamp)}
                      </td>
                      <td className="px-6 py-4">
                        <HashBadge hash={log.tx_hash} />
                      </td>
                      <td className="px-6 py-4 text-right whitespace-nowrap">
                        <span className="inline-flex items-center gap-1 px-2.5 py-1 rounded-full bg-emerald-50 text-emerald-700 text-xs font-bold">
                          <CheckCircle className="w-3 h-3" />
                          Verified
                        </span>
                      </td>
                    </tr>
                  ))
                )}
              </tbody>
            </table>
          </div>
        </div>
      </div>
    </section>
  );
}
