'use client';

import React, { useState, useEffect, useCallback } from 'react';
import { api } from '@/lib/api';
import { Emergency, RazorpayPaymentResponse } from '@/types';
import { Search, Heart, Hospital, Activity, ShieldCheck, AlertCircle, RefreshCw } from 'lucide-react';
import { useAuth } from '@/context/AuthContext';
import AuthModal from './AuthModal';
import ResponsiveModal from './ResponsiveModal';
import { EmergencyCardSkeleton, ColdStartNotice } from './LoadingSkeleton';
import confetti from 'canvas-confetti';

export default function EmergencyFeed() {
  const { user } = useAuth();
  const [emergencies, setEmergencies] = useState<Emergency[]>([]);
  const [search, setSearch] = useState('');
  const [priorityFilter, setPriorityFilter] = useState('ALL');
  const [loading, setLoading] = useState(true);
  const [loadError, setLoadError] = useState(false);
  const [selectedCase, setSelectedCase] = useState<Emergency | null>(null);
  const [donationAmount, setDonationAmount] = useState('2000');
  const [donating, setDonating] = useState(false);
  const [authModalOpen, setAuthModalOpen] = useState(false);

  const fetchEmergencies = useCallback(async () => {
    try {
      setLoading(true);
      setLoadError(false);
      const res = await api.get('/emergencies/');
      setEmergencies(res.data);
    } catch (err) {
      console.error('Failed to load emergencies:', err);
      setLoadError(true);
    } finally {
      setLoading(false);
    }
  }, []);

  useEffect(() => {
    let active = true;
    const load = async () => {
      try {
        const res = await api.get('/emergencies/');
        if (active) {
          setEmergencies(res.data);
          setLoadError(false);
        }
      } catch (err) {
        console.error('Failed to load emergencies:', err);
        if (active) setLoadError(true);
      } finally {
        if (active) setLoading(false);
      }
    };
    void load();
    return () => {
      active = false;
    };
  }, []);

  const filtered = emergencies.filter((e) => {
    const matchSearch =
      e.patient_name.toLowerCase().includes(search.toLowerCase()) ||
      e.disease.toLowerCase().includes(search.toLowerCase()) ||
      e.hospital_name.toLowerCase().includes(search.toLowerCase());
    const matchPriority = priorityFilter === 'ALL' || e.priority === priorityFilter;
    return matchSearch && matchPriority;
  });

  const formatCurrency = (val: number) => {
    return new Intl.NumberFormat('en-IN', {
      style: 'currency',
      currency: 'INR',
      maximumFractionDigits: 0,
    }).format(val);
  };

  const handleDonateToCase = async () => {
    if (!user) {
      setAuthModalOpen(true);
      return;
    }

    if (!selectedCase) return;
    const numAmount = parseFloat(donationAmount);
    if (isNaN(numAmount) || numAmount <= 0) return;

    try {
      setDonating(true);
      const { data: order } = await api.post('/create-order/', {
        amount: numAmount,
        emergency_id: selectedCase.id,
      });

      const options = {
        key: process.env.NEXT_PUBLIC_RAZORPAY_KEY || order.key_id || '',
        amount: order.amount,
        currency: 'INR',
        name: `Emergency: ${selectedCase.patient_name}`,
        description: `Direct Aid via ${selectedCase.hospital_name}`,
        order_id: order.id,
        prefill: {
          name: user.username,
          email: user.email,
        },
        theme: {
          color: '#d4a017',
        },
        handler: async function (response: RazorpayPaymentResponse) {
          try {
            await api.post('/verify-payment/', {
              razorpay_order_id: response.razorpay_order_id,
              razorpay_payment_id: response.razorpay_payment_id,
              razorpay_signature: response.razorpay_signature,
              amount: numAmount,
              emergency_id: selectedCase.id,
            });

            confetti({
              particleCount: 120,
              spread: 80,
              origin: { y: 0.6 },
            });

            setSelectedCase(null);
            void fetchEmergencies();
          } catch (err) {
            console.error('Donation verification error:', err);
          }
        },
      };

      if (window.Razorpay) {
        const rzp = new window.Razorpay(options);
        rzp.open();
      }
    } catch (err) {
      console.error('Failed to initiate donation:', err);
    } finally {
      setDonating(false);
    }
  };

  return (
    <>
      <section id="emergencies" className="py-16 sm:py-20 max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">
        <div className="flex flex-col lg:flex-row lg:items-end justify-between gap-6 mb-10 sm:mb-12">
          <div>
            <div className="inline-flex items-center gap-1.5 px-3 py-1 rounded-full bg-red-50 dark:bg-red-500/15 text-red-700 dark:text-red-300 border border-transparent dark:border-red-500/30 text-xs font-bold uppercase tracking-wider mb-2">
              <span className="w-2 h-2 rounded-full bg-red-600 dark:bg-red-400 animate-pulse motion-reduce:animate-none" />
              Live Cases
            </div>
            <h2 className="text-fluid-h2 font-extrabold text-neutral-900 dark:text-neutral-50 tracking-tight">
              Active Medical Emergencies
            </h2>
            <p className="text-sm text-neutral-600 dark:text-neutral-400 mt-1">
              Every patient verified through clinical records and direct hospital partnerships
            </p>
          </div>

          {/* Search Bar & Filters */}
          <div className="flex flex-col sm:flex-row items-stretch sm:items-center gap-3 w-full lg:w-auto">
            <div className="relative w-full sm:w-64 lg:w-72">
              <Search className="absolute left-3.5 top-1/2 -translate-y-1/2 w-4 h-4 text-neutral-400" />
              <input
                type="search"
                inputMode="search"
                autoComplete="off"
                value={search}
                onChange={(e) => setSearch(e.target.value)}
                placeholder="Search patient, hospital, disease..."
                aria-label="Search active medical emergencies"
                className="w-full min-h-[44px] pl-10 pr-4 py-2.5 bg-white dark:bg-[#131720] border border-neutral-200 dark:border-[#262B36] text-neutral-900 dark:text-neutral-100 rounded-xl text-base sm:text-sm focus:outline-none focus:ring-2 focus:ring-amber-500/20 focus:border-amber-500"
              />
            </div>

            <div className="touch-scroll-x no-scrollbar flex items-center gap-1.5 bg-neutral-100 dark:bg-[#131720] border border-transparent dark:border-[#262B36] p-1 rounded-xl text-xs font-semibold">
              {['ALL', 'CRITICAL', 'HIGH', 'MEDIUM'].map((p) => (
                <button
                  key={p}
                  type="button"
                  onClick={() => setPriorityFilter(p)}
                  className={`min-h-[44px] lg:min-h-[40px] px-3.5 rounded-lg transition-colors whitespace-nowrap shrink-0 ${
                    priorityFilter === p
                      ? 'bg-white dark:bg-[#232938] text-neutral-900 dark:text-amber-300 shadow-sm font-bold'
                      : 'text-neutral-600 dark:text-neutral-400 hover:text-neutral-900 dark:hover:text-neutral-100'
                  }`}
                >
                  {p}
                </button>
              ))}
            </div>
          </div>
        </div>

        {/* Emergency Cards Grid */}
        {loading ? (
          <div>
            <ColdStartNotice active={loading} />
            <EmergencyCardSkeleton count={3} />
          </div>
        ) : loadError ? (
          <div className="py-16 px-4 text-center bg-white dark:bg-[#131720] rounded-3xl border border-neutral-200/80 dark:border-[#262B36] space-y-4">
            <AlertCircle className="w-10 h-10 text-amber-600 dark:text-amber-400 mx-auto" />
            <div>
              <h4 className="text-lg font-bold text-neutral-900 dark:text-neutral-50">Unable to load emergency cases</h4>
              <p className="text-sm text-neutral-500 dark:text-neutral-400 mt-1">
                The backend server may still be waking up. Tap below to retry.
              </p>
            </div>
            <button
              type="button"
              onClick={fetchEmergencies}
              className="min-h-[44px] px-5 py-2.5 rounded-xl gold-gradient text-white text-xs font-bold inline-flex items-center gap-2 shadow-sm"
            >
              <RefreshCw className="w-3.5 h-3.5" />
              <span>Retry Loading Cases</span>
            </button>
          </div>
        ) : filtered.length === 0 ? (
          <div className="py-16 px-4 text-center bg-white dark:bg-[#131720] rounded-3xl border border-neutral-100 dark:border-[#262B36]">
            <AlertCircle className="w-10 h-10 text-neutral-400 mx-auto mb-3" />
            <h4 className="text-lg font-bold text-neutral-800 dark:text-neutral-100">No matching cases found</h4>
            <p className="text-sm text-neutral-500 dark:text-neutral-400 mt-1">Try broadening your search or clearing priority filters.</p>
          </div>
        ) : (
          <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-5 sm:gap-6">
            {filtered.map((item) => {
              const raised = Number(item.amount_raised) || 0;
              const needed = Number(item.amount_needed) || 1;
              const percent = Math.min(Math.round((raised / needed) * 100), 100);

              const badgeColor =
                item.priority === 'CRITICAL'
                  ? 'bg-red-50 dark:bg-red-500/15 text-red-700 dark:text-red-300 border-red-200 dark:border-red-500/30'
                  : item.priority === 'HIGH'
                  ? 'bg-amber-50 dark:bg-amber-500/15 text-amber-800 dark:text-amber-300 border-amber-200 dark:border-amber-500/30'
                  : 'bg-blue-50 dark:bg-blue-500/15 text-blue-700 dark:text-blue-300 border-blue-200 dark:border-blue-500/30';

              return (
                <div
                  key={item.id}
                  className="bg-white dark:bg-[#131720] rounded-3xl border border-neutral-200/70 dark:border-[#262B36] shadow-sm hover:shadow-xl hover:border-amber-200/80 dark:hover:border-amber-400/40 transition-all duration-300 p-5 sm:p-6 flex flex-col justify-between group"
                >
                  <div>
                    {/* Header: Priority & Verified */}
                    <div className="flex items-center justify-between gap-2 mb-4">
                      <span className={`px-2.5 py-1 rounded-full text-[11px] font-bold border ${badgeColor}`}>
                        {item.priority}
                      </span>
                      <div className="flex items-center gap-1 text-[11px] font-semibold text-emerald-700 dark:text-emerald-300 bg-emerald-50 dark:bg-emerald-500/15 border border-transparent dark:border-emerald-500/30 px-2.5 py-1 rounded-md">
                        <ShieldCheck className="w-3.5 h-3.5 shrink-0" />
                        <span>Verified</span>
                      </div>
                    </div>

                    {/* Patient & Condition */}
                    <h3 className="text-xl font-bold text-neutral-900 dark:text-neutral-50 group-hover:text-amber-700 dark:group-hover:text-amber-300 transition-colors">
                      {item.patient_name}
                    </h3>
                    <div className="flex items-center gap-2 mt-1.5 text-xs text-neutral-600 dark:text-neutral-300 font-medium">
                      <Activity className="w-3.5 h-3.5 text-amber-600 dark:text-amber-400 shrink-0" />
                      <span className="truncate">{item.disease}</span>
                    </div>

                    <div className="flex items-center gap-2 mt-1 text-xs text-neutral-500 dark:text-neutral-400">
                      <Hospital className="w-3.5 h-3.5 text-neutral-400 shrink-0" />
                      <span className="truncate">{item.hospital_name}</span>
                    </div>

                    {/* Funding Progress Bar */}
                    <div className="mt-6">
                      <div className="flex justify-between gap-2 text-xs font-semibold mb-2 tabular-nums">
                        <span className="text-neutral-900 dark:text-neutral-100">{formatCurrency(raised)}</span>
                        <span className="text-neutral-500 dark:text-neutral-400">Goal: {formatCurrency(needed)}</span>
                      </div>
                      <div className="w-full h-2.5 bg-neutral-100 dark:bg-[#1B202C] rounded-full overflow-hidden">
                        <div
                          className="h-full gold-gradient rounded-full transition-all duration-500"
                          style={{ width: `${percent}%` }}
                        />
                      </div>
                      <div className="text-right text-[11px] font-bold text-amber-700 dark:text-amber-300 mt-1 tabular-nums">
                        {percent}% Funded
                      </div>
                    </div>
                  </div>

                  {/* Donate Button */}
                  <div className="mt-6 pt-4 border-t border-neutral-100 dark:border-[#262B36] flex items-center justify-between gap-3">
                    <button
                      type="button"
                      onClick={() => setSelectedCase(item)}
                      className="w-full min-h-[48px] py-3 px-4 rounded-xl gold-gradient text-white text-sm font-bold shadow-md shadow-amber-500/20 hover:shadow-lg hover:scale-[1.01] transition-all flex items-center justify-center gap-2"
                    >
                      <Heart className="w-4 h-4 fill-white shrink-0" />
                      <span>Support This Case</span>
                    </button>
                  </div>
                </div>
              );
            })}
          </div>
        )}
      </section>

      {/* Donation Bottom Sheet / Modal for Selected Case */}
      <ResponsiveModal
        isOpen={Boolean(selectedCase)}
        onClose={() => setSelectedCase(null)}
        maxWidthClass="max-w-md"
        ariaLabel="Support emergency medical case"
      >
        {selectedCase && (
          <div>
            <div className="mb-6 pr-8">
              <span className="text-xs font-bold text-amber-700 dark:text-amber-400 uppercase tracking-wider block mb-1">
                Direct Hospital Escrow
              </span>
              <h3 className="text-2xl font-bold text-neutral-900 dark:text-neutral-50">
                Support {selectedCase.patient_name}
              </h3>
              <p className="text-xs text-neutral-500 dark:text-neutral-400 mt-1">
                Treatment for {selectedCase.disease} at {selectedCase.hospital_name}
              </p>
            </div>

            <div className="mb-6">
              <label
                htmlFor="feed-donation-amount"
                className="block text-xs font-bold text-neutral-600 dark:text-neutral-300 uppercase tracking-wider mb-2"
              >
                Donation Amount (₹)
              </label>
              <div className="grid grid-cols-2 sm:grid-cols-4 gap-2 mb-3">
                {[500, 1000, 2500, 5000].map((amt) => (
                  <button
                    key={amt}
                    type="button"
                    onClick={() => setDonationAmount(amt.toString())}
                    className={`min-h-[44px] rounded-xl text-xs sm:text-sm font-bold border tabular-nums transition-colors ${
                      donationAmount === amt.toString()
                        ? 'gold-gradient text-white border-transparent'
                        : 'bg-neutral-50 dark:bg-[#1B202C] text-neutral-700 dark:text-neutral-200 border-neutral-200 dark:border-[#2A303E] hover:bg-neutral-100 dark:hover:bg-[#232938]'
                    }`}
                  >
                    ₹{amt}
                  </button>
                ))}
              </div>
              <input
                id="feed-donation-amount"
                type="number"
                inputMode="decimal"
                min="1"
                value={donationAmount}
                onChange={(e) => setDonationAmount(e.target.value)}
                className="w-full min-h-[52px] px-4 py-3 bg-neutral-50 dark:bg-[#1B202C] border border-neutral-200 dark:border-[#2A303E] rounded-xl font-bold text-xl text-neutral-900 dark:text-neutral-50 tabular-nums focus:outline-none focus:ring-2 focus:ring-amber-500/20"
                placeholder="Enter custom amount"
              />
            </div>

            <button
              type="button"
              onClick={handleDonateToCase}
              disabled={donating}
              className="w-full min-h-[52px] py-3.5 px-4 gold-gradient text-white font-bold rounded-2xl shadow-xl shadow-amber-500/25 hover:shadow-2xl transition-all flex items-center justify-center gap-2 text-base tabular-nums"
            >
              {donating ? (
                <div className="w-5 h-5 border-2 border-white/30 border-t-white rounded-full animate-spin" />
              ) : (
                <>
                  <Heart className="w-5 h-5 fill-white shrink-0" />
                  <span>Donate ₹{donationAmount} to Patient</span>
                </>
              )}
            </button>
          </div>
        )}
      </ResponsiveModal>

      <AuthModal isOpen={authModalOpen} onClose={() => setAuthModalOpen(false)} />
    </>
  );
}
