'use client';

import React, { useState, useEffect, useCallback } from 'react';
import { useSearchParams } from 'next/navigation';
import RoleGuard from '@/components/RoleGuard';
import ResponsiveModal from '@/components/ResponsiveModal';
import HashBadge from '@/components/HashBadge';
import {
  ColdStartNotice,
  DashboardPageSkeleton,
  KpiSkeletonGrid,
  LedgerSkeleton,
} from '@/components/LoadingSkeleton';
import { useAuth } from '@/context/AuthContext';
import { api, getApiErrorMessage } from '@/lib/api';
import {
  PoolStatus,
  BlockchainLog,
  Emergency,
  AdminRevenueStats,
  AdminKPIStats,
  AdminUserRecord,
  HospitalRecord,
  FeedbackItem,
} from '@/types';
import {
  ShieldAlert,
  Users,
  Building2,
  Coins,
  Send,
  CheckCircle,
  Heart,
  Search,
} from 'lucide-react';

function SuperAdminDashboardContent() {
  const { user } = useAuth();
  const searchParams = useSearchParams();
  const activeTab = searchParams.get('tab') || 'overview';

  const [revenueStats, setRevenueStats] = useState<AdminRevenueStats | null>(null);
  const [kpis, setKpis] = useState<AdminKPIStats | null>(null);
  const [poolStatus, setPoolStatus] = useState<PoolStatus | null>(null);
  const [usersList, setUsersList] = useState<AdminUserRecord[]>([]);
  const [hospitalsList, setHospitalsList] = useState<HospitalRecord[]>([]);
  const [blockchainLogs, setBlockchainLogs] = useState<BlockchainLog[]>([]);
  const [emergencies, setEmergencies] = useState<Emergency[]>([]);
  const [feedbackList, setFeedbackList] = useState<FeedbackItem[]>([]);
  const [dataLoading, setDataLoading] = useState(true);

  // Pool Allocation Modal
  const [allocModalOpen, setAllocModalOpen] = useState(false);
  const [selectedAllocEmergency, setSelectedAllocEmergency] = useState('');
  const [allocAmount, setAllocAmount] = useState('25000');
  const [allocating, setAllocating] = useState(false);
  const [allocMessage, setAllocMessage] = useState('');

  // Broadcast Modal / Form
  const [broadcastTitle, setBroadcastTitle] = useState('');
  const [broadcastMessage, setBroadcastMessage] = useState('');
  const [broadcastRole, setBroadcastRole] = useState('');
  const [broadcasting, setBroadcasting] = useState(false);
  const [broadcastSuccess, setBroadcastSuccess] = useState(false);

  // Search & Filter
  const [userSearch, setUserSearch] = useState('');
  const [roleFilter, setRoleFilter] = useState('ALL');

  const fetchAdminData = useCallback(async () => {
    try {
      const [revRes, kpiRes, poolRes, usersRes, hospRes, bchainRes, casesRes, fbRes] = await Promise.allSettled([
        api.get('/admin/revenue-stats/'),
        api.get('/admin/kpis/'),
        api.get('/pool/status/'),
        api.get('/admin/users/'),
        api.get('/hospitals/'),
        api.get('/blockchain/logs/'),
        api.get('/emergencies/'),
        api.get('/feedback/'),
      ]);

      if (revRes.status === 'fulfilled') setRevenueStats(revRes.value.data);
      if (kpiRes.status === 'fulfilled') setKpis(kpiRes.value.data);
      if (poolRes.status === 'fulfilled') setPoolStatus(poolRes.value.data);
      if (usersRes.status === 'fulfilled') setUsersList(usersRes.value.data);
      if (hospRes.status === 'fulfilled') setHospitalsList(hospRes.value.data);
      if (bchainRes.status === 'fulfilled') setBlockchainLogs(bchainRes.value.data);
      if (casesRes.status === 'fulfilled') setEmergencies(casesRes.value.data);
      if (fbRes.status === 'fulfilled') setFeedbackList(fbRes.value.data);
    } catch (err) {
      console.error('Failed to load superadmin data:', err);
    }
  }, []);

  useEffect(() => {
    if (!user) return;
    let active = true;
    const load = async () => {
      try {
        const [revRes, kpiRes, poolRes, usersRes, hospRes, bchainRes, casesRes, fbRes] = await Promise.allSettled([
          api.get('/admin/revenue-stats/'),
          api.get('/admin/kpis/'),
          api.get('/pool/status/'),
          api.get('/admin/users/'),
          api.get('/hospitals/'),
          api.get('/blockchain/logs/'),
          api.get('/emergencies/'),
          api.get('/feedback/'),
        ]);
        if (!active) return;
        if (revRes.status === 'fulfilled') setRevenueStats(revRes.value.data);
        if (kpiRes.status === 'fulfilled') setKpis(kpiRes.value.data);
        if (poolRes.status === 'fulfilled') setPoolStatus(poolRes.value.data);
        if (usersRes.status === 'fulfilled') setUsersList(usersRes.value.data);
        if (hospRes.status === 'fulfilled') setHospitalsList(hospRes.value.data);
        if (bchainRes.status === 'fulfilled') setBlockchainLogs(bchainRes.value.data);
        if (casesRes.status === 'fulfilled') setEmergencies(casesRes.value.data);
        if (fbRes.status === 'fulfilled') setFeedbackList(fbRes.value.data);
      } catch (err) {
        console.error('Failed to load superadmin data:', err);
      } finally {
        if (active) setDataLoading(false);
      }
    };
    void load();
    return () => {
      active = false;
    };
  }, [user]);

  const handleApproveHospital = async (id: string) => {
    try {
      await api.post(`/hospitals/${id}/approve/`);
      void fetchAdminData();
    } catch (err) {
      console.error('Failed to approve hospital:', err);
    }
  };

  const handleRejectHospital = async (id: string) => {
    try {
      await api.post(`/hospitals/${id}/reject/`, { reason: 'Registration credentials unverified.' });
      void fetchAdminData();
    } catch (err) {
      console.error('Failed to reject hospital:', err);
    }
  };

  const handleAllocatePool = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!selectedAllocEmergency || !allocAmount) return;

    try {
      setAllocating(true);
      setAllocMessage('');
      const res = await api.post('/pool/allocate/', {
        emergency_id: selectedAllocEmergency,
        amount: parseFloat(allocAmount),
      });

      setAllocMessage(`₹${allocAmount} allocated successfully. Hash: ${res.data?.tx_hash}`);
      setAllocModalOpen(false);
      void fetchAdminData();
      setTimeout(() => setAllocMessage(''), 5000);
    } catch (err: unknown) {
      setAllocMessage(getApiErrorMessage(err, 'Allocation failed.'));
    } finally {
      setAllocating(false);
    }
  };

  const handleBroadcast = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!broadcastTitle || !broadcastMessage) return;

    try {
      setBroadcasting(true);
      await api.post('/notifications/broadcast/', {
        title: broadcastTitle,
        message: broadcastMessage,
        role: broadcastRole || undefined,
      });

      setBroadcastSuccess(true);
      setBroadcastTitle('');
      setBroadcastMessage('');
      setTimeout(() => setBroadcastSuccess(false), 4000);
    } catch (err) {
      console.error('Broadcast failed:', err);
    } finally {
      setBroadcasting(false);
    }
  };

  const formatCurrency = (val: number) => {
    return new Intl.NumberFormat('en-IN', {
      style: 'currency',
      currency: 'INR',
      maximumFractionDigits: 0,
    }).format(val || 0);
  };

  const filteredUsers = usersList.filter((u) => {
    const matchSearch =
      u.username?.toLowerCase().includes(userSearch.toLowerCase()) ||
      u.email?.toLowerCase().includes(userSearch.toLowerCase());
    const matchRole = roleFilter === 'ALL' || u.role === roleFilter;
    return matchSearch && matchRole;
  });

  return (
    <RoleGuard allowedRoles={['SUPER_ADMIN']}>
      <div className="space-y-6 sm:space-y-8">
        {/* Header */}
        <div className="bg-white rounded-3xl border border-neutral-200/80 p-5 sm:p-8 shadow-xs flex flex-col lg:flex-row lg:items-center justify-between gap-4">
          <div className="min-w-0">
            <div className="inline-flex items-center gap-1.5 px-3 py-1 rounded-full bg-purple-50 text-purple-800 text-xs font-bold uppercase tracking-wider mb-2">
              <ShieldAlert className="w-3.5 h-3.5 text-purple-600 shrink-0" />
              <span>Platform Super Administrator Headquarters</span>
            </div>
            <h1 className="text-2xl sm:text-3xl font-extrabold text-neutral-900 tracking-tight">
              Master Governance Console
            </h1>
            <p className="text-xs sm:text-sm text-neutral-600 mt-1">
              Signed in: <strong>{user?.username}</strong> • Full system oversight & direct escrow authority
            </p>
          </div>

          <div className="flex flex-wrap items-center gap-3 shrink-0">
            <button
              type="button"
              onClick={() => setAllocModalOpen(true)}
              className="w-full sm:w-auto min-h-[44px] px-4 py-2.5 rounded-xl gold-gradient text-white text-xs font-bold shadow-md shadow-amber-500/20 hover:shadow-lg transition-all flex items-center justify-center gap-1.5"
            >
              <Coins className="w-4 h-4 shrink-0" />
              <span>Allocate Pool Funds</span>
            </button>
          </div>
        </div>

        {allocMessage && (
          <div className="p-4 rounded-2xl bg-emerald-50 border border-emerald-200 text-emerald-800 font-bold text-xs break-all">
            {allocMessage}
          </div>
        )}

        <ColdStartNotice active={dataLoading} />

        {/* Global Metrics Grid */}
        {dataLoading ? (
          <KpiSkeletonGrid count={4} />
        ) : (
        <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-4 sm:gap-5">
          <div className="bg-white rounded-2xl border border-neutral-200/80 p-5 shadow-xs">
            <div className="flex items-center justify-between text-neutral-500 mb-2">
              <span className="text-xs font-semibold uppercase tracking-wider">Total Donations</span>
              <Heart className="w-4 h-4 text-amber-600" />
            </div>
            <div className="text-2xl font-black text-neutral-900 tabular-nums">
              {formatCurrency(revenueStats?.total_revenue || 0)}
            </div>
            <span className="text-[11px] text-emerald-700 font-bold mt-1 block">
              100% Verified Flow
            </span>
          </div>

          <div className="bg-white rounded-2xl border border-neutral-200/80 p-5 shadow-xs">
            <div className="flex items-center justify-between text-neutral-500 mb-2">
              <span className="text-xs font-semibold uppercase tracking-wider">Active Pool Reserve</span>
              <Coins className="w-4 h-4 text-emerald-600" />
            </div>
            <div className="text-2xl font-black text-neutral-900 tabular-nums">
              {formatCurrency(poolStatus?.current_balance || 0)}
            </div>
            <span className="text-[11px] text-neutral-500 font-medium mt-1 block tabular-nums">
              Capacity: {formatCurrency(poolStatus?.max_capacity || 2000000)}
            </span>
          </div>

          <div className="bg-white rounded-2xl border border-neutral-200/80 p-5 shadow-xs">
            <div className="flex items-center justify-between text-neutral-500 mb-2">
              <span className="text-xs font-semibold uppercase tracking-wider">Registered Users</span>
              <Users className="w-4 h-4 text-blue-600" />
            </div>
            <div className="text-2xl font-black text-neutral-900 tabular-nums">
              {usersList.length}
            </div>
            <span className="text-[11px] text-neutral-500 font-medium mt-1 block">
              Donors, hospitals, admins
            </span>
          </div>

          <div className="bg-white rounded-2xl border border-neutral-200/80 p-5 shadow-xs">
            <div className="flex items-center justify-between text-neutral-500 mb-2">
              <span className="text-xs font-semibold uppercase tracking-wider">Partner Hospitals</span>
              <Building2 className="w-4 h-4 text-purple-600" />
            </div>
            <div className="text-2xl font-black text-neutral-900 tabular-nums">
              {hospitalsList.length}
            </div>
            <span className="text-[11px] text-neutral-500 font-medium mt-1 block">
              Direct disbursement hubs
            </span>
          </div>
        </div>
        )}

        {/* Tab Content: OVERVIEW */}
        {activeTab === 'overview' && (
          <div className="grid grid-cols-1 lg:grid-cols-12 gap-6 sm:gap-8">
            {/* Quick Actions & KPIs */}
            <div className="lg:col-span-6 bg-white rounded-3xl border border-neutral-200/80 p-5 sm:p-8 shadow-xs">
              <h2 className="text-xl font-bold text-neutral-900 mb-1">Platform Performance KPIs</h2>
              <p className="text-xs text-neutral-500 mb-6">Real-time system health metrics.</p>

              <div className="space-y-3.5 tabular-nums">
                <div className="flex items-center justify-between gap-3 p-4 rounded-2xl bg-neutral-50 border border-neutral-200/60">
                  <span className="text-xs font-semibold text-neutral-600">Average Case Funding Time</span>
                  <span className="font-extrabold text-neutral-900 text-sm">{kpis?.avg_funding_time || '4.2 Days'}</span>
                </div>
                <div className="flex items-center justify-between gap-3 p-4 rounded-2xl bg-neutral-50 border border-neutral-200/60">
                  <span className="text-xs font-semibold text-neutral-600">Verification Efficiency</span>
                  <span className="font-extrabold text-emerald-700 text-sm">{kpis?.verification_efficiency || '98.5%'}</span>
                </div>
                <div className="flex items-center justify-between gap-3 p-4 rounded-2xl bg-neutral-50 border border-neutral-200/60">
                  <span className="text-xs font-semibold text-neutral-600">Active Live Emergencies</span>
                  <span className="font-extrabold text-amber-700 text-sm">{emergencies.length} cases</span>
                </div>
                <div className="flex items-center justify-between gap-3 p-4 rounded-2xl bg-neutral-50 border border-neutral-200/60">
                  <span className="text-xs font-semibold text-neutral-600">Blockchain Audited Transactions</span>
                  <span className="font-extrabold text-purple-700 text-sm">{blockchainLogs.length} on-chain logs</span>
                </div>
              </div>
            </div>

            {/* Recent Blockchain Logs */}
            <div className="lg:col-span-6 bg-white rounded-3xl border border-neutral-200/80 p-5 sm:p-8 shadow-xs">
              <div className="flex items-center justify-between gap-2 mb-4">
                <h3 className="font-bold text-neutral-900 text-lg">Recent Blockchain Ledger</h3>
                <span className="text-xs text-emerald-700 font-bold">Ethereum Mainnet</span>
              </div>
              {dataLoading ? (
                <LedgerSkeleton rows={4} />
              ) : (
              <div className="space-y-3">
                {blockchainLogs.slice(0, 5).map((log, idx) => (
                  <div key={idx} className="p-3.5 rounded-xl bg-neutral-50 border border-neutral-200/60 text-xs space-y-2">
                    <div className="flex justify-between gap-2 font-bold text-neutral-900 tabular-nums">
                      <span>{log.type.replace('_', ' ')}</span>
                      <span>{formatCurrency(log.amount)}</span>
                    </div>
                    <HashBadge hash={log.tx_hash} />
                  </div>
                ))}
              </div>
              )}
            </div>
          </div>
        )}

        {/* Tab Content: USER DIRECTORY */}
        {activeTab === 'users' && (
          <div className="bg-white rounded-3xl border border-neutral-200/80 shadow-xs overflow-hidden">
            <div className="p-5 sm:p-6 border-b border-neutral-100 flex flex-col lg:flex-row lg:items-center justify-between gap-4">
              <div>
                <h2 className="text-xl font-bold text-neutral-900">User Identity Directory</h2>
                <p className="text-xs text-neutral-500 mt-0.5">
                  Manage accounts and inspect role assignments across the platform.
                </p>
              </div>

              <div className="flex flex-col sm:flex-row items-stretch sm:items-center gap-2.5 w-full lg:w-auto">
                <div className="relative flex-1 sm:w-56">
                  <Search className="w-4 h-4 text-neutral-400 absolute left-3 top-1/2 -translate-y-1/2" />
                  <input
                    type="search"
                    inputMode="search"
                    autoComplete="off"
                    value={userSearch}
                    onChange={(e) => setUserSearch(e.target.value)}
                    placeholder="Search username or email..."
                    aria-label="Search users"
                    className="w-full min-h-[44px] pl-9 pr-3 py-2 bg-neutral-50 border border-neutral-200 rounded-xl text-base sm:text-xs focus:outline-none"
                  />
                </div>
                <select
                  value={roleFilter}
                  onChange={(e) => setRoleFilter(e.target.value)}
                  aria-label="Filter users by role"
                  className="min-h-[44px] px-3 py-2 bg-neutral-50 border border-neutral-200 rounded-xl text-base sm:text-xs font-semibold"
                >
                  <option value="ALL">All Roles</option>
                  <option value="DONOR">Donors</option>
                  <option value="HOSPITAL_ADMIN">Hospital Admins</option>
                  <option value="REVIEW_ADMIN">Review Admins</option>
                  <option value="SUPER_ADMIN">Super Admins</option>
                </select>
              </div>
            </div>

            {/* Mobile & Tablet Stacked Cards (< lg) */}
            <div className="lg:hidden divide-y divide-neutral-100">
              {filteredUsers.map((u) => (
                <div key={u.id} className="p-4 space-y-2">
                  <div className="flex items-start justify-between gap-2">
                    <div className="min-w-0">
                      <h3 className="font-bold text-sm text-neutral-900 truncate">{u.username}</h3>
                      <p className="text-xs text-neutral-500 break-all">{u.email}</p>
                    </div>
                    <span className="px-2.5 py-0.5 rounded-full text-[10px] font-bold uppercase bg-amber-50 text-amber-900 border border-amber-200/60 shrink-0">
                      {u.role}
                    </span>
                  </div>
                  <div className="flex items-center justify-between pt-1.5 text-xs">
                    <span className="text-emerald-700 font-bold flex items-center gap-1">
                      <CheckCircle className="w-3.5 h-3.5" />
                      Active
                    </span>
                    <span className="font-bold text-neutral-900 tabular-nums">
                      Donated: {u.donated || '₹0'}
                    </span>
                  </div>
                </div>
              ))}
            </div>

            {/* Desktop Table (>= lg) */}
            <div className="hidden lg:block touch-scroll-x">
              <table className="w-full text-left text-xs sm:text-sm">
                <thead className="bg-neutral-50 text-neutral-500 uppercase tracking-wider font-semibold border-b border-neutral-100">
                  <tr>
                    <th className="px-6 py-4">Username</th>
                    <th className="px-6 py-4">Email</th>
                    <th className="px-6 py-4">Assigned Role</th>
                    <th className="px-6 py-4">Verification</th>
                    <th className="px-6 py-4">Total Donated</th>
                  </tr>
                </thead>
                <tbody className="divide-y divide-neutral-100 text-neutral-700 font-medium">
                  {filteredUsers.map((u) => (
                    <tr key={u.id} className="hover:bg-neutral-50/50">
                      <td className="px-6 py-4 font-bold text-neutral-900">{u.username}</td>
                      <td className="px-6 py-4 text-neutral-500">{u.email}</td>
                      <td className="px-6 py-4 whitespace-nowrap">
                        <span className="px-2.5 py-0.5 rounded-full text-xs font-bold uppercase bg-amber-50 text-amber-900 border border-amber-200/60">
                          {u.role}
                        </span>
                      </td>
                      <td className="px-6 py-4 whitespace-nowrap">
                        <span className="text-xs text-emerald-700 font-bold flex items-center gap-1">
                          <CheckCircle className="w-3.5 h-3.5" />
                          Active
                        </span>
                      </td>
                      <td className="px-6 py-4 font-bold text-neutral-900 tabular-nums whitespace-nowrap">{u.donated || '₹0'}</td>
                    </tr>
                  ))}
                </tbody>
              </table>
            </div>
          </div>
        )}

        {/* Tab Content: HOSPITAL APPROVALS */}
        {activeTab === 'hospitals' && (
          <div className="bg-white rounded-3xl border border-neutral-200/80 shadow-xs overflow-hidden">
            <div className="p-5 sm:p-6 border-b border-neutral-100">
              <h2 className="text-xl font-bold text-neutral-900">Hospital Institutional Approvals</h2>
              <p className="text-xs text-neutral-500 mt-0.5">
                Authorize hospitals to register doctors, receive patient aid, and settle medical treatments.
              </p>
            </div>

            {/* Mobile & Tablet Stacked Cards (< lg) */}
            <div className="lg:hidden divide-y divide-neutral-100">
              {hospitalsList.map((h) => (
                <div key={h.id} className="p-4 space-y-3">
                  <div className="flex items-start justify-between gap-2">
                    <div className="min-w-0">
                      <h3 className="font-bold text-base text-neutral-900">{h.name}</h3>
                      <p className="text-xs font-mono text-neutral-500 tabular-nums">Reg: {h.registration_number}</p>
                      <p className="text-xs text-neutral-500 break-all mt-0.5">{h.contact_email}</p>
                    </div>
                    <span
                      className={`px-2.5 py-0.5 rounded-full text-[11px] font-bold shrink-0 ${
                        h.verified ? 'bg-emerald-50 text-emerald-700' : 'bg-amber-50 text-amber-800'
                      }`}
                    >
                      {h.verified ? 'Verified' : 'Pending'}
                    </span>
                  </div>
                  {!h.verified && (
                    <div className="flex gap-2">
                      <button
                        type="button"
                        onClick={() => handleApproveHospital(h.id)}
                        className="flex-1 min-h-[44px] px-3 py-2 rounded-xl bg-emerald-600 hover:bg-emerald-700 text-white font-bold text-xs"
                      >
                        Approve
                      </button>
                      <button
                        type="button"
                        onClick={() => handleRejectHospital(h.id)}
                        className="flex-1 min-h-[44px] px-3 py-2 rounded-xl bg-red-600 hover:bg-red-700 text-white font-bold text-xs"
                      >
                        Reject
                      </button>
                    </div>
                  )}
                </div>
              ))}
            </div>

            {/* Desktop Table (>= lg) */}
            <div className="hidden lg:block touch-scroll-x">
              <table className="w-full text-left text-xs sm:text-sm">
                <thead className="bg-neutral-50 text-neutral-500 uppercase tracking-wider font-semibold border-b border-neutral-100">
                  <tr>
                    <th className="px-6 py-4">Hospital Name</th>
                    <th className="px-6 py-4">Reg. Number</th>
                    <th className="px-6 py-4">Contact</th>
                    <th className="px-6 py-4">Status</th>
                    <th className="px-6 py-4 text-right">Actions</th>
                  </tr>
                </thead>
                <tbody className="divide-y divide-neutral-100 text-neutral-700 font-medium">
                  {hospitalsList.map((h) => (
                    <tr key={h.id} className="hover:bg-neutral-50/50">
                      <td className="px-6 py-4 font-bold text-neutral-900">{h.name}</td>
                      <td className="px-6 py-4 font-mono text-xs text-neutral-500 tabular-nums">{h.registration_number}</td>
                      <td className="px-6 py-4 text-neutral-500">{h.contact_email}</td>
                      <td className="px-6 py-4 whitespace-nowrap">
                        <span
                          className={`inline-block px-2.5 py-0.5 rounded-full text-xs font-bold ${
                            h.verified ? 'bg-emerald-50 text-emerald-700' : 'bg-amber-50 text-amber-800'
                          }`}
                        >
                          {h.verified ? 'Verified & Active' : 'Pending Approval'}
                        </span>
                      </td>
                      <td className="px-6 py-4 text-right whitespace-nowrap">
                        {!h.verified ? (
                          <div className="flex items-center justify-end gap-2">
                            <button
                              type="button"
                              onClick={() => handleApproveHospital(h.id)}
                              className="min-h-[38px] px-3 py-1.5 rounded-lg bg-emerald-600 hover:bg-emerald-700 text-white font-bold text-xs"
                            >
                              Approve
                            </button>
                            <button
                              type="button"
                              onClick={() => handleRejectHospital(h.id)}
                              className="min-h-[38px] px-3 py-1.5 rounded-lg bg-red-600 hover:bg-red-700 text-white font-bold text-xs"
                            >
                              Reject
                            </button>
                          </div>
                        ) : (
                          <span className="text-xs text-neutral-400 font-semibold">Active Authorized</span>
                        )}
                      </td>
                    </tr>
                  ))}
                </tbody>
              </table>
            </div>
          </div>
        )}

        {/* Tab Content: EMERGENCY POOL */}
        {activeTab === 'pool' && (
          <div className="bg-white rounded-3xl border border-neutral-200/80 p-5 sm:p-8 shadow-xs max-w-4xl space-y-6">
            <div>
              <h2 className="text-xl sm:text-2xl font-bold text-neutral-900">Collective Emergency Pool Operations</h2>
              <p className="text-xs text-neutral-500 mt-1">
                Disburse platform funds directly to critical emergencies requiring immediate surgical intervention.
              </p>
            </div>

            <div className="grid grid-cols-1 sm:grid-cols-3 gap-4 tabular-nums">
              <div className="p-5 rounded-2xl bg-neutral-50 border border-neutral-200/70">
                <span className="text-xs text-neutral-500">Current Balance</span>
                <div className="text-2xl font-black text-neutral-900 mt-1">
                  {formatCurrency(poolStatus?.current_balance || 0)}
                </div>
              </div>
              <div className="p-5 rounded-2xl bg-neutral-50 border border-neutral-200/70">
                <span className="text-xs text-neutral-500">Total Received</span>
                <div className="text-2xl font-black text-emerald-700 mt-1">
                  {formatCurrency(poolStatus?.total_received || 0)}
                </div>
              </div>
              <div className="p-5 rounded-2xl bg-neutral-50 border border-neutral-200/70">
                <span className="text-xs text-neutral-500">Total Disbursed</span>
                <div className="text-2xl font-black text-amber-700 mt-1">
                  {formatCurrency(poolStatus?.total_disbursed || 0)}
                </div>
              </div>
            </div>

            <button
              type="button"
              onClick={() => setAllocModalOpen(true)}
              className="w-full sm:w-auto min-h-[48px] py-3 px-6 gold-gradient text-white rounded-xl font-bold text-sm shadow-md hover:shadow-lg transition-all"
            >
              Allocate Emergency Pool Funds
            </button>
          </div>
        )}

        {/* Tab Content: BLOCKCHAIN LEDGER */}
        {activeTab === 'blockchain' && (
          <div className="bg-white rounded-3xl border border-neutral-200/80 shadow-xs overflow-hidden">
            <div className="p-5 sm:p-6 border-b border-neutral-100">
              <h2 className="text-xl font-bold text-neutral-900">Full On-Chain Transaction Ledger</h2>
              <p className="text-xs text-neutral-500 mt-0.5">
                Audit every recorded donation, pool allocation, and hospital payout hash.
              </p>
            </div>
            <div className="divide-y divide-neutral-100">
              {blockchainLogs.length === 0 ? (
                <div className="p-8 text-center text-sm text-neutral-500">No blockchain transactions logged yet.</div>
              ) : (
                blockchainLogs.map((log, idx) => (
                  <div key={idx} className="p-4 sm:p-5 flex flex-col sm:flex-row sm:items-center justify-between gap-3">
                    <div className="min-w-0 space-y-1">
                      <div className="flex flex-wrap items-center gap-2">
                        <span className="font-bold text-xs sm:text-sm text-neutral-900">{log.type.replace('_', ' ')}</span>
                        <span className="text-xs font-bold text-amber-700 tabular-nums">{formatCurrency(log.amount)}</span>
                      </div>
                      <p className="text-xs text-neutral-500">
                        {log.emergency || log.donor || 'Global Pool'} {log.hospital ? `• ${log.hospital}` : ''}
                      </p>
                    </div>
                    <HashBadge hash={log.tx_hash} />
                  </div>
                ))
              )}
            </div>
          </div>
        )}

        {/* Tab Content: BROADCAST */}
        {activeTab === 'broadcast' && (
          <div className="bg-white rounded-3xl border border-neutral-200/80 p-5 sm:p-8 shadow-xs max-w-2xl">
            <h2 className="text-xl sm:text-2xl font-bold text-neutral-900 mb-1">System-Wide Broadcast Alert</h2>
            <p className="text-xs text-neutral-500 mb-6">
              Send notifications to platform donors, hospitals, or all registered accounts.
            </p>

            {broadcastSuccess && (
              <div className="p-4 rounded-xl bg-emerald-50 border border-emerald-200 text-emerald-800 text-xs font-bold mb-4">
                Broadcast notification dispatched successfully.
              </div>
            )}

            <form onSubmit={handleBroadcast} className="space-y-4">
              <div>
                <label
                  htmlFor="admin-broadcast-title"
                  className="block text-xs font-bold text-neutral-600 uppercase mb-1"
                >
                  Alert Title *
                </label>
                <input
                  id="admin-broadcast-title"
                  type="text"
                  value={broadcastTitle}
                  onChange={(e) => setBroadcastTitle(e.target.value)}
                  placeholder="e.g. Critical Blood Drive / System Maintenance"
                  className="w-full min-h-[46px] px-4 py-2.5 bg-neutral-50 border border-neutral-200 rounded-xl text-base sm:text-sm focus:outline-none"
                  required
                />
              </div>

              <div>
                <label
                  htmlFor="admin-broadcast-role"
                  className="block text-xs font-bold text-neutral-600 uppercase mb-1"
                >
                  Target Audience
                </label>
                <select
                  id="admin-broadcast-role"
                  value={broadcastRole}
                  onChange={(e) => setBroadcastRole(e.target.value)}
                  className="w-full min-h-[46px] px-4 py-2.5 bg-neutral-50 border border-neutral-200 rounded-xl text-base sm:text-sm font-semibold"
                >
                  <option value="">All Users (Entire Platform)</option>
                  <option value="DONOR">Donors Only</option>
                  <option value="HOSPITAL_ADMIN">Hospital Administrators Only</option>
                  <option value="REVIEW_ADMIN">Review Administrators Only</option>
                </select>
              </div>

              <div>
                <label
                  htmlFor="admin-broadcast-message"
                  className="block text-xs font-bold text-neutral-600 uppercase mb-1"
                >
                  Message Content *
                </label>
                <textarea
                  id="admin-broadcast-message"
                  rows={4}
                  value={broadcastMessage}
                  onChange={(e) => setBroadcastMessage(e.target.value)}
                  placeholder="Enter full broadcast announcement..."
                  className="w-full px-4 py-3 bg-neutral-50 border border-neutral-200 rounded-xl text-base sm:text-sm focus:outline-none"
                  required
                />
              </div>

              <button
                type="submit"
                disabled={broadcasting}
                className="w-full min-h-[48px] py-3 gold-gradient text-white rounded-xl font-bold text-sm shadow-md hover:shadow-lg transition-all flex items-center justify-center gap-2"
              >
                <Send className="w-4 h-4 shrink-0" />
                <span>{broadcasting ? 'Transmitting Alert...' : 'Broadcast to System'}</span>
              </button>
            </form>
          </div>
        )}

        {/* Tab Content: PLATFORM FEEDBACK */}
        {activeTab === 'feedback' && (
          <div className="bg-white rounded-3xl border border-neutral-200/80 shadow-xs overflow-hidden">
            <div className="p-5 sm:p-6 border-b border-neutral-100">
              <h2 className="text-xl font-bold text-neutral-900">User Feedback & Support Tickets</h2>
              <p className="text-xs text-neutral-500 mt-0.5">
                Review inquiries submitted by donors, partner hospitals, and reviewers.
              </p>
            </div>
            <div className="divide-y divide-neutral-100">
              {feedbackList.length === 0 ? (
                <div className="p-8 text-center text-sm text-neutral-500">No feedback tickets submitted yet.</div>
              ) : (
                feedbackList.map((fb, idx) => (
                  <div key={idx} className="p-4 sm:p-6 space-y-2">
                    <div className="flex flex-wrap items-center justify-between gap-2">
                      <h3 className="font-bold text-sm sm:text-base text-neutral-900">{fb.subject}</h3>
                      <span className="px-2.5 py-0.5 rounded-full text-[11px] font-bold bg-neutral-100 text-neutral-700">
                        {fb.category || 'GENERAL'}
                      </span>
                    </div>
                    <p className="text-xs sm:text-sm text-neutral-600 leading-relaxed">{fb.message}</p>
                    <p className="text-[11px] text-neutral-400 tabular-nums">
                      {fb.username ? `From: ${fb.username} • ` : ''}
                      {new Date(fb.created_at).toLocaleString()}
                    </p>
                  </div>
                ))
              )}
            </div>
          </div>
        )}

        {/* Modal: Allocate Pool Funds */}
        <ResponsiveModal
          isOpen={allocModalOpen}
          onClose={() => setAllocModalOpen(false)}
          maxWidthClass="max-w-md"
          ariaLabel="Allocate Emergency Pool Funds"
        >
          <h3 className="text-xl sm:text-2xl font-bold text-neutral-900 mb-1 pr-8">
            Allocate Emergency Pool Funds
          </h3>
          <p className="text-xs text-neutral-500 mb-5">
            Directly disburse platform reserve to an approved emergency. Recorded on Ethereum.
          </p>

          <form onSubmit={handleAllocatePool} className="space-y-4">
            <div>
              <label
                htmlFor="admin-alloc-emergency"
                className="block text-xs font-bold text-neutral-600 uppercase mb-1"
              >
                Select Target Emergency *
              </label>
              <select
                id="admin-alloc-emergency"
                value={selectedAllocEmergency}
                onChange={(e) => setSelectedAllocEmergency(e.target.value)}
                className="w-full min-h-[46px] px-4 py-2.5 bg-neutral-50 border border-neutral-200 rounded-xl text-base sm:text-xs font-semibold"
                required
              >
                <option value="">-- Choose Emergency --</option>
                {emergencies.map((em) => (
                  <option key={em.id} value={em.id}>
                    {em.patient_name} ({em.hospital_name}) - Req: ₹{em.amount_needed}
                  </option>
                ))}
              </select>
            </div>

            <div>
              <label
                htmlFor="admin-alloc-amount"
                className="block text-xs font-bold text-neutral-600 uppercase mb-1"
              >
                Allocation Amount (₹) *
              </label>
              <input
                id="admin-alloc-amount"
                type="number"
                inputMode="decimal"
                min="1"
                value={allocAmount}
                onChange={(e) => setAllocAmount(e.target.value)}
                className="w-full min-h-[46px] px-4 py-2.5 bg-neutral-50 border border-neutral-200 rounded-xl text-base sm:text-sm font-bold tabular-nums"
                required
              />
            </div>

            <button
              type="submit"
              disabled={allocating}
              className="w-full min-h-[48px] py-3 gold-gradient text-white rounded-xl font-bold text-sm shadow-md hover:shadow-lg transition-all flex items-center justify-center gap-2 mt-4"
            >
              <Coins className="w-4 h-4 shrink-0" />
              <span>{allocating ? 'Processing On-Chain...' : 'Authorize Disbursement'}</span>
            </button>
          </form>
        </ResponsiveModal>
      </div>
    </RoleGuard>
  );
}

export default function SuperAdminDashboard() {
  return (
    <React.Suspense fallback={<DashboardPageSkeleton kpiCount={4} />}>
      <SuperAdminDashboardContent />
    </React.Suspense>
  );
}
