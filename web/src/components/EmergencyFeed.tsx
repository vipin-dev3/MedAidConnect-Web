'use client';

import React, { useState, useEffect, useCallback } from 'react';
import { api } from '@/lib/api';
import { Emergency, RazorpayPaymentResponse } from '@/types';
import { Search, Heart, Hospital, Activity, ShieldCheck, AlertCircle } from 'lucide-react';
import { useAuth } from '@/context/AuthContext';
import AuthModal from './AuthModal';
import confetti from 'canvas-confetti';

export default function EmergencyFeed() {
  const { user } = useAuth();
  const [emergencies, setEmergencies] = useState<Emergency[]>([]);
  const [search, setSearch] = useState('');
  const [priorityFilter, setPriorityFilter] = useState('ALL');
  const [loading, setLoading] = useState(true);
  const [selectedCase, setSelectedCase] = useState<Emergency | null>(null);
  const [donationAmount, setDonationAmount] = useState('2000');
  const [donating, setDonating] = useState(false);
  const [authModalOpen, setAuthModalOpen] = useState(false);

  const fetchEmergencies = useCallback(async () => {
    try {
      const res = await api.get('/emergencies/');
      setEmergencies(res.data);
    } catch (err) {
      console.error('Failed to load emergencies:', err);
    } finally {
      setLoading(false);
    }
  }, []);

  useEffect(() => {
    let active = true;
    const load = async () => {
      try {
        const res = await api.get('/emergencies/');
        if (active) setEmergencies(res.data);
      } catch (err) {
        console.error('Failed to load emergencies:', err);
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
      <section id="emergencies" className="py-20 max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">
        <div className="flex flex-col md:flex-row md:items-end justify-between gap-6 mb-12">
          <div>
            <div className="inline-flex items-center gap-1.5 px-3 py-1 rounded-full bg-red-50 text-red-700 text-xs font-bold uppercase tracking-wider mb-2">
              <span className="w-2 h-2 rounded-full bg-red-600 animate-pulse" />
              Live Cases
            </div>
            <h2 className="text-3xl sm:text-4xl font-extrabold text-neutral-900 tracking-tight">
              Active Medical Emergencies
            </h2>
            <p className="text-sm text-neutral-500 mt-1">
              Every patient verified through clinical records and direct hospital partnerships
            </p>
          </div>

          {/* Search Bar & Filters */}
          <div className="flex flex-col sm:flex-row items-stretch sm:items-center gap-3">
            <div className="relative min-w-[260px]">
              <Search className="absolute left-3.5 top-1/2 -translate-y-1/2 w-4 h-4 text-neutral-400" />
              <input
                type="text"
                value={search}
                onChange={(e) => setSearch(e.target.value)}
                placeholder="Search patient, hospital, disease..."
                className="w-full pl-10 pr-4 py-2.5 bg-white border border-neutral-200 rounded-xl text-xs sm:text-sm focus:outline-none focus:ring-2 focus:ring-amber-500/20 focus:border-amber-500"
              />
            </div>

            <div className="flex items-center gap-1.5 bg-neutral-100 p-1 rounded-xl text-xs font-semibold">
              {['ALL', 'CRITICAL', 'HIGH', 'MEDIUM'].map((p) => (
                <button
                  key={p}
                  onClick={() => setPriorityFilter(p)}
                  className={`px-3 py-1.5 rounded-lg transition-colors ${
                    priorityFilter === p ? 'bg-white text-neutral-900 shadow-sm font-bold' : 'text-neutral-600 hover:text-neutral-900'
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
          <div className="py-20 text-center">
            <div className="w-8 h-8 border-3 border-amber-600 border-t-transparent rounded-full animate-spin mx-auto" />
            <p className="mt-4 text-sm text-neutral-500 font-medium">Fetching verified medical cases...</p>
          </div>
        ) : filtered.length === 0 ? (
          <div className="py-20 text-center bg-white rounded-3xl border border-neutral-100">
            <AlertCircle className="w-10 h-10 text-neutral-400 mx-auto mb-3" />
            <h4 className="text-lg font-bold text-neutral-800">No matching cases found</h4>
            <p className="text-sm text-neutral-500 mt-1">Try broadening your search or clearing priority filters.</p>
          </div>
        ) : (
          <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-6">
            {filtered.map((item) => {
              const raised = Number(item.amount_raised) || 0;
              const needed = Number(item.amount_needed) || 1;
              const percent = Math.min(Math.round((raised / needed) * 100), 100);

              const badgeColor =
                item.priority === 'CRITICAL'
                  ? 'bg-red-50 text-red-700 border-red-200'
                  : item.priority === 'HIGH'
                  ? 'bg-amber-50 text-amber-800 border-amber-200'
                  : 'bg-blue-50 text-blue-700 border-blue-200';

              return (
                <div
                  key={item.id}
                  className="bg-white rounded-3xl border border-neutral-100 shadow-sm hover:shadow-xl hover:border-amber-200/80 transition-all duration-300 p-6 flex flex-col justify-between group"
                >
                  <div>
                    {/* Header: Priority & Verified */}
                    <div className="flex items-center justify-between gap-2 mb-4">
                      <span className={`px-2.5 py-1 rounded-full text-[11px] font-bold border ${badgeColor}`}>
                        {item.priority}
                      </span>
                      <div className="flex items-center gap-1 text-[11px] font-semibold text-emerald-700 bg-emerald-50 px-2 py-0.5 rounded-md">
                        <ShieldCheck className="w-3.5 h-3.5" />
                        <span>Verified</span>
                      </div>
                    </div>

                    {/* Patient & Condition */}
                    <h3 className="text-xl font-bold text-neutral-900 group-hover:text-amber-700 transition-colors">
                      {item.patient_name}
                    </h3>
                    <div className="flex items-center gap-2 mt-1.5 text-xs text-neutral-600 font-medium">
                      <Activity className="w-3.5 h-3.5 text-amber-600 shrink-0" />
                      <span className="truncate">{item.disease}</span>
                    </div>

                    <div className="flex items-center gap-2 mt-1 text-xs text-neutral-500">
                      <Hospital className="w-3.5 h-3.5 text-neutral-400 shrink-0" />
                      <span className="truncate">{item.hospital_name}</span>
                    </div>

                    {/* Funding Progress Bar */}
                    <div className="mt-6">
                      <div className="flex justify-between text-xs font-semibold mb-2">
                        <span className="text-neutral-900">{formatCurrency(raised)}</span>
                        <span className="text-neutral-500">Goal: {formatCurrency(needed)}</span>
                      </div>
                      <div className="w-full h-2.5 bg-neutral-100 rounded-full overflow-hidden">
                        <div
                          className="h-full gold-gradient rounded-full transition-all duration-500"
                          style={{ width: `${percent}%` }}
                        />
                      </div>
                      <div className="text-right text-[11px] font-bold text-amber-700 mt-1">
                        {percent}% Funded
                      </div>
                    </div>
                  </div>

                  {/* Donate Button */}
                  <div className="mt-6 pt-4 border-t border-neutral-100 flex items-center justify-between gap-3">
                    <button
                      type="button"
                      onClick={() => setSelectedCase(item)}
                      className="w-full py-3 rounded-xl gold-gradient text-white text-xs sm:text-sm font-bold shadow-md shadow-amber-500/20 hover:shadow-lg hover:scale-[1.02] transition-all flex items-center justify-center gap-2"
                    >
                      <Heart className="w-4 h-4 fill-white" />
                      Support This Case
                    </button>
                  </div>
                </div>
              );
            })}
          </div>
        )}
      </section>

      {/* Donation Modal for Selected Case */}
      {selectedCase && (
        <div className="fixed inset-0 z-50 flex items-center justify-center p-4 bg-black/40 backdrop-blur-sm">
          <div className="bg-white rounded-3xl shadow-2xl border border-neutral-100 p-8 max-w-md w-full relative">
            <button
              onClick={() => setSelectedCase(null)}
              className="absolute top-6 right-6 p-2 rounded-full text-neutral-400 hover:text-neutral-700 hover:bg-neutral-100"
            >
              ✕
            </button>

            <div className="mb-6">
              <span className="text-xs font-bold text-amber-600 uppercase tracking-wider block mb-1">
                Direct Hospital Escrow
              </span>
              <h3 className="text-2xl font-bold text-neutral-900">
                Support {selectedCase.patient_name}
              </h3>
              <p className="text-xs text-neutral-500 mt-0.5">
                Treatment for {selectedCase.disease} at {selectedCase.hospital_name}
              </p>
            </div>

            <div className="mb-6">
              <label className="block text-xs font-bold text-neutral-600 uppercase tracking-wider mb-2">
                Donation Amount (₹)
              </label>
              <div className="grid grid-cols-4 gap-2 mb-3">
                {[500, 1000, 2500, 5000].map((amt) => (
                  <button
                    key={amt}
                    type="button"
                    onClick={() => setDonationAmount(amt.toString())}
                    className={`py-2 rounded-lg text-xs font-bold border transition-colors ${
                      donationAmount === amt.toString()
                        ? 'gold-gradient text-white border-transparent'
                        : 'bg-neutral-50 text-neutral-700 border-neutral-200 hover:bg-neutral-100'
                    }`}
                  >
                    ₹{amt}
                  </button>
                ))}
              </div>
              <input
                type="number"
                value={donationAmount}
                onChange={(e) => setDonationAmount(e.target.value)}
                className="w-full px-4 py-3 bg-neutral-50 border border-neutral-200 rounded-xl font-bold text-xl text-neutral-900 focus:outline-none focus:ring-2 focus:ring-amber-500/20"
                placeholder="Enter custom amount"
              />
            </div>

            <button
              type="button"
              onClick={handleDonateToCase}
              disabled={donating}
              className="w-full py-4 gold-gradient text-white font-bold rounded-2xl shadow-xl shadow-amber-500/25 hover:shadow-2xl transition-all flex items-center justify-center gap-2"
            >
              {donating ? (
                <div className="w-5 h-5 border-2 border-white/30 border-t-white rounded-full animate-spin" />
              ) : (
                <>
                  <Heart className="w-5 h-5 fill-white" />
                  Donate ₹{donationAmount} to Patient
                </>
              )}
            </button>
          </div>
        </div>
      )}

      <AuthModal isOpen={authModalOpen} onClose={() => setAuthModalOpen(false)} />
    </>
  );
}
