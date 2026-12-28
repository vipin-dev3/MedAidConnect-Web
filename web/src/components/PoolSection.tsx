'use client';

import React, { useState, useEffect, useCallback } from 'react';
import { api } from '@/lib/api';
import { PoolStatus, RazorpayPaymentResponse } from '@/types';
import { Shield, Activity, CheckCircle2, Heart, RefreshCw } from 'lucide-react';
import confetti from 'canvas-confetti';
import { useAuth } from '@/context/AuthContext';
import AuthModal from './AuthModal';
import { Skeleton, ColdStartNotice } from './LoadingSkeleton';

export default function PoolSection() {
  const { user } = useAuth();
  const [status, setStatus] = useState<PoolStatus | null>(null);
  const [statusLoading, setStatusLoading] = useState<boolean>(true);
  const [statusError, setStatusError] = useState<boolean>(false);
  const [amount, setAmount] = useState<number>(5000);
  const [customAmount, setCustomAmount] = useState<string>('5000');
  const [loading, setLoading] = useState<boolean>(false);
  const [authModalOpen, setAuthModalOpen] = useState<boolean>(false);

  const presets = [1000, 2000, 5000, 10000];

  const fetchPoolStatus = useCallback(async () => {
    try {
      setStatusLoading(true);
      setStatusError(false);
      const res = await api.get('/pool/status/');
      setStatus(res.data);
    } catch (err) {
      console.error('Failed to load pool status:', err);
      setStatusError(true);
    } finally {
      setStatusLoading(false);
    }
  }, []);

  useEffect(() => {
    let active = true;
    const load = async () => {
      try {
        const res = await api.get('/pool/status/');
        if (active) {
          setStatus(res.data);
          setStatusError(false);
        }
      } catch (err) {
        console.error('Failed to load pool status:', err);
        if (active) setStatusError(true);
      } finally {
        if (active) setStatusLoading(false);
      }
    };
    void load();
    return () => {
      active = false;
    };
  }, []);

  const handlePreset = (val: number) => {
    setAmount(val);
    setCustomAmount(val.toString());
  };

  const handleCustomChange = (e: React.ChangeEvent<HTMLInputElement>) => {
    setCustomAmount(e.target.value);
    const num = parseFloat(e.target.value);
    if (!isNaN(num)) setAmount(num);
  };

  const handleDonate = async () => {
    if (!user) {
      setAuthModalOpen(true);
      return;
    }

    if (!amount || amount <= 0) return;

    try {
      setLoading(true);
      // 1. Create Order with Django backend
      const { data: order } = await api.post('/create-order/', {
        amount: amount,
        emergency_id: null, // Global Pool
      });

      // 2. Open Razorpay Checkout
      const options = {
        key: process.env.NEXT_PUBLIC_RAZORPAY_KEY || order.key_id || '',
        amount: order.amount,
        currency: 'INR',
        name: 'MedAidConnect Global Pool',
        description: 'Zero-Misuse Emergency Medical Fund',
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
              amount: amount,
              emergency_id: null,
            });

            // Trigger celebration confetti
            confetti({
              particleCount: 100,
              spread: 70,
              origin: { y: 0.6 },
            });

            void fetchPoolStatus();
          } catch (verifyErr) {
            console.error('Payment verification failed:', verifyErr);
          }
        },
      };

      // Load Razorpay dynamically if not already loaded
      if (typeof window !== 'undefined') {
        const loadScript = () => {
          return new Promise<boolean>((resolve) => {
            if (window.Razorpay) {
              resolve(true);
              return;
            }
            const script = document.createElement('script');
            script.src = 'https://checkout.razorpay.com/v1/checkout.js';
            script.onload = () => resolve(true);
            document.body.appendChild(script);
          });
        };

        await loadScript();
        if (window.Razorpay) {
          const rzp = new window.Razorpay(options);
          rzp.open();
        }
      }
    } catch (err) {
      console.error('Payment initiation error:', err);
    } finally {
      setLoading(false);
    }
  };

  const formatCurrency = (val: number) => {
    return new Intl.NumberFormat('en-IN', {
      style: 'currency',
      currency: 'INR',
      maximumFractionDigits: 0,
    }).format(val);
  };

  const fillPercent = Math.min(status?.fill_percentage || 0, 100);

  return (
    <>
      <section id="pool" className="py-16 sm:py-20 bg-neutral-900 dark:bg-[#0E1117] text-white relative overflow-hidden dark:border-y dark:border-[#222836]">
        {/* Subtle decorative circles */}
        <div className="absolute top-0 right-0 w-72 h-72 sm:w-96 sm:h-96 bg-amber-500/10 rounded-full blur-3xl pointer-events-none" />
        <div className="absolute bottom-0 left-0 w-72 h-72 sm:w-96 sm:h-96 bg-emerald-500/5 rounded-full blur-3xl pointer-events-none" />

        <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">
          <div className="text-center max-w-3xl mx-auto mb-10 sm:mb-14">
            <div className="inline-flex items-center gap-2 px-3.5 py-1.5 rounded-full bg-amber-500/15 border border-amber-500/30 text-amber-300 text-xs font-semibold mb-4">
              <Shield className="w-3.5 h-3.5 shrink-0" />
              <span>Collective Humanitarian Reserve</span>
            </div>
            <h2 className="text-fluid-h1 font-extrabold tracking-tight text-white">
              Medical Emergency Pool
            </h2>
            <p className="mt-4 text-fluid-body text-neutral-300">
              When life-or-death emergencies cannot wait for individual crowdfunding campaigns, platform administrators disburse funds immediately from this reserve directly to partner hospitals.
            </p>
          </div>

          <div className="max-w-5xl mx-auto">
            <ColdStartNotice active={statusLoading} dark />
          </div>

          <div className="grid grid-cols-1 lg:grid-cols-12 gap-6 sm:gap-8 items-stretch max-w-5xl mx-auto">
            {/* Left: Pool Status Gauge Card */}
            <div className="lg:col-span-6 p-6 sm:p-8 rounded-3xl bg-neutral-800/85 dark:bg-[#131720] border border-neutral-700/70 dark:border-[#262B36] backdrop-blur-md flex flex-col justify-between">
              {statusLoading ? (
                <div className="space-y-6" role="status" aria-label="Loading pool reserve status">
                  <div className="flex items-center justify-between text-neutral-300 text-sm font-medium gap-2">
                    <span>Active Reserve</span>
                    <span className="text-amber-300 font-bold flex items-center gap-1.5 text-xs">
                      <Activity className="w-3.5 h-3.5 animate-pulse motion-reduce:animate-none" />
                      Connecting...
                    </span>
                  </div>
                  <Skeleton dark className="h-11 sm:h-12 w-48" />
                  <div className="space-y-2.5 pt-2">
                    <div className="flex justify-between">
                      <Skeleton dark className="h-3.5 w-32" />
                      <Skeleton dark className="h-3.5 w-16" />
                    </div>
                    <Skeleton dark className="h-3.5 w-full rounded-full" />
                  </div>
                  <div className="pt-6 border-t border-neutral-700/70 grid grid-cols-2 gap-4">
                    <div className="space-y-2">
                      <Skeleton dark className="h-3 w-24" />
                      <Skeleton dark className="h-6 w-28" />
                    </div>
                    <div className="space-y-2">
                      <Skeleton dark className="h-3 w-24" />
                      <Skeleton dark className="h-6 w-28" />
                    </div>
                  </div>
                </div>
              ) : statusError && !status ? (
                <div className="flex flex-col items-start justify-center gap-4 py-6">
                  <div>
                    <span className="text-xs font-bold uppercase tracking-wider text-amber-300">
                      Reserve Sync Paused
                    </span>
                    <p className="text-sm text-neutral-300 mt-1">
                      Unable to reach the backend pool service right now.
                    </p>
                  </div>
                  <button
                    type="button"
                    onClick={fetchPoolStatus}
                    className="min-h-[44px] px-4 py-2 rounded-xl bg-amber-500/20 border border-amber-400/40 text-amber-200 text-xs font-bold inline-flex items-center gap-2 hover:bg-amber-500/30 transition-colors"
                  >
                    <RefreshCw className="w-3.5 h-3.5" />
                    Retry Connection
                  </button>
                </div>
              ) : (
                <>
                  <div>
                    <div className="flex items-center justify-between text-neutral-300 text-sm mb-2 font-medium gap-2">
                      <span>Active Reserve</span>
                      <span className="text-amber-300 font-bold flex items-center gap-1.5 text-xs">
                        <Activity className="w-3.5 h-3.5 motion-reduce:animate-none" />
                        Live Sync
                      </span>
                    </div>

                    <div className="text-3xl sm:text-5xl font-black text-white tracking-tight tabular-nums break-words">
                      {formatCurrency(status?.current_balance || 0)}
                    </div>

                    <div className="mt-7">
                      <div className="flex flex-wrap justify-between gap-2 text-xs text-neutral-300 mb-2 font-medium tabular-nums">
                        <span>Capacity: {formatCurrency(status?.max_capacity || 2000000)}</span>
                        <span className="font-bold text-amber-300">{status?.fill_percentage || 0}% Funded</span>
                      </div>
                      <div className="w-full h-3.5 bg-neutral-700/90 rounded-full overflow-hidden">
                        <div
                          className="h-full gold-gradient rounded-full transition-all duration-700"
                          style={{ width: `${fillPercent}%` }}
                        />
                      </div>
                    </div>
                  </div>

                  <div className="mt-8 pt-6 border-t border-neutral-700/70 grid grid-cols-2 gap-4 text-left tabular-nums">
                    <div>
                      <span className="text-xs text-neutral-400">Total Received</span>
                      <p className="text-base sm:text-lg font-bold text-neutral-100 mt-0.5">
                        {formatCurrency(status?.total_received || 0)}
                      </p>
                    </div>
                    <div>
                      <span className="text-xs text-neutral-400">Total Disbursed</span>
                      <p className="text-base sm:text-lg font-bold text-emerald-400 mt-0.5">
                        {formatCurrency(status?.total_disbursed || 0)}
                      </p>
                    </div>
                  </div>
                </>
              )}
            </div>

            {/* Right: Donation Action Card */}
            <div className="lg:col-span-6 p-6 sm:p-8 rounded-3xl bg-white dark:bg-[#131720] text-neutral-900 dark:text-neutral-100 dark:border dark:border-[#262B36] shadow-2xl">
              <h3 className="text-xl font-bold text-neutral-900 dark:text-neutral-50 mb-1">
                Contribute to Pool
              </h3>
              <p className="text-xs text-neutral-500 dark:text-neutral-400 mb-6">
                Tax-exempt eligible • Direct hospital escrow disbursement
              </p>

              {/* Amount Presets */}
              <div className="grid grid-cols-2 sm:grid-cols-4 gap-2.5 mb-6">
                {presets.map((val) => (
                  <button
                    key={val}
                    type="button"
                    onClick={() => handlePreset(val)}
                    className={`min-h-[44px] px-2 rounded-xl text-sm font-bold border transition-all tabular-nums ${
                      amount === val
                        ? 'gold-gradient text-white border-transparent shadow-md shadow-amber-500/20'
                        : 'bg-neutral-50 dark:bg-[#1B202C] border-neutral-200 dark:border-[#2A303E] text-neutral-800 dark:text-neutral-200 hover:bg-neutral-100 dark:hover:bg-[#232938]'
                    }`}
                  >
                    ₹{val.toLocaleString('en-IN')}
                  </button>
                ))}
              </div>

              {/* Custom Input */}
              <div className="mb-6">
                <label
                  htmlFor="pool-contribution-amount"
                  className="block text-xs font-bold text-neutral-700 dark:text-neutral-300 uppercase tracking-wider mb-2"
                >
                  Contribution Amount (₹)
                </label>
                <div className="relative">
                  <span className="absolute left-4 top-1/2 -translate-y-1/2 text-2xl font-bold text-amber-600 dark:text-amber-400">
                    ₹
                  </span>
                  <input
                    id="pool-contribution-amount"
                    type="number"
                    inputMode="decimal"
                    min="1"
                    value={customAmount}
                    onChange={handleCustomChange}
                    className="w-full min-h-[52px] pl-10 pr-4 py-3 bg-neutral-50 dark:bg-[#1B202C] border border-neutral-200 dark:border-[#2A303E] rounded-xl text-2xl font-bold text-neutral-900 dark:text-neutral-50 tabular-nums focus:outline-none focus:ring-2 focus:ring-amber-500/30 focus:border-amber-500"
                    placeholder="Enter amount"
                  />
                </div>
              </div>

              {/* Action Button */}
              <button
                type="button"
                onClick={handleDonate}
                disabled={loading}
                className="w-full min-h-[52px] py-3.5 px-4 gold-gradient text-white font-bold rounded-2xl shadow-xl shadow-amber-500/25 hover:shadow-2xl hover:scale-[1.01] transition-all flex items-center justify-center gap-2 text-base tabular-nums disabled:opacity-60"
              >
                {loading ? (
                  <div className="w-5 h-5 border-2 border-white/30 border-t-white rounded-full animate-spin" />
                ) : (
                  <>
                    <Heart className="w-5 h-5 fill-white shrink-0" />
                    <span>Contribute {formatCurrency(amount)}</span>
                  </>
                )}
              </button>

              <div className="mt-4 flex items-center justify-center gap-2 text-neutral-500 text-xs">
                <CheckCircle2 className="w-4 h-4 text-emerald-600 shrink-0" />
                <span>Zero platform deduction guarantee</span>
              </div>
            </div>
          </div>
        </div>
      </section>

      <AuthModal isOpen={authModalOpen} onClose={() => setAuthModalOpen(false)} />
    </>
  );
}
