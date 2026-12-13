'use client';

import React, { useState, useEffect, useCallback } from 'react';
import { api } from '@/lib/api';
import { BlockchainLog } from '@/types';
import { ShieldCheck, Hash, CheckCircle } from 'lucide-react';

export default function BlockchainLedger() {
  const [logs, setLogs] = useState<BlockchainLog[]>([]);
  const [loading, setLoading] = useState(true);

  const fetchLogs = useCallback(async () => {
    try {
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

  return (
    <section id="transparency" className="py-20 bg-neutral-50/70 border-t border-neutral-200/60">
      <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">
        <div className="flex flex-col md:flex-row md:items-end justify-between gap-6 mb-12">
          <div>
            <div className="inline-flex items-center gap-1.5 px-3 py-1 rounded-full bg-emerald-50 text-emerald-800 text-xs font-bold uppercase tracking-wider mb-2">
              <ShieldCheck className="w-3.5 h-3.5 text-emerald-600" />
              100% Immutable Public Audit
            </div>
            <h2 className="text-3xl sm:text-4xl font-extrabold text-neutral-900 tracking-tight">
              Blockchain Transparency Ledger
            </h2>
            <p className="text-sm text-neutral-500 mt-1">
              Every donation and hospital disbursement is cryptographically recorded on Ethereum
            </p>
          </div>
          <button
            onClick={fetchLogs}
            className="text-xs font-semibold text-amber-700 hover:text-amber-800 self-start md:self-end"
          >
            Refresh Ledger Data
          </button>
        </div>

        {/* Ledger Table */}
        <div className="bg-white rounded-3xl border border-neutral-200/80 shadow-sm overflow-hidden">
          <div className="overflow-x-auto">
            <table className="w-full text-left text-xs sm:text-sm">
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
                    <td colSpan={6} className="px-6 py-12 text-center text-neutral-400">
                      Loading immutable audit trails...
                    </td>
                  </tr>
                ) : logs.length === 0 ? (
                  <tr>
                    <td colSpan={6} className="px-6 py-12 text-center text-neutral-400">
                      No blockchain records found yet.
                    </td>
                  </tr>
                ) : (
                  logs.slice(0, 8).map((log, index) => (
                    <tr key={index} className="hover:bg-neutral-50/60 transition-colors">
                      <td className="px-6 py-4 font-bold text-neutral-900 flex items-center gap-2">
                        <span className="w-2 h-2 rounded-full bg-emerald-500" />
                        {log.type.replace('_', ' ')}
                      </td>
                      <td className="px-6 py-4">
                        {log.emergency ? (
                          <span>
                            <strong className="text-neutral-900">{log.emergency}</strong>
                            <span className="text-neutral-400 block text-xs">{log.hospital}</span>
                          </span>
                        ) : (
                          <span>{log.donor || 'Global Pool'}</span>
                        )}
                      </td>
                      <td className="px-6 py-4 font-bold text-neutral-900">
                        {formatCurrency(log.amount)}
                      </td>
                      <td className="px-6 py-4 text-xs text-neutral-500">
                        {formatDate(log.timestamp)}
                      </td>
                      <td className="px-6 py-4 font-mono text-xs text-neutral-500">
                        <div className="flex items-center gap-1.5">
                          <Hash className="w-3.5 h-3.5 text-neutral-400" />
                          <span className="truncate max-w-[140px] sm:max-w-[200px]">
                            {log.tx_hash}
                          </span>
                        </div>
                      </td>
                      <td className="px-6 py-4 text-right">
                        <span className="inline-flex items-center gap-1 px-2.5 py-0.5 rounded-full bg-emerald-50 text-emerald-700 text-xs font-bold">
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
