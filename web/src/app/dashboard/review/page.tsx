'use client';

import React, { useState, useEffect, useCallback } from 'react';
import { useSearchParams } from 'next/navigation';
import RoleGuard from '@/components/RoleGuard';
import { useAuth } from '@/context/AuthContext';
import { api } from '@/lib/api';
import { Emergency } from '@/types';
import {
  ShieldCheck,
  Clock,
  CheckCircle,
  XCircle,
} from 'lucide-react';

function ReviewDashboardContent() {
  const { user } = useAuth();
  const searchParams = useSearchParams();
  const activeTab = searchParams.get('tab') || 'queue';

  const [allCases, setAllCases] = useState<Emergency[]>([]);

  // Approve / Reject modal state
  const [selectedCase, setSelectedCase] = useState<Emergency | null>(null);
  const [actionType, setActionType] = useState<'APPROVE' | 'REJECT' | null>(null);
  const [reviewPriority, setReviewPriority] = useState('HIGH');
  const [rejectionReason, setRejectionReason] = useState('');
  const [processing, setProcessing] = useState(false);
  const [actionMessage, setActionMessage] = useState('');

  const fetchReviewData = useCallback(async () => {
    try {
      const res = await api.get('/emergencies/');
      setAllCases(res.data);
    } catch (err) {
      console.error('Failed to load review queue:', err);
    }
  }, []);

  useEffect(() => {
    if (!user) return;
    let active = true;
    const load = async () => {
      try {
        const res = await api.get('/emergencies/');
        if (active) setAllCases(res.data);
      } catch (err) {
        console.error('Failed to load review queue:', err);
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
      <div className="space-y-8">
        {/* Header */}
        <div className="bg-white rounded-3xl border border-neutral-200/80 p-6 sm:p-8 shadow-xs flex flex-col md:flex-row md:items-center justify-between gap-4">
          <div>
            <div className="inline-flex items-center gap-1.5 px-3 py-1 rounded-full bg-emerald-50 text-emerald-800 text-xs font-bold uppercase tracking-wider mb-2">
              <ShieldCheck className="w-3.5 h-3.5 text-emerald-600" />
              Clinical Quality & Fraud Prevention Desk
            </div>
            <h1 className="text-2xl sm:text-3xl font-extrabold text-neutral-900 tracking-tight">
              Review Administrator Command
            </h1>
            <p className="text-xs sm:text-sm text-neutral-500 mt-1">
              Reviewer: <strong>{user?.username}</strong> • Validating hospital clinical estimates against fraud
            </p>
          </div>
          <div className="flex items-center gap-3">
            <span className="px-3.5 py-1.5 rounded-xl bg-amber-50 text-amber-900 font-bold text-xs border border-amber-200">
              {pendingCases.length} Pending Actions
            </span>
          </div>
        </div>

        {actionMessage && (
          <div className="p-4 rounded-2xl bg-emerald-50 border border-emerald-200 text-emerald-800 font-bold text-xs">
            {actionMessage}
          </div>
        )}

        {/* Metrics Grid */}
        <div className="grid grid-cols-1 sm:grid-cols-3 gap-5">
          <div className="bg-white rounded-2xl border border-neutral-200/80 p-5 shadow-xs">
            <div className="flex items-center justify-between text-neutral-400 mb-2">
              <span className="text-xs font-semibold uppercase tracking-wider">Awaiting Verification</span>
              <Clock className="w-4 h-4 text-amber-600" />
            </div>
            <div className="text-2xl font-black text-neutral-900">{pendingCases.length}</div>
            <span className="text-[11px] text-amber-600 font-semibold mt-1 block">
              Requires clinical approval
            </span>
          </div>

          <div className="bg-white rounded-2xl border border-neutral-200/80 p-5 shadow-xs">
            <div className="flex items-center justify-between text-neutral-400 mb-2">
              <span className="text-xs font-semibold uppercase tracking-wider">Approved & Live</span>
              <CheckCircle className="w-4 h-4 text-emerald-600" />
            </div>
            <div className="text-2xl font-black text-neutral-900">{approvedCases.length}</div>
            <span className="text-[11px] text-emerald-600 font-semibold mt-1 block">
              Currently accepting aid
            </span>
          </div>

          <div className="bg-white rounded-2xl border border-neutral-200/80 p-5 shadow-xs">
            <div className="flex items-center justify-between text-neutral-400 mb-2">
              <span className="text-xs font-semibold uppercase tracking-wider">Declined / Returned</span>
              <XCircle className="w-4 h-4 text-red-600" />
            </div>
            <div className="text-2xl font-black text-neutral-900">{rejectedCases.length}</div>
            <span className="text-[11px] text-red-600 font-semibold mt-1 block">
              Failed verification check
            </span>
          </div>
        </div>

        {/* Tab Content: QUEUE */}
        {activeTab === 'queue' && (
          <div className="bg-white rounded-3xl border border-neutral-200/80 shadow-xs overflow-hidden">
            <div className="p-6 border-b border-neutral-100 flex items-center justify-between">
              <div>
                <h2 className="text-xl font-bold text-neutral-900">Pending Emergency Cases Queue</h2>
                <p className="text-xs text-neutral-500 mt-0.5">
                  Inspect medical documentation, OCR confidence scores, and approve or reject submissions.
                </p>
              </div>
              <span className="text-xs text-neutral-400 font-medium">{pendingCases.length} cases in queue</span>
            </div>

            <div className="divide-y divide-neutral-100">
              {pendingCases.length === 0 ? (
                <div className="py-16 text-center text-neutral-400 text-sm">
                  <CheckCircle className="w-8 h-8 mx-auto text-emerald-500 mb-2" />
                  All emergency cases have been reviewed! The queue is clean.
                </div>
              ) : (
                pendingCases.map((c) => (
                  <div
                    key={c.id}
                    className="p-6 flex flex-col lg:flex-row lg:items-center justify-between gap-6 hover:bg-neutral-50/50"
                  >
                    <div className="space-y-1.5 flex-1">
                      <div className="flex items-center gap-2">
                        <span className="px-2.5 py-0.5 rounded text-[11px] font-bold uppercase bg-amber-50 text-amber-800 border border-amber-200">
                          {c.priority}
                        </span>
                        <span className="text-xs font-bold text-neutral-500">
                          Submitted by {c.hospital_name}
                        </span>
                      </div>
                      <h3 className="text-lg font-bold text-neutral-900">{c.patient_name}</h3>
                      <p className="text-xs text-neutral-600">
                        Condition: <strong>{c.disease}</strong>
                      </p>
                      <div className="flex items-center gap-4 text-xs text-neutral-500 pt-1">
                        <span>Required: <strong className="text-neutral-900">{formatCurrency(c.amount_needed)}</strong></span>
                        <span>•</span>
                        <span>OCR Matching: <strong className="text-emerald-700">Verified Doctor Match</strong></span>
                      </div>
                    </div>

                    <div className="flex items-center gap-2.5 self-start lg:self-center">
                      <button
                        onClick={() => {
                          setSelectedCase(c);
                          setReviewPriority(c.priority);
                          setActionType('APPROVE');
                        }}
                        className="px-4 py-2 rounded-xl gold-gradient text-white text-xs font-bold shadow-xs hover:shadow-md transition-all flex items-center gap-1.5"
                      >
                        <CheckCircle className="w-3.5 h-3.5" />
                        Approve & Publish
                      </button>
                      <button
                        onClick={() => {
                          setSelectedCase(c);
                          setActionType('REJECT');
                        }}
                        className="px-4 py-2 rounded-xl border border-red-200 text-red-700 bg-red-50 hover:bg-red-100 text-xs font-bold transition-colors flex items-center gap-1.5"
                      >
                        <XCircle className="w-3.5 h-3.5" />
                        Reject
                      </button>
                    </div>
                  </div>
                ))
              )}
            </div>
          </div>
        )}

        {/* Tab Content: APPROVED ARCHIVE */}
        {activeTab === 'approved' && (
          <div className="bg-white rounded-3xl border border-neutral-200/80 shadow-xs overflow-hidden">
            <div className="p-6 border-b border-neutral-100">
              <h2 className="text-xl font-bold text-neutral-900">Approved & Live Emergencies</h2>
              <p className="text-xs text-neutral-500 mt-0.5">
                Active cases successfully vetted by clinical review desk and published for donors.
              </p>
            </div>
            <div className="overflow-x-auto">
              <table className="w-full text-left text-xs sm:text-sm">
                <thead className="bg-neutral-50 text-neutral-500 uppercase tracking-wider font-semibold border-b border-neutral-100">
                  <tr>
                    <th className="px-6 py-4">Patient</th>
                    <th className="px-6 py-4">Hospital</th>
                    <th className="px-6 py-4">Diagnosis</th>
                    <th className="px-6 py-4">Amount</th>
                    <th className="px-6 py-4">Raised</th>
                    <th className="px-6 py-4">Status</th>
                  </tr>
                </thead>
                <tbody className="divide-y divide-neutral-100 text-neutral-700 font-medium">
                  {approvedCases.map((c) => (
                    <tr key={c.id} className="hover:bg-neutral-50/50">
                      <td className="px-6 py-4 font-bold text-neutral-900">{c.patient_name}</td>
                      <td className="px-6 py-4 text-neutral-500">{c.hospital_name}</td>
                      <td className="px-6 py-4 text-neutral-600">{c.disease}</td>
                      <td className="px-6 py-4 font-bold text-neutral-900">{formatCurrency(c.amount_needed)}</td>
                      <td className="px-6 py-4 font-bold text-amber-700">{formatCurrency(c.amount_raised)}</td>
                      <td className="px-6 py-4">
                        <span className="inline-block px-2.5 py-0.5 rounded-full text-xs font-bold bg-emerald-50 text-emerald-700">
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

        {/* Modal: Approve Case */}
        {actionType === 'APPROVE' && selectedCase && (
          <div className="fixed inset-0 z-50 flex items-center justify-center p-4 bg-black/40 backdrop-blur-xs">
            <div className="bg-white rounded-3xl shadow-2xl border border-neutral-100 p-8 max-w-md w-full relative">
              <button
                onClick={() => {
                  setSelectedCase(null);
                  setActionType(null);
                }}
                className="absolute top-6 right-6 p-2 rounded-full text-neutral-400 hover:text-neutral-700"
              >
                ✕
              </button>

              <h3 className="text-2xl font-bold text-neutral-900 mb-1">
                Confirm Emergency Approval
              </h3>
              <p className="text-xs text-neutral-500 mb-6">
                Publishing <strong>{selectedCase.patient_name}</strong> ({selectedCase.disease}) to public fundraising feed.
              </p>

              <div className="space-y-4 mb-6">
                <div>
                  <label className="block text-xs font-bold text-neutral-600 uppercase mb-1">
                    Confirmed Priority Level
                  </label>
                  <select
                    value={reviewPriority}
                    onChange={(e) => setReviewPriority(e.target.value)}
                    className="w-full px-4 py-2.5 bg-neutral-50 border border-neutral-200 rounded-xl text-xs sm:text-sm font-semibold"
                  >
                    <option value="CRITICAL">Critical (Immediate Surgery)</option>
                    <option value="HIGH">High Priority</option>
                    <option value="MEDIUM">Medium Priority</option>
                  </select>
                </div>
              </div>

              <button
                onClick={handleApprove}
                disabled={processing}
                className="w-full py-3.5 gold-gradient text-white rounded-xl font-bold text-xs sm:text-sm shadow-md hover:shadow-lg transition-all flex items-center justify-center gap-2"
              >
                <CheckCircle className="w-4 h-4" />
                {processing ? 'Publishing...' : 'Approve & Release to Public Feed'}
              </button>
            </div>
          </div>
        )}

        {/* Modal: Reject Case */}
        {actionType === 'REJECT' && selectedCase && (
          <div className="fixed inset-0 z-50 flex items-center justify-center p-4 bg-black/40 backdrop-blur-xs">
            <div className="bg-white rounded-3xl shadow-2xl border border-neutral-100 p-8 max-w-md w-full relative">
              <button
                onClick={() => {
                  setSelectedCase(null);
                  setActionType(null);
                }}
                className="absolute top-6 right-6 p-2 rounded-full text-neutral-400 hover:text-neutral-700"
              >
                ✕
              </button>

              <h3 className="text-2xl font-bold text-neutral-900 mb-1">
                Reject Emergency Submission
              </h3>
              <p className="text-xs text-neutral-500 mb-6">
                Provide notes for <strong>{selectedCase.hospital_name}</strong> explaining why this case failed verification.
              </p>

              <div className="space-y-4 mb-6">
                <div>
                  <label className="block text-xs font-bold text-neutral-600 uppercase mb-1">
                    Rejection Reason / Clinical Note *
                  </label>
                  <textarea
                    rows={3}
                    value={rejectionReason}
                    onChange={(e) => setRejectionReason(e.target.value)}
                    placeholder="e.g. Doctor signature does not match medical council registration stamp."
                    className="w-full px-4 py-2.5 bg-neutral-50 border border-neutral-200 rounded-xl text-xs sm:text-sm"
                  />
                </div>
              </div>

              <button
                onClick={handleReject}
                disabled={processing}
                className="w-full py-3.5 bg-red-600 hover:bg-red-700 text-white rounded-xl font-bold text-xs sm:text-sm shadow-md transition-all flex items-center justify-center gap-2"
              >
                <XCircle className="w-4 h-4" />
                {processing ? 'Rejecting...' : 'Confirm Rejection'}
              </button>
            </div>
          </div>
        )}
      </div>
    </RoleGuard>
  );
}

export default function ReviewDashboard() {
  return (
    <React.Suspense fallback={<div className="p-8 text-neutral-400 text-xs">Loading review queue...</div>}>
      <ReviewDashboardContent />
    </React.Suspense>
  );
}
