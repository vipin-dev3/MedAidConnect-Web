'use client';

import React, { useState, useEffect, useCallback } from 'react';
import { useSearchParams } from 'next/navigation';
import RoleGuard from '@/components/RoleGuard';
import { useAuth } from '@/context/AuthContext';
import { api } from '@/lib/api';
import {
  Emergency,
  DonorStats,
  DonationHistoryRow,
  NotificationItem,
  FeedbackItem,
  RazorpayPaymentResponse,
} from '@/types';
import confetti from 'canvas-confetti';
import {
  Heart,
  Users,
  Building2,
  Activity,
  CheckCircle,
  Bell,
  Send,
  ShieldCheck,
} from 'lucide-react';

function DonorDashboardContent() {
  const { user } = useAuth();
  const searchParams = useSearchParams();
  const activeTab = searchParams.get('tab') || 'overview';

  const [stats, setStats] = useState<DonorStats | null>(null);
  const [history, setHistory] = useState<DonationHistoryRow[]>([]);
  const [emergencies, setEmergencies] = useState<Emergency[]>([]);
  const [notifications, setNotifications] = useState<NotificationItem[]>([]);
  const [feedbacks, setFeedbacks] = useState<FeedbackItem[]>([]);

  // Donation state
  const [selectedCase, setSelectedCase] = useState<Emergency | null>(null);
  const [donationAmount, setDonationAmount] = useState('2000');
  const [donating, setDonating] = useState(false);

  // Feedback form state
  const [feedbackSubject, setFeedbackSubject] = useState('');
  const [feedbackCategory, setFeedbackCategory] = useState('GENERAL');
  const [feedbackMessage, setFeedbackMessage] = useState('');
  const [submittingFeedback, setSubmittingFeedback] = useState(false);
  const [feedbackSuccess, setFeedbackSuccess] = useState(false);

  const fetchDashboardData = useCallback(async () => {
    try {
      const [statsRes, historyRes, casesRes, notifsRes, feedbackRes] = await Promise.allSettled([
        api.get('/donations/my-stats/'),
        api.get('/donations/my-history/'),
        api.get('/emergencies/'),
        api.get('/notifications/'),
        api.get('/feedback/'),
      ]);

      if (statsRes.status === 'fulfilled') setStats(statsRes.value.data);
      if (historyRes.status === 'fulfilled') setHistory(historyRes.value.data);
      if (casesRes.status === 'fulfilled') setEmergencies(casesRes.value.data);
      if (notifsRes.status === 'fulfilled') setNotifications(notifsRes.value.data);
      if (feedbackRes.status === 'fulfilled') setFeedbacks(feedbackRes.value.data);
    } catch (err) {
      console.error('Failed to load donor data:', err);
    }
  }, []);

  useEffect(() => {
    if (!user) return;
    let active = true;
    const load = async () => {
      try {
        const [statsRes, historyRes, casesRes, notifsRes, feedbackRes] = await Promise.allSettled([
          api.get('/donations/my-stats/'),
          api.get('/donations/my-history/'),
          api.get('/emergencies/'),
          api.get('/notifications/'),
          api.get('/feedback/'),
        ]);
        if (!active) return;
        if (statsRes.status === 'fulfilled') setStats(statsRes.value.data);
        if (historyRes.status === 'fulfilled') setHistory(historyRes.value.data);
        if (casesRes.status === 'fulfilled') setEmergencies(casesRes.value.data);
        if (notifsRes.status === 'fulfilled') setNotifications(notifsRes.value.data);
        if (feedbackRes.status === 'fulfilled') setFeedbacks(feedbackRes.value.data);
      } catch (err) {
        console.error('Failed to load donor data:', err);
      }
    };
    void load();
    return () => {
      active = false;
    };
  }, [user]);

  const handleDonate = async () => {
    if (!selectedCase) return;
    const amountNum = parseFloat(donationAmount);
    if (isNaN(amountNum) || amountNum <= 0) return;

    try {
      setDonating(true);
      const { data: order } = await api.post('/create-order/', {
        amount: amountNum,
        emergency_id: selectedCase.id,
      });

      const options = {
        key: process.env.NEXT_PUBLIC_RAZORPAY_KEY || order.key_id || '',
        amount: order.amount,
        currency: 'INR',
        name: `Aid: ${selectedCase.patient_name}`,
        description: `Direct Aid via ${selectedCase.hospital_name}`,
        order_id: order.id,
        prefill: {
          name: user?.username || 'Donor',
          email: user?.email || '',
        },
        theme: { color: '#d4a017' },
        handler: async function (response: RazorpayPaymentResponse) {
          try {
            await api.post('/verify-payment/', {
              razorpay_order_id: response.razorpay_order_id,
              razorpay_payment_id: response.razorpay_payment_id,
              razorpay_signature: response.razorpay_signature,
              amount: amountNum,
              emergency_id: selectedCase.id,
            });

            confetti({ particleCount: 100, spread: 70, origin: { y: 0.6 } });
            setSelectedCase(null);
            void fetchDashboardData();
          } catch (verifyErr) {
            console.error('Verification error:', verifyErr);
          }
        },
      };

      if (window.Razorpay) {
        const rzp = new window.Razorpay(options);
        rzp.open();
      }
    } catch (err) {
      console.error('Donation initiation error:', err);
    } finally {
      setDonating(false);
    }
  };

  const handleSendFeedback = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!feedbackMessage) return;

    try {
      setSubmittingFeedback(true);
      await api.post('/feedback/', {
        subject: feedbackSubject || 'General Feedback',
        category: feedbackCategory,
        message: feedbackMessage,
      });
      setFeedbackSuccess(true);
      setFeedbackSubject('');
      setFeedbackMessage('');
      void fetchDashboardData();
      setTimeout(() => setFeedbackSuccess(false), 4000);
    } catch (err) {
      console.error('Failed to submit feedback:', err);
    } finally {
      setSubmittingFeedback(false);
    }
  };

  const markAllRead = async () => {
    try {
      await api.post('/notifications/mark_all_read/');
      void fetchDashboardData();
    } catch (err) {
      console.error('Failed to mark read:', err);
    }
  };

  const formatCurrency = (val: number) => {
    return new Intl.NumberFormat('en-IN', {
      style: 'currency',
      currency: 'INR',
      maximumFractionDigits: 0,
    }).format(val || 0);
  };

  return (
    <RoleGuard allowedRoles={['DONOR', 'SUPER_ADMIN']}>
      <div className="space-y-8">
        {/* Welcome Header */}
        <div className="bg-white rounded-3xl border border-neutral-200/80 p-6 sm:p-8 shadow-xs flex flex-col md:flex-row md:items-center justify-between gap-4">
          <div>
            <div className="inline-flex items-center gap-1.5 px-3 py-1 rounded-full bg-amber-50 text-amber-800 text-xs font-bold uppercase tracking-wider mb-2">
              <ShieldCheck className="w-3.5 h-3.5 text-amber-600" />
              Verified Humanitarian Donor
            </div>
            <h1 className="text-2xl sm:text-3xl font-extrabold text-neutral-900 tracking-tight">
              Welcome Back, {user?.username}
            </h1>
            <p className="text-xs sm:text-sm text-neutral-500 mt-1">
              Your real-time contributions directly finance emergency surgical care without intermediary cuts.
            </p>
          </div>
          <div className="flex items-center gap-3">
            <span className="px-3.5 py-1.5 rounded-xl bg-neutral-100 text-neutral-800 text-xs font-bold">
              Role: DONOR
            </span>
            <span className="px-3.5 py-1.5 rounded-xl gold-gradient text-white text-xs font-bold shadow-xs">
              Rank: Active Donor
            </span>
          </div>
        </div>

        {/* Tab Content: OVERVIEW */}
        {activeTab === 'overview' && (
          <div className="space-y-8">
            {/* KPI Cards */}
            <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-5">
              <div className="bg-white rounded-2xl border border-neutral-200/80 p-5 shadow-xs">
                <div className="flex items-center justify-between text-neutral-400 mb-2">
                  <span className="text-xs font-semibold uppercase tracking-wider">Total Donated</span>
                  <Heart className="w-4 h-4 text-amber-600" />
                </div>
                <div className="text-2xl font-black text-neutral-900">
                  {formatCurrency(stats?.total_donated || 0)}
                </div>
                <span className="text-[11px] text-emerald-600 font-bold mt-1 block">
                  100% Direct Escrow
                </span>
              </div>

              <div className="bg-white rounded-2xl border border-neutral-200/80 p-5 shadow-xs">
                <div className="flex items-center justify-between text-neutral-400 mb-2">
                  <span className="text-xs font-semibold uppercase tracking-wider">Cases Supported</span>
                  <Activity className="w-4 h-4 text-emerald-600" />
                </div>
                <div className="text-2xl font-black text-neutral-900">
                  {stats?.lives_impacted || 0}
                </div>
                <span className="text-[11px] text-neutral-500 font-medium mt-1 block">
                  Patients aided directly
                </span>
              </div>

              <div className="bg-white rounded-2xl border border-neutral-200/80 p-5 shadow-xs">
                <div className="flex items-center justify-between text-neutral-400 mb-2">
                  <span className="text-xs font-semibold uppercase tracking-wider">Hospitals Backed</span>
                  <Building2 className="w-4 h-4 text-blue-600" />
                </div>
                <div className="text-2xl font-black text-neutral-900">
                  {stats?.hospitals_supported || 0}
                </div>
                <span className="text-[11px] text-neutral-500 font-medium mt-1 block">
                  Partner medical centers
                </span>
              </div>

              <div className="bg-white rounded-2xl border border-neutral-200/80 p-5 shadow-xs">
                <div className="flex items-center justify-between text-neutral-400 mb-2">
                  <span className="text-xs font-semibold uppercase tracking-wider">Contributions</span>
                  <Users className="w-4 h-4 text-purple-600" />
                </div>
                <div className="text-2xl font-black text-neutral-900">
                  {stats?.total_donations_count || 0}
                </div>
                <span className="text-[11px] text-neutral-500 font-medium mt-1 block">
                  Completed transactions
                </span>
              </div>
            </div>

            {/* Active Cases Grid */}
            <div>
              <div className="flex items-center justify-between mb-4">
                <h3 className="text-lg font-bold text-neutral-900">
                  Urgent Active Emergencies Needing Support
                </h3>
                <span className="text-xs text-neutral-500">
                  {emergencies.length} verified cases
                </span>
              </div>

              <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-5">
                {emergencies.slice(0, 3).map((item) => {
                  const raised = Number(item.amount_raised) || 0;
                  const needed = Number(item.amount_needed) || 1;
                  const percent = Math.min(Math.round((raised / needed) * 100), 100);

                  return (
                    <div
                      key={item.id}
                      className="bg-white rounded-2xl border border-neutral-200/80 p-5 shadow-xs flex flex-col justify-between"
                    >
                      <div>
                        <div className="flex items-center justify-between gap-2 mb-3">
                          <span className="px-2 py-0.5 rounded text-[10px] font-bold uppercase bg-red-50 text-red-700">
                            {item.priority}
                          </span>
                          <span className="text-xs text-neutral-400 truncate max-w-[140px]">
                            {item.hospital_name}
                          </span>
                        </div>
                        <h4 className="font-bold text-neutral-900 text-base mb-1">
                          {item.patient_name}
                        </h4>
                        <p className="text-xs text-neutral-500 line-clamp-1 mb-4">
                          {item.disease}
                        </p>

                        <div className="w-full h-2 bg-neutral-100 rounded-full overflow-hidden mb-2">
                          <div
                            className="h-full gold-gradient rounded-full"
                            style={{ width: `${percent}%` }}
                          />
                        </div>
                        <div className="flex justify-between text-xs font-semibold text-neutral-600">
                          <span>{formatCurrency(raised)}</span>
                          <span>{percent}% of {formatCurrency(needed)}</span>
                        </div>
                      </div>

                      <button
                        onClick={() => setSelectedCase(item)}
                        className="mt-5 w-full py-2.5 gold-gradient text-white font-bold text-xs rounded-xl shadow-xs hover:shadow-md transition-all flex items-center justify-center gap-1.5"
                      >
                        <Heart className="w-3.5 h-3.5 fill-white" />
                        Donate Now
                      </button>
                    </div>
                  );
                })}
              </div>
            </div>

            {/* Recent Donations Table */}
            <div className="bg-white rounded-2xl border border-neutral-200/80 shadow-xs overflow-hidden">
              <div className="p-5 border-b border-neutral-100 flex items-center justify-between">
                <h3 className="font-bold text-neutral-900 text-base">
                  Recent Personal Donations
                </h3>
                <span className="text-xs text-neutral-400">Recorded on Ledger</span>
              </div>
              <div className="overflow-x-auto">
                <table className="w-full text-left text-xs">
                  <thead className="bg-neutral-50/70 text-neutral-500 uppercase tracking-wider font-semibold border-b border-neutral-100">
                    <tr>
                      <th className="px-5 py-3">Beneficiary</th>
                      <th className="px-5 py-3">Hospital</th>
                      <th className="px-5 py-3">Amount</th>
                      <th className="px-5 py-3">Status</th>
                      <th className="px-5 py-3">Blockchain Hash</th>
                    </tr>
                  </thead>
                  <tbody className="divide-y divide-neutral-100 text-neutral-700">
                    {history.length === 0 ? (
                      <tr>
                        <td colSpan={5} className="px-5 py-8 text-center text-neutral-400">
                          No donations recorded yet. Support an emergency above!
                        </td>
                      </tr>
                    ) : (
                      history.slice(0, 5).map((row, idx) => (
                        <tr key={idx} className="hover:bg-neutral-50/50">
                          <td className="px-5 py-3.5 font-bold text-neutral-900">
                            {row.patient_name}
                          </td>
                          <td className="px-5 py-3.5 text-neutral-500">{row.hospital}</td>
                          <td className="px-5 py-3.5 font-bold text-neutral-900">
                            {formatCurrency(row.amount)}
                          </td>
                          <td className="px-5 py-3.5">
                            <span className="inline-flex items-center gap-1 text-[11px] font-bold text-emerald-700 bg-emerald-50 px-2 py-0.5 rounded">
                              <CheckCircle className="w-3 h-3" />
                              {row.payment_status}
                            </span>
                          </td>
                          <td className="px-5 py-3.5 font-mono text-[11px] text-neutral-400">
                            {row.blockchain_transaction_hash ? (
                              <span className="truncate max-w-[140px] block">
                                {row.blockchain_transaction_hash}
                              </span>
                            ) : (
                              'Verified in Batch'
                            )}
                          </td>
                        </tr>
                      ))
                    )}
                  </tbody>
                </table>
              </div>
            </div>
          </div>
        )}

        {/* Tab Content: MY DONATIONS */}
        {activeTab === 'donations' && (
          <div className="bg-white rounded-3xl border border-neutral-200/80 shadow-xs overflow-hidden">
            <div className="p-6 border-b border-neutral-100">
              <h2 className="text-xl font-bold text-neutral-900">Unified Donation Ledger</h2>
              <p className="text-xs text-neutral-500 mt-1">
                Complete historical record of direct emergency aid and pool contributions.
              </p>
            </div>
            <div className="overflow-x-auto">
              <table className="w-full text-left text-xs sm:text-sm">
                <thead className="bg-neutral-50 text-neutral-500 uppercase tracking-wider font-semibold border-b border-neutral-100">
                  <tr>
                    <th className="px-6 py-4">Date</th>
                    <th className="px-6 py-4">Cause / Patient</th>
                    <th className="px-6 py-4">Institution</th>
                    <th className="px-6 py-4">Type</th>
                    <th className="px-6 py-4">Amount</th>
                    <th className="px-6 py-4">Status</th>
                  </tr>
                </thead>
                <tbody className="divide-y divide-neutral-100 text-neutral-700">
                  {history.length === 0 ? (
                    <tr>
                      <td colSpan={6} className="px-6 py-12 text-center text-neutral-400">
                        No transactions recorded yet.
                      </td>
                    </tr>
                  ) : (
                    history.map((row, idx) => (
                      <tr key={idx} className="hover:bg-neutral-50/50">
                        <td className="px-6 py-4 text-xs text-neutral-400">
                          {new Date(row.created_at).toLocaleDateString('en-IN', {
                            day: 'numeric',
                            month: 'short',
                            year: 'numeric',
                          })}
                        </td>
                        <td className="px-6 py-4 font-bold text-neutral-900">
                          {row.patient_name}
                        </td>
                        <td className="px-6 py-4 text-neutral-500">{row.hospital}</td>
                        <td className="px-6 py-4 text-xs font-semibold">
                          <span className="px-2 py-0.5 rounded bg-neutral-100 text-neutral-700">
                            {row.type}
                          </span>
                        </td>
                        <td className="px-6 py-4 font-bold text-neutral-900">
                          {formatCurrency(row.amount)}
                        </td>
                        <td className="px-6 py-4">
                          <span className="inline-flex items-center gap-1 text-xs font-bold text-emerald-700 bg-emerald-50 px-2.5 py-0.5 rounded-full">
                            <CheckCircle className="w-3 h-3" />
                            {row.payment_status}
                          </span>
                        </td>
                      </tr>
                    ))
                  )}
                </tbody>
              </table>
            </div>
          </div>
        )}

        {/* Tab Content: ACTIVE EMERGENCIES */}
        {activeTab === 'emergencies' && (
          <div className="space-y-6">
            <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-4">
              <div>
                <h2 className="text-xl font-bold text-neutral-900">All Verified Active Emergencies</h2>
                <p className="text-xs text-neutral-500 mt-0.5">
                  Browse and donate directly to patients undergoing treatment in partner hospitals.
                </p>
              </div>
            </div>

            <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-6">
              {emergencies.map((item) => {
                const raised = Number(item.amount_raised) || 0;
                const needed = Number(item.amount_needed) || 1;
                const percent = Math.min(Math.round((raised / needed) * 100), 100);

                return (
                  <div
                    key={item.id}
                    className="bg-white rounded-3xl border border-neutral-200/80 p-6 shadow-xs flex flex-col justify-between"
                  >
                    <div>
                      <div className="flex items-center justify-between gap-2 mb-4">
                        <span className="px-2.5 py-1 rounded-full text-[11px] font-bold uppercase bg-red-50 text-red-700 border border-red-200">
                          {item.priority}
                        </span>
                        <span className="text-xs font-semibold text-neutral-400">
                          {item.hospital_name}
                        </span>
                      </div>
                      <h3 className="text-lg font-bold text-neutral-900 mb-1">
                        {item.patient_name}
                      </h3>
                      <p className="text-xs text-neutral-500 mb-4">{item.disease}</p>

                      <div className="w-full h-2.5 bg-neutral-100 rounded-full overflow-hidden mb-2">
                        <div
                          className="h-full gold-gradient rounded-full"
                          style={{ width: `${percent}%` }}
                        />
                      </div>
                      <div className="flex justify-between text-xs font-semibold text-neutral-600">
                        <span>{formatCurrency(raised)}</span>
                        <span>{percent}% of {formatCurrency(needed)}</span>
                      </div>
                    </div>

                    <button
                      onClick={() => setSelectedCase(item)}
                      className="mt-6 w-full py-3 gold-gradient text-white font-bold text-xs sm:text-sm rounded-xl shadow-md shadow-amber-500/20 hover:shadow-lg transition-all flex items-center justify-center gap-2"
                    >
                      <Heart className="w-4 h-4 fill-white" />
                      Donate Direct to Hospital
                    </button>
                  </div>
                );
              })}
            </div>
          </div>
        )}

        {/* Tab Content: NOTIFICATIONS */}
        {activeTab === 'notifications' && (
          <div className="bg-white rounded-3xl border border-neutral-200/80 shadow-xs overflow-hidden">
            <div className="p-6 border-b border-neutral-100 flex items-center justify-between">
              <div>
                <h2 className="text-xl font-bold text-neutral-900">Notifications & Case Updates</h2>
                <p className="text-xs text-neutral-500 mt-0.5">
                  Real-time alerts regarding patient recoveries, receipt verification, and platform news.
                </p>
              </div>
              <button
                onClick={markAllRead}
                className="text-xs font-bold text-amber-700 hover:text-amber-800"
              >
                Mark all as read
              </button>
            </div>
            <div className="divide-y divide-neutral-100">
              {notifications.length === 0 ? (
                <div className="py-12 text-center text-neutral-400 text-sm">
                  No notifications yet.
                </div>
              ) : (
                notifications.map((notif, idx) => (
                  <div key={idx} className="p-5 flex items-start gap-4 hover:bg-neutral-50/50">
                    <div className="w-8 h-8 rounded-full bg-amber-50 border border-amber-100 flex items-center justify-center text-amber-600 shrink-0">
                      <Bell className="w-4 h-4" />
                    </div>
                    <div className="flex-1">
                      <h4 className="font-bold text-neutral-900 text-sm">{notif.title}</h4>
                      <p className="text-xs text-neutral-600 mt-1">{notif.message}</p>
                      <span className="text-[10px] text-neutral-400 mt-2 block">
                        {new Date(notif.created_at).toLocaleString()}
                      </span>
                    </div>
                  </div>
                ))
              )}
            </div>
          </div>
        )}

        {/* Tab Content: FEEDBACK */}
        {activeTab === 'feedback' && (
          <div className="grid grid-cols-1 lg:grid-cols-12 gap-8">
            <div className="lg:col-span-5 bg-white rounded-3xl border border-neutral-200/80 p-6 sm:p-8 shadow-xs">
              <h2 className="text-xl font-bold text-neutral-900 mb-1">Submit Feedback & Queries</h2>
              <p className="text-xs text-neutral-500 mb-6">
                Direct channel to platform administrators and hospital liaison officers.
              </p>

              {feedbackSuccess && (
                <div className="p-4 rounded-xl bg-emerald-50 border border-emerald-200 text-emerald-800 text-xs font-bold mb-4">
                  Thank you! Your feedback has been forwarded to the administrative review desk.
                </div>
              )}

              <form onSubmit={handleSendFeedback} className="space-y-4">
                <div>
                  <label className="block text-xs font-bold text-neutral-600 uppercase mb-1">
                    Subject
                  </label>
                  <input
                    type="text"
                    value={feedbackSubject}
                    onChange={(e) => setFeedbackSubject(e.target.value)}
                    placeholder="e.g. Receipt generation inquiry"
                    className="w-full px-4 py-2.5 bg-neutral-50 border border-neutral-200 rounded-xl text-xs sm:text-sm focus:outline-none focus:ring-2 focus:ring-amber-500/20"
                    required
                  />
                </div>

                <div>
                  <label className="block text-xs font-bold text-neutral-600 uppercase mb-1">
                    Category
                  </label>
                  <select
                    value={feedbackCategory}
                    onChange={(e) => setFeedbackCategory(e.target.value)}
                    className="w-full px-4 py-2.5 bg-neutral-50 border border-neutral-200 rounded-xl text-xs sm:text-sm focus:outline-none focus:ring-2 focus:ring-amber-500/20"
                  >
                    <option value="GENERAL">General Platform Inquiry</option>
                    <option value="PAYMENT">Payment & Razorpay Issue</option>
                    <option value="VERIFICATION">Verification & Blockchain</option>
                    <option value="SUGGESTION">Feature Suggestion</option>
                  </select>
                </div>

                <div>
                  <label className="block text-xs font-bold text-neutral-600 uppercase mb-1">
                    Message
                  </label>
                  <textarea
                    rows={4}
                    value={feedbackMessage}
                    onChange={(e) => setFeedbackMessage(e.target.value)}
                    placeholder="Provide details about your query or experience..."
                    className="w-full px-4 py-2.5 bg-neutral-50 border border-neutral-200 rounded-xl text-xs sm:text-sm focus:outline-none focus:ring-2 focus:ring-amber-500/20"
                    required
                  />
                </div>

                <button
                  type="submit"
                  disabled={submittingFeedback}
                  className="w-full py-3 gold-gradient text-white rounded-xl font-bold text-xs sm:text-sm shadow-md hover:shadow-lg transition-all flex items-center justify-center gap-2"
                >
                  <Send className="w-4 h-4" />
                  {submittingFeedback ? 'Sending...' : 'Submit to Admin Desk'}
                </button>
              </form>
            </div>

            <div className="lg:col-span-7 bg-white rounded-3xl border border-neutral-200/80 p-6 sm:p-8 shadow-xs">
              <h3 className="text-lg font-bold text-neutral-900 mb-1">Past Inquiries & Responses</h3>
              <p className="text-xs text-neutral-500 mb-6">Review previous submissions and administrator notes.</p>

              <div className="space-y-4">
                {feedbacks.length === 0 ? (
                  <p className="text-neutral-400 text-xs py-8 text-center">
                    No submitted feedback entries yet.
                  </p>
                ) : (
                  feedbacks.map((fb, idx) => (
                    <div key={idx} className="p-4 rounded-2xl bg-neutral-50 border border-neutral-200/60">
                      <div className="flex items-center justify-between mb-1">
                        <h4 className="font-bold text-neutral-900 text-xs sm:text-sm">{fb.subject}</h4>
                        <span className="text-[10px] font-bold px-2 py-0.5 rounded bg-neutral-200 text-neutral-700">
                          {fb.category}
                        </span>
                      </div>
                      <p className="text-xs text-neutral-600">{fb.message}</p>
                      {fb.admin_response && (
                        <div className="mt-3 p-3 rounded-xl bg-amber-50/80 border border-amber-200/60 text-xs text-amber-900 font-medium">
                          <strong>Admin Response:</strong> {fb.admin_response}
                        </div>
                      )}
                    </div>
                  ))
                )}
              </div>
            </div>
          </div>
        )}

        {/* Tab Content: PROFILE */}
        {activeTab === 'profile' && (
          <div className="max-w-2xl bg-white rounded-3xl border border-neutral-200/80 p-8 shadow-xs">
            <div className="flex items-center gap-4 mb-6">
              <div className="w-16 h-16 rounded-2xl gold-gradient flex items-center justify-center text-white text-2xl font-black shadow-md">
                {user?.username.slice(0, 2).toUpperCase()}
              </div>
              <div>
                <h2 className="text-2xl font-extrabold text-neutral-900">{user?.username}</h2>
                <span className="text-xs text-neutral-500">{user?.email}</span>
              </div>
            </div>

            <div className="space-y-4 text-xs sm:text-sm">
              <div className="flex justify-between py-3 border-b border-neutral-100">
                <span className="text-neutral-500 font-medium">Assigned System Role</span>
                <span className="font-bold text-neutral-900">DONOR (Humanitarian Patron)</span>
              </div>
              <div className="flex justify-between py-3 border-b border-neutral-100">
                <span className="text-neutral-500 font-medium">Verification Status</span>
                <span className="font-bold text-emerald-700">Level-1 Verified</span>
              </div>
              <div className="flex justify-between py-3 border-b border-neutral-100">
                <span className="text-neutral-500 font-medium">Registered Phone</span>
                <span className="font-bold text-neutral-900">{user?.phone || 'Not configured'}</span>
              </div>
              <div className="flex justify-between py-3">
                <span className="text-neutral-500 font-medium">Lifetime Direct Contributions</span>
                <span className="font-extrabold text-amber-700 text-base">
                  {formatCurrency(stats?.total_donated || 0)}
                </span>
              </div>
            </div>
          </div>
        )}

        {/* Modal: Donate to Case */}
        {selectedCase && (
          <div className="fixed inset-0 z-50 flex items-center justify-center p-4 bg-black/40 backdrop-blur-xs">
            <div className="bg-white rounded-3xl shadow-2xl border border-neutral-100 p-8 max-w-md w-full relative">
              <button
                onClick={() => setSelectedCase(null)}
                className="absolute top-6 right-6 p-2 rounded-full text-neutral-400 hover:text-neutral-700"
              >
                ✕
              </button>

              <div className="mb-6">
                <span className="text-xs font-bold text-amber-600 uppercase tracking-wider block mb-1">
                  Direct Escrow Aid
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
                  Contribution Amount (₹)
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
                          : 'bg-neutral-50 text-neutral-700 border-neutral-200'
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
                />
              </div>

              <button
                type="button"
                onClick={handleDonate}
                disabled={donating}
                className="w-full py-4 gold-gradient text-white font-bold rounded-2xl shadow-xl shadow-amber-500/25 hover:shadow-2xl transition-all flex items-center justify-center gap-2"
              >
                {donating ? (
                  <div className="w-5 h-5 border-2 border-white/30 border-t-white rounded-full animate-spin" />
                ) : (
                  <>
                    <Heart className="w-5 h-5 fill-white" />
                    Donate ₹{donationAmount} with Razorpay
                  </>
                )}
              </button>
            </div>
          </div>
        )}
      </div>
    </RoleGuard>
  );
}

export default function DonorDashboard() {
  return (
    <React.Suspense fallback={<div className="p-8 text-neutral-400 text-xs">Loading donor dashboard...</div>}>
      <DonorDashboardContent />
    </React.Suspense>
  );
}
