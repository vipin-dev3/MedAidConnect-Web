'use client';

import React, { useState, useEffect, useCallback } from 'react';
import { useSearchParams } from 'next/navigation';
import RoleGuard from '@/components/RoleGuard';
import ResponsiveModal from '@/components/ResponsiveModal';
import {
  ColdStartNotice,
  DashboardPageSkeleton,
  KpiSkeletonGrid,
  LedgerSkeleton,
} from '@/components/LoadingSkeleton';
import { useAuth } from '@/context/AuthContext';
import { api } from '@/lib/api';
import { Emergency, NotificationItem } from '@/types';
import {
  ShieldCheck,
  Clock,
  CheckCircle,
  XCircle,
  Bell,
} from 'lucide-react';

function ReviewDashboardContent() {
  const { user } = useAuth();
  const searchParams = useSearchParams();
  const activeTab = searchParams.get('tab') || 'queue';

  const [allCases, setAllCases] = useState<Emergency[]>([]);
  const [notifications, setNotifications] = useState<NotificationItem[]>([]);
  const [dataLoading, setDataLoading] = useState(true);

  // Approve / Reject modal state
  const [selectedCase, setSelectedCase] = useState<Emergency | null>(null);
  const [actionType, setActionType] = useState<'APPROVE' | 'REJECT' | null>(null);
  const [reviewPriority, setReviewPriority] = useState('HIGH');
  const [rejectionReason, setRejectionReason] = useState('');
  const [processing, setProcessing] = useState(false);
  const [actionMessage, setActionMessage] = useState('');

  const fetchReviewData = useCallback(async () => {
    try {
      const [casesRes, notifsRes] = await Promise.allSettled([
        api.get('/emergencies/'),
        api.get('/notifications/'),
      ]);
      if (casesRes.status === 'fulfilled') setAllCases(casesRes.value.data);
      if (notifsRes.status === 'fulfilled') setNotifications(notifsRes.value.data);
    } catch (err) {
      console.error('Failed to load review queue:', err);
    }
  }, []);

  useEffect(() => {
    if (!user) return;
    let active = true;
    const load = async () => {
      try {
        const [casesRes, notifsRes] = await Promise.allSettled([
          api.get('/emergencies/'),
          api.get('/notifications/'),
        ]);
        if (!active) return;
        if (casesRes.status === 'fulfilled') setAllCases(casesRes.value.data);
        if (notifsRes.status === 'fulfilled') setNotifications(notifsRes.value.data);
      } catch (err) {
        console.error('Failed to load review queue:', err);
      } finally {
        if (active) setDataLoading(false);
      }
    };
    void load();
    return () => {
      active = false;
    };
  }, [user]);

  const pendingCases = allCases.filter((c) => c.status === 'PENDING' || c.status === 'UNDER_REVIEW');
  const approvedCases = allCases.filter((c) => c.status === 'APPROVED' || c.status === 'FUNDED');
  const rejectedCases = allCases.filter((c) => c.status === 'REJECTED');
  const historyCases = allCases.filter((c) => c.status !== 'PENDING' && c.status !== 'UNDER_REVIEW');

  const handleApprove = async () => {
    if (!selectedCase) return;
    try {
      setProcessing(true);
      await api.post(`/emergencies/${selectedCase.id}/approve/`, {
        priority: reviewPriority,
      });
      setActionMessage(`Case for ${selectedCase.patient_name} approved and published to the public feed.`);
      setSelectedCase(null);
      setActionType(null);
      void fetchReviewData();
      setTimeout(() => setActionMessage(''), 4000);
    } catch (err: unknown) {
      console.error('Approval failed:', err);
    } finally {
      setProcessing(false);
    }
  };

  const handleReject = async () => {
    if (!selectedCase) return;
    try {
      setProcessing(true);
      await api.post(`/emergencies/${selectedCase.id}/reject/`, {
        rejection_reason: rejectionReason || 'Documentation did not pass fraud verification standards.',
      });
      setActionMessage(`Case for ${selectedCase.patient_name} rejected.`);
      setSelectedCase(null);
      setActionType(null);
      void fetchReviewData();
      setTimeout(() => setActionMessage(''), 4000);
    } catch (err: unknown) {
      console.error('Rejection failed:', err);
    } finally {
      setProcessing(false);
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
    <RoleGuard allowedRoles={['REVIEW_ADMIN', 'SUPER_ADMIN']}>
      <div className="space-y-6 sm:space-y-8">
        {/* Header */}
        <div className="bg-white dark:bg-[#131720] rounded-3xl border border-neutral-200/80 dark:border-[#262B36] p-5 sm:p-8 shadow-xs flex flex-col lg:flex-row lg:items-center justify-between gap-4">
          <div className="min-w-0">
            <div className="inline-flex items-center gap-1.5 px-3 py-1 rounded-full bg-emerald-50 dark:bg-emerald-500/15 text-emerald-800 dark:text-emerald-300 border border-emerald-200/70 dark:border-emerald-500/25 text-xs font-bold uppercase tracking-wider mb-2">
              <ShieldCheck className="w-3.5 h-3.5 text-emerald-600 dark:text-emerald-400 shrink-0" />
              <span>Clinical Quality & Fraud Prevention Desk</span>
            </div>
            <h1 className="text-2xl sm:text-3xl font-extrabold text-neutral-900 dark:text-zinc-100 tracking-tight">
              Review Administrator Command
            </h1>
            <p className="text-xs sm:text-sm text-neutral-600 dark:text-zinc-400 mt-1">
              Reviewer: <strong className="text-neutral-900 dark:text-zinc-200">{user?.username}</strong> • Validating hospital clinical estimates against fraud
            </p>
          </div>
          <div className="flex items-center gap-3 shrink-0">
            <span className="px-3.5 py-2 rounded-xl bg-amber-50 dark:bg-amber-500/15 text-amber-900 dark:text-amber-300 font-bold text-xs border border-amber-200 dark:border-amber-500/25 tabular-nums">
              {pendingCases.length} Pending Actions
            </span>
          </div>
        </div>

        {actionMessage && (
          <div className="p-4 rounded-2xl bg-emerald-50 dark:bg-emerald-500/10 border border-emerald-200 dark:border-emerald-500/25 text-emerald-800 dark:text-emerald-300 font-bold text-xs">
            {actionMessage}
          </div>
        )}

        <ColdStartNotice active={dataLoading} />

        {/* Metrics Grid */}
        {dataLoading ? (
          <KpiSkeletonGrid count={3} />
        ) : (
        <div className="grid grid-cols-1 sm:grid-cols-3 gap-4 sm:gap-5">
          <div className="bg-white dark:bg-[#131720] rounded-2xl border border-neutral-200/80 dark:border-[#262B36] p-5 shadow-xs">
            <div className="flex items-center justify-between text-neutral-500 dark:text-zinc-400 mb-2">
              <span className="text-xs font-semibold uppercase tracking-wider">Awaiting Verification</span>
              <Clock className="w-4 h-4 text-amber-600 dark:text-amber-400" />
            </div>
            <div className="text-2xl font-black text-neutral-900 dark:text-zinc-100 tabular-nums">{pendingCases.length}</div>
            <span className="text-[11px] text-amber-700 dark:text-amber-400 font-semibold mt-1 block">
              Requires clinical approval
            </span>
          </div>

          <div className="bg-white dark:bg-[#131720] rounded-2xl border border-neutral-200/80 dark:border-[#262B36] p-5 shadow-xs">
            <div className="flex items-center justify-between text-neutral-500 dark:text-zinc-400 mb-2">
              <span className="text-xs font-semibold uppercase tracking-wider">Approved & Live</span>
              <CheckCircle className="w-4 h-4 text-emerald-600 dark:text-emerald-400" />
            </div>
            <div className="text-2xl font-black text-neutral-900 dark:text-zinc-100 tabular-nums">{approvedCases.length}</div>
            <span className="text-[11px] text-emerald-700 dark:text-emerald-400 font-semibold mt-1 block">
              Currently accepting aid
            </span>
          </div>

          <div className="bg-white dark:bg-[#131720] rounded-2xl border border-neutral-200/80 dark:border-[#262B36] p-5 shadow-xs">
            <div className="flex items-center justify-between text-neutral-500 dark:text-zinc-400 mb-2">
              <span className="text-xs font-semibold uppercase tracking-wider">Declined / Returned</span>
              <XCircle className="w-4 h-4 text-red-600 dark:text-rose-400" />
            </div>
            <div className="text-2xl font-black text-neutral-900 dark:text-zinc-100 tabular-nums">{rejectedCases.length}</div>
            <span className="text-[11px] text-red-600 dark:text-rose-400 font-semibold mt-1 block">
              Failed verification check
            </span>
          </div>
        </div>
        )}

        {/* Tab Content: QUEUE */}
        {activeTab === 'queue' && (
          <div className="bg-white dark:bg-[#131720] rounded-3xl border border-neutral-200/80 dark:border-[#262B36] shadow-xs overflow-hidden">
            <div className="p-5 sm:p-6 border-b border-neutral-100 dark:border-[#262B36] flex flex-wrap items-center justify-between gap-2">
              <div>
                <h2 className="text-xl font-bold text-neutral-900 dark:text-zinc-100">Pending Emergency Cases Queue</h2>
                <p className="text-xs text-neutral-500 dark:text-zinc-400 mt-0.5">
                  Inspect medical documentation, OCR confidence scores, and approve or reject submissions.
                </p>
              </div>
              <span className="text-xs text-neutral-500 dark:text-zinc-400 font-medium tabular-nums">{pendingCases.length} cases in queue</span>
            </div>

            {dataLoading ? (
              <LedgerSkeleton rows={4} />
            ) : (
            <div className="divide-y divide-neutral-100 dark:divide-[#262B36]">
              {pendingCases.length === 0 ? (
                <div className="py-16 px-4 text-center text-neutral-500 dark:text-zinc-400 text-sm">
                  <CheckCircle className="w-8 h-8 mx-auto text-emerald-500 mb-2" />
                  All emergency cases have been reviewed! The queue is clean.
                </div>
              ) : (
                pendingCases.map((c) => (
                  <div
                    key={c.id}
                    className="p-4 sm:p-6 flex flex-col lg:flex-row lg:items-center justify-between gap-4 sm:gap-6 hover:bg-neutral-50/50 dark:hover:bg-white/[0.02]"
                  >
                    <div className="space-y-1.5 flex-1 min-w-0">
                      <div className="flex flex-wrap items-center gap-2">
                        <span className="px-2.5 py-0.5 rounded text-[11px] font-bold uppercase bg-amber-50 dark:bg-amber-500/15 text-amber-800 dark:text-amber-300 border border-amber-200 dark:border-amber-500/25">
                          {c.priority}
                        </span>
                        <span className="text-xs font-bold text-neutral-500 dark:text-zinc-400 truncate">
                          Submitted by {c.hospital_name}
                        </span>
                      </div>
                      <h3 className="text-lg font-bold text-neutral-900 dark:text-zinc-100">{c.patient_name}</h3>
                      <p className="text-xs text-neutral-600 dark:text-zinc-400">
                        Condition: <strong className="text-neutral-900 dark:text-zinc-200">{c.disease}</strong>
                      </p>
                      <div className="flex flex-wrap items-center gap-x-4 gap-y-1 text-xs text-neutral-500 dark:text-zinc-400 pt-1 tabular-nums">
                        <span>Required: <strong className="text-neutral-900 dark:text-zinc-100">{formatCurrency(c.amount_needed)}</strong></span>
                        <span className="hidden sm:inline">•</span>
                        <span>OCR Matching: <strong className="text-emerald-700 dark:text-emerald-400">Verified Doctor Match</strong></span>
                      </div>
                    </div>

                    <div className="flex flex-col sm:flex-row items-stretch sm:items-center gap-2.5 shrink-0">
                      <button
                        type="button"
                        onClick={() => {
                          setSelectedCase(c);
                          setReviewPriority(c.priority);
                          setActionType('APPROVE');
                        }}
                        className="min-h-[44px] px-4 py-2 rounded-xl gold-gradient text-white text-xs font-bold shadow-xs hover:shadow-md transition-all flex items-center justify-center gap-1.5"
                      >
                        <CheckCircle className="w-4 h-4 shrink-0" />
                        <span>Approve & Publish</span>
                      </button>
                      <button
                        type="button"
                        onClick={() => {
                          setSelectedCase(c);
                          setActionType('REJECT');
                        }}
                        className="min-h-[44px] px-4 py-2 rounded-xl border border-red-200 dark:border-rose-500/30 text-red-700 dark:text-rose-300 bg-red-50 dark:bg-rose-500/15 hover:bg-red-100 dark:hover:bg-rose-500/25 text-xs font-bold transition-colors flex items-center justify-center gap-1.5"
                      >
                        <XCircle className="w-4 h-4 shrink-0" />
                        <span>Reject</span>
                      </button>
                    </div>
                  </div>
                ))
              )}
            </div>
            )}
          </div>
        )}

        {/* Tab Content: APPROVED ARCHIVE */}
        {activeTab === 'approved' && (
          <div className="bg-white dark:bg-[#131720] rounded-3xl border border-neutral-200/80 dark:border-[#262B36] shadow-xs overflow-hidden">
            <div className="p-5 sm:p-6 border-b border-neutral-100 dark:border-[#262B36]">
              <h2 className="text-xl font-bold text-neutral-900 dark:text-zinc-100">Approved & Live Emergencies</h2>
              <p className="text-xs text-neutral-500 dark:text-zinc-400 mt-0.5">
                Active cases successfully vetted by clinical review desk and published for donors.
              </p>
            </div>

            {/* Mobile & Tablet Stacked Cards (< lg) */}
            <div className="lg:hidden divide-y divide-neutral-100 dark:divide-[#262B36]">
              {approvedCases.length === 0 ? (
                <div className="p-8 text-center text-sm text-neutral-500 dark:text-zinc-400">No approved cases yet.</div>
              ) : (
                approvedCases.map((c) => (
                  <div key={c.id} className="p-4 space-y-2.5">
                    <div className="flex items-start justify-between gap-2">
                      <div className="min-w-0">
                        <h3 className="font-bold text-sm text-neutral-900 dark:text-zinc-100">{c.patient_name}</h3>
                        <p className="text-xs text-neutral-500 dark:text-zinc-400 truncate">{c.hospital_name}</p>
                        <p className="text-xs text-neutral-600 dark:text-zinc-300 mt-0.5">{c.disease}</p>
                      </div>
                      <span className="px-2.5 py-0.5 rounded-full text-[11px] font-bold bg-emerald-50 dark:bg-emerald-500/15 text-emerald-700 dark:text-emerald-300 shrink-0">
                        {c.status}
                      </span>
                    </div>
                    <div className="flex justify-between text-xs pt-2 border-t border-neutral-100 dark:border-[#262B36] tabular-nums">
                      <span className="text-neutral-600 dark:text-zinc-400">Goal: <strong className="text-neutral-900 dark:text-zinc-100">{formatCurrency(c.amount_needed)}</strong></span>
                      <span className="text-neutral-600 dark:text-zinc-400">Raised: <strong className="text-amber-700 dark:text-amber-400">{formatCurrency(c.amount_raised)}</strong></span>
                    </div>
                  </div>
                ))
              )}
            </div>

            {/* Desktop Table (>= lg) */}
            <div className="hidden lg:block touch-scroll-x">
              <table className="w-full text-left text-xs sm:text-sm">
                <thead className="bg-neutral-50 dark:bg-[#1B202C] text-neutral-500 dark:text-zinc-400 uppercase tracking-wider font-semibold border-b border-neutral-100 dark:border-[#262B36]">
                  <tr>
                    <th className="px-6 py-4">Patient</th>
                    <th className="px-6 py-4">Hospital</th>
                    <th className="px-6 py-4">Diagnosis</th>
                    <th className="px-6 py-4">Amount</th>
                    <th className="px-6 py-4">Raised</th>
                    <th className="px-6 py-4">Status</th>
                  </tr>
                </thead>
                <tbody className="divide-y divide-neutral-100 dark:divide-[#262B36] text-neutral-700 dark:text-zinc-300 font-medium">
                  {approvedCases.map((c) => (
                    <tr key={c.id} className="hover:bg-neutral-50/50 dark:hover:bg-white/[0.02]">
                      <td className="px-6 py-4 font-bold text-neutral-900 dark:text-zinc-100">{c.patient_name}</td>
                      <td className="px-6 py-4 text-neutral-500 dark:text-zinc-400">{c.hospital_name}</td>
                      <td className="px-6 py-4 text-neutral-600 dark:text-zinc-300">{c.disease}</td>
                      <td className="px-6 py-4 font-bold text-neutral-900 dark:text-zinc-100 tabular-nums whitespace-nowrap">{formatCurrency(c.amount_needed)}</td>
                      <td className="px-6 py-4 font-bold text-amber-700 dark:text-amber-400 tabular-nums whitespace-nowrap">{formatCurrency(c.amount_raised)}</td>
                      <td className="px-6 py-4 whitespace-nowrap">
                        <span className="inline-block px-2.5 py-0.5 rounded-full text-xs font-bold bg-emerald-50 dark:bg-emerald-500/15 text-emerald-700 dark:text-emerald-300">
                          {c.status}
                        </span>
                      </td>
                    </tr>
                  ))}
                </tbody>
              </table>
            </div>
          </div>
        )}

        {/* Tab Content: REVIEW HISTORY */}
        {activeTab === 'history' && (
          <div className="bg-white dark:bg-[#131720] rounded-3xl border border-neutral-200/80 dark:border-[#262B36] shadow-xs overflow-hidden">
            <div className="p-5 sm:p-6 border-b border-neutral-100 dark:border-[#262B36]">
              <h2 className="text-xl font-bold text-neutral-900 dark:text-zinc-100">Clinical Review Audit History</h2>
              <p className="text-xs text-neutral-500 dark:text-zinc-400 mt-0.5">
                Complete log of approved, funded, settled, and declined submissions.
              </p>
            </div>
            <div className="divide-y divide-neutral-100 dark:divide-[#262B36]">
              {historyCases.length === 0 ? (
                <div className="p-8 text-center text-sm text-neutral-500 dark:text-zinc-400">
                  No completed reviews recorded yet.
                </div>
              ) : (
                historyCases.map((c) => (
                  <div key={c.id} className="p-4 sm:p-6 flex flex-col sm:flex-row sm:items-center justify-between gap-3">
                    <div className="min-w-0">
                      <h3 className="font-bold text-sm sm:text-base text-neutral-900 dark:text-zinc-100">{c.patient_name}</h3>
                      <p className="text-xs text-neutral-600 dark:text-zinc-400">{c.disease} • {c.hospital_name}</p>
                    </div>
                    <div className="flex items-center justify-between sm:justify-end gap-3 shrink-0 tabular-nums">
                      <span className="text-xs font-bold text-neutral-900 dark:text-zinc-100">{formatCurrency(c.amount_needed)}</span>
                      <span className={`px-2.5 py-1 rounded-full text-xs font-bold ${
                        c.status === 'REJECTED' ? 'bg-red-50 dark:bg-rose-500/15 text-red-700 dark:text-rose-300' : 'bg-emerald-50 dark:bg-emerald-500/15 text-emerald-700 dark:text-emerald-300'
                      }`}>
                        {c.status}
                      </span>
                    </div>
                  </div>
                ))
              )}
            </div>
          </div>
        )}

        {/* Tab Content: NOTIFICATIONS */}
        {activeTab === 'notifications' && (
          <div className="bg-white dark:bg-[#131720] rounded-3xl border border-neutral-200/80 dark:border-[#262B36] shadow-xs overflow-hidden">
            <div className="p-5 sm:p-6 border-b border-neutral-100 dark:border-[#262B36]">
              <h2 className="text-xl font-bold text-neutral-900 dark:text-zinc-100">Reviewer Notifications</h2>
              <p className="text-xs text-neutral-500 dark:text-zinc-400 mt-0.5">
                Alerts for new hospital case submissions and clinical follow-ups.
              </p>
            </div>
            <div className="divide-y divide-neutral-100 dark:divide-[#262B36]">
              {notifications.length === 0 ? (
                <div className="py-12 text-center text-neutral-500 dark:text-zinc-400 text-sm">No notifications found.</div>
              ) : (
                notifications.map((notif, idx) => (
                  <div key={idx} className="p-4 sm:p-5 flex items-start gap-3.5 hover:bg-neutral-50/50 dark:hover:bg-white/[0.02]">
                    <div className="w-9 h-9 rounded-full bg-emerald-50 dark:bg-emerald-500/15 border border-emerald-100 dark:border-emerald-500/25 flex items-center justify-center text-emerald-600 dark:text-emerald-400 shrink-0">
                      <Bell className="w-4 h-4" />
                    </div>
                    <div className="min-w-0">
                      <h4 className="font-bold text-neutral-900 dark:text-zinc-100 text-sm">{notif.title}</h4>
                      <p className="text-xs text-neutral-600 dark:text-zinc-400 mt-1 leading-relaxed">{notif.message}</p>
                      <span className="text-[11px] text-neutral-400 dark:text-zinc-500 mt-2 block tabular-nums">
                        {new Date(notif.created_at).toLocaleString()}
                      </span>
                    </div>
                  </div>
                ))
              )}
            </div>
          </div>
        )}

        {/* Modal: Approve Case */}
        <ResponsiveModal
          isOpen={actionType === 'APPROVE' && Boolean(selectedCase)}
          onClose={() => {
            setSelectedCase(null);
            setActionType(null);
          }}
          maxWidthClass="max-w-md"
          ariaLabel="Confirm Emergency Approval"
        >
          {selectedCase && (
            <div>
              <h3 className="text-xl sm:text-2xl font-bold text-neutral-900 dark:text-zinc-100 mb-1 pr-8">
                Confirm Emergency Approval
              </h3>
              <p className="text-xs text-neutral-500 dark:text-zinc-400 mb-6">
                Publishing <strong className="text-neutral-900 dark:text-zinc-200">{selectedCase.patient_name}</strong> ({selectedCase.disease}) to public fundraising feed.
              </p>

              <div className="space-y-4 mb-6">
                <div>
                  <label
                    htmlFor="review-priority-select"
                    className="block text-xs font-bold text-neutral-600 dark:text-zinc-400 uppercase mb-1"
                  >
                    Confirmed Priority Level
                  </label>
                  <select
                    id="review-priority-select"
                    value={reviewPriority}
                    onChange={(e) => setReviewPriority(e.target.value)}
                    className="w-full min-h-[46px] px-4 py-2.5 bg-neutral-50 dark:bg-[#1B202C] border border-neutral-200 dark:border-[#2A3140] text-neutral-900 dark:text-zinc-100 rounded-xl text-base sm:text-sm font-semibold focus:outline-none focus:ring-2 focus:ring-amber-500/25"
                  >
                    <option value="CRITICAL">Critical (Immediate Surgery)</option>
                    <option value="HIGH">High Priority</option>
                    <option value="MEDIUM">Medium Priority</option>
                  </select>
                </div>
              </div>

              <button
                type="button"
                onClick={handleApprove}
                disabled={processing}
                className="w-full min-h-[48px] py-3 gold-gradient text-white rounded-xl font-bold text-sm shadow-md hover:shadow-lg transition-all flex items-center justify-center gap-2"
              >
                <CheckCircle className="w-4 h-4 shrink-0" />
                <span>{processing ? 'Publishing...' : 'Approve & Release to Public Feed'}</span>
              </button>
            </div>
          )}
        </ResponsiveModal>

        {/* Modal: Reject Case */}
        <ResponsiveModal
          isOpen={actionType === 'REJECT' && Boolean(selectedCase)}
          onClose={() => {
            setSelectedCase(null);
            setActionType(null);
          }}
          maxWidthClass="max-w-md"
          ariaLabel="Reject Emergency Submission"
        >
          {selectedCase && (
            <div>
              <h3 className="text-xl sm:text-2xl font-bold text-neutral-900 dark:text-zinc-100 mb-1 pr-8">
                Reject Emergency Submission
              </h3>
              <p className="text-xs text-neutral-500 dark:text-zinc-400 mb-6">
                Provide notes for <strong className="text-neutral-900 dark:text-zinc-200">{selectedCase.hospital_name}</strong> explaining why this case failed verification.
              </p>

              <div className="space-y-4 mb-6">
                <div>
                  <label
                    htmlFor="review-rejection-reason"
                    className="block text-xs font-bold text-neutral-600 dark:text-zinc-400 uppercase mb-1"
                  >
                    Rejection Reason / Clinical Note *
                  </label>
                  <textarea
                    id="review-rejection-reason"
                    rows={3}
                    value={rejectionReason}
                    onChange={(e) => setRejectionReason(e.target.value)}
                    placeholder="e.g. Doctor signature does not match medical council registration stamp."
                    className="w-full px-4 py-3 bg-neutral-50 dark:bg-[#1B202C] border border-neutral-200 dark:border-[#2A3140] text-neutral-900 dark:text-zinc-100 placeholder:text-neutral-400 dark:placeholder:text-zinc-500 rounded-xl text-base sm:text-sm focus:outline-none focus:ring-2 focus:ring-amber-500/25"
                  />
                </div>
              </div>

              <button
                type="button"
                onClick={handleReject}
                disabled={processing}
                className="w-full min-h-[48px] py-3 bg-red-600 hover:bg-red-700 text-white rounded-xl font-bold text-sm shadow-md transition-all flex items-center justify-center gap-2"
              >
                <XCircle className="w-4 h-4 shrink-0" />
                <span>{processing ? 'Rejecting...' : 'Confirm Rejection'}</span>
              </button>
            </div>
          )}
        </ResponsiveModal>
      </div>
    </RoleGuard>
  );
}

export default function ReviewDashboard() {
  return (
    <React.Suspense fallback={<DashboardPageSkeleton kpiCount={3} />}>
      <ReviewDashboardContent />
    </React.Suspense>
  );
}
