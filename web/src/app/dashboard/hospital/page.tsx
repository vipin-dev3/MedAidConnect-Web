'use client';

import React, { useState, useEffect, useCallback } from 'react';
import { useSearchParams } from 'next/navigation';
import RoleGuard from '@/components/RoleGuard';
import { useAuth } from '@/context/AuthContext';
import { api, getApiErrorMessage } from '@/lib/api';
import { Emergency, HospitalStats, DoctorRecord, NotificationItem } from '@/types';
import {
  Building2,
  Stethoscope,
  Activity,
  Plus,
  CheckCircle,
  Upload,
  UserPlus,
  Heart,
  Bell,
} from 'lucide-react';

function HospitalDashboardContent() {
  const { user } = useAuth();
  const searchParams = useSearchParams();
  const activeTab = searchParams.get('tab') || 'overview';

  const [stats, setStats] = useState<HospitalStats | null>(null);
  const [cases, setCases] = useState<Emergency[]>([]);
  const [doctors, setDoctors] = useState<DoctorRecord[]>([]);
  const [notifications, setNotifications] = useState<NotificationItem[]>([]);

  // New Emergency Modal State
  const [caseModalOpen, setCaseModalOpen] = useState(false);
  const [newPatientName, setNewPatientName] = useState('');
  const [newDisease, setNewDisease] = useState('');
  const [newAmountNeeded, setNewAmountNeeded] = useState('');
  const [newPriority, setNewPriority] = useState('HIGH');
  const [medicalDocFile, setMedicalDocFile] = useState<File | null>(null);
  const [submittingCase, setSubmittingCase] = useState(false);
  const [caseError, setCaseError] = useState('');

  // Add Doctor Modal State
  const [doctorModalOpen, setDoctorModalOpen] = useState(false);
  const [docName, setDocName] = useState('');
  const [docRegNum, setDocRegNum] = useState('');
  const [docDepartment, setDocDepartment] = useState('Cardiology');
  const [docSigFile, setDocSigFile] = useState<File | null>(null);
  const [submittingDoc, setSubmittingDoc] = useState(false);
  const [docError, setDocError] = useState('');

  // Settle Case Modal State
  const [settleModalOpen, setSettleModalOpen] = useState(false);
  const [selectedCaseToSettle, setSelectedCaseToSettle] = useState<Emergency | null>(null);
  const [treatmentSummary, setTreatmentSummary] = useState('');
  const [thankYouNote, setThankYouNote] = useState('');
  const [recoveryImage, setRecoveryImage] = useState<File | null>(null);
  const [settling, setSettling] = useState(false);

  const fetchHospitalData = useCallback(async () => {
    try {
      const [statsRes, casesRes, docsRes, notifsRes] = await Promise.allSettled([
        api.get('/hospitals/dashboard_stats/'),
        api.get('/emergencies/'),
        api.get('/doctors/'),
        api.get('/notifications/'),
      ]);

      if (statsRes.status === 'fulfilled') setStats(statsRes.value.data);
      if (casesRes.status === 'fulfilled') setCases(casesRes.value.data);
      if (docsRes.status === 'fulfilled') setDoctors(docsRes.value.data);
      if (notifsRes.status === 'fulfilled') setNotifications(notifsRes.value.data);
    } catch (err) {
      console.error('Failed to load hospital data:', err);
    }
  }, []);

  useEffect(() => {
    if (!user) return;
    let active = true;
    const load = async () => {
      try {
        const [statsRes, casesRes, docsRes, notifsRes] = await Promise.allSettled([
          api.get('/hospitals/dashboard_stats/'),
          api.get('/emergencies/'),
          api.get('/doctors/'),
          api.get('/notifications/'),
        ]);
        if (!active) return;
        if (statsRes.status === 'fulfilled') setStats(statsRes.value.data);
        if (casesRes.status === 'fulfilled') setCases(casesRes.value.data);
        if (docsRes.status === 'fulfilled') setDoctors(docsRes.value.data);
        if (notifsRes.status === 'fulfilled') setNotifications(notifsRes.value.data);
      } catch (err) {
        console.error('Failed to load hospital data:', err);
      }
    };
    void load();
    return () => {
      active = false;
    };
  }, [user]);

  const handleCreateCase = async (e: React.FormEvent) => {
    e.preventDefault();
    setCaseError('');
    if (!newPatientName || !newDisease || !newAmountNeeded) {
      setCaseError('Please enter all required case fields.');
      return;
    }

    try {
      setSubmittingCase(true);
      const res = await api.post('/emergencies/', {
        patient_name: newPatientName,
        disease: newDisease,
        amount_needed: newAmountNeeded,
        priority: newPriority,
      });

      // If document was provided, upload it for OCR
      if (medicalDocFile && res.data?.id) {
        const formData = new FormData();
        formData.append('emergency', res.data.id);
        formData.append('document_file', medicalDocFile);
        formData.append('document_type', 'PRESCRIPTION');
        try {
          await api.post('/documents/', formData, {
            headers: { 'Content-Type': 'multipart/form-data' },
          });
        } catch (docErr) {
          console.warn('Document upload notice:', docErr);
        }
      }

      setCaseModalOpen(false);
      setNewPatientName('');
      setNewDisease('');
      setNewAmountNeeded('');
      setMedicalDocFile(null);
      void fetchHospitalData();
    } catch (err: unknown) {
      setCaseError(getApiErrorMessage(err, 'Failed to submit case.'));
    } finally {
      setSubmittingCase(false);
    }
  };

  const handleAddDoctor = async (e: React.FormEvent) => {
    e.preventDefault();
    setDocError('');
    if (!docName || !docRegNum || !docDepartment || !docSigFile) {
      setDocError('All fields including the digital signature image are mandatory for anti-fraud.');
      return;
    }

    try {
      setSubmittingDoc(true);
      const formData = new FormData();
      formData.append('doctor_name', docName);
      formData.append('registration_number', docRegNum);
      formData.append('department', docDepartment);
      formData.append('signature_image', docSigFile);

      await api.post('/doctors/', formData, {
        headers: { 'Content-Type': 'multipart/form-data' },
      });

      setDoctorModalOpen(false);
      setDocName('');
      setDocRegNum('');
      setDocSigFile(null);
      void fetchHospitalData();
    } catch (err: unknown) {
      setDocError(getApiErrorMessage(err, 'Failed to register doctor.'));
    } finally {
      setSubmittingDoc(false);
    }
  };

  const handleSettleCase = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!selectedCaseToSettle || !treatmentSummary) return;

    try {
      setSettling(true);
      const formData = new FormData();
      formData.append('treatment_summary', treatmentSummary);
      formData.append('thank_you_note', thankYouNote);
      if (recoveryImage) {
        formData.append('recovery_image', recoveryImage);
      }

      await api.post(`/emergencies/${selectedCaseToSettle.id}/settle/`, formData, {
        headers: { 'Content-Type': 'multipart/form-data' },
      });

      setSettleModalOpen(false);
      setSelectedCaseToSettle(null);
      setTreatmentSummary('');
      setThankYouNote('');
      setRecoveryImage(null);
      void fetchHospitalData();
    } catch (err: unknown) {
      console.error('Settlement error:', err);
    } finally {
      setSettling(false);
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
    <RoleGuard allowedRoles={['HOSPITAL_ADMIN', 'SUPER_ADMIN']}>
      <div className="space-y-8">
        {/* Header */}
        <div className="bg-white rounded-3xl border border-neutral-200/80 p-6 sm:p-8 shadow-xs flex flex-col md:flex-row md:items-center justify-between gap-4">
          <div>
            <div className="inline-flex items-center gap-1.5 px-3 py-1 rounded-full bg-blue-50 text-blue-800 text-xs font-bold uppercase tracking-wider mb-2">
              <Building2 className="w-3.5 h-3.5 text-blue-600" />
              Verified Partner Hospital
            </div>
            <h1 className="text-2xl sm:text-3xl font-extrabold text-neutral-900 tracking-tight">
              Hospital Operations Console
            </h1>
            <p className="text-xs sm:text-sm text-neutral-500 mt-1">
              Registered Hospital: <strong>{user?.username}</strong> • Direct Escrow Beneficiary
            </p>
          </div>

          <div className="flex flex-wrap items-center gap-3">
            <button
              onClick={() => setDoctorModalOpen(true)}
              className="px-4 py-2.5 rounded-xl border border-neutral-200 bg-neutral-50 hover:bg-neutral-100 text-neutral-800 font-bold text-xs flex items-center gap-1.5 transition-colors"
            >
              <UserPlus className="w-4 h-4 text-neutral-600" />
              Add Doctor
            </button>
            <button
              onClick={() => setCaseModalOpen(true)}
              className="px-4 py-2.5 rounded-xl gold-gradient text-white font-bold text-xs shadow-md shadow-amber-500/20 hover:shadow-lg transition-all flex items-center gap-1.5"
            >
              <Plus className="w-4 h-4" />
              Register Emergency
            </button>
          </div>
        </div>

        {/* Metrics Grid */}
        <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-5">
          <div className="bg-white rounded-2xl border border-neutral-200/80 p-5 shadow-xs">
            <div className="flex items-center justify-between text-neutral-400 mb-2">
              <span className="text-xs font-semibold uppercase tracking-wider">Active Emergencies</span>
              <Activity className="w-4 h-4 text-amber-600" />
            </div>
            <div className="text-2xl font-black text-neutral-900">
              {stats?.active_cases || cases.length || 0}
            </div>
            <span className="text-[11px] text-neutral-500 font-medium mt-1 block">
              Currently open in care
            </span>
          </div>

          <div className="bg-white rounded-2xl border border-neutral-200/80 p-5 shadow-xs">
            <div className="flex items-center justify-between text-neutral-400 mb-2">
              <span className="text-xs font-semibold uppercase tracking-wider">Total Received</span>
              <Heart className="w-4 h-4 text-emerald-600" />
            </div>
            <div className="text-2xl font-black text-neutral-900">
              {formatCurrency(stats?.total_raised || 0)}
            </div>
            <span className="text-[11px] text-emerald-600 font-bold mt-1 block">
              Disbursed to hospital
            </span>
          </div>

          <div className="bg-white rounded-2xl border border-neutral-200/80 p-5 shadow-xs">
            <div className="flex items-center justify-between text-neutral-400 mb-2">
              <span className="text-xs font-semibold uppercase tracking-wider">Registered Doctors</span>
              <Stethoscope className="w-4 h-4 text-blue-600" />
            </div>
            <div className="text-2xl font-black text-neutral-900">
              {doctors.length}
            </div>
            <span className="text-[11px] text-neutral-500 font-medium mt-1 block">
              Verified with signature
            </span>
          </div>

          <div className="bg-white rounded-2xl border border-neutral-200/80 p-5 shadow-xs">
            <div className="flex items-center justify-between text-neutral-400 mb-2">
              <span className="text-xs font-semibold uppercase tracking-wider">Total Cases Logged</span>
              <Building2 className="w-4 h-4 text-purple-600" />
            </div>
            <div className="text-2xl font-black text-neutral-900">
              {stats?.total_cases || cases.length || 0}
            </div>
            <span className="text-[11px] text-neutral-500 font-medium mt-1 block">
              Platform lifetime cases
            </span>
          </div>
        </div>

        {/* Tab Content: OVERVIEW / CASES */}
        {(activeTab === 'overview' || activeTab === 'cases') && (
          <div className="bg-white rounded-3xl border border-neutral-200/80 shadow-xs overflow-hidden">
            <div className="p-6 border-b border-neutral-100 flex flex-col sm:flex-row sm:items-center justify-between gap-4">
              <div>
                <h2 className="text-xl font-bold text-neutral-900">Hospital Emergency Cases</h2>
                <p className="text-xs text-neutral-500 mt-0.5">
                  Track case status through Review Administration, Crowdfunding, and Discharge Settlement.
                </p>
              </div>
              <button
                onClick={() => setCaseModalOpen(true)}
                className="px-3.5 py-2 rounded-xl gold-gradient text-white text-xs font-bold shadow-xs hover:shadow-md transition-all self-start sm:self-auto flex items-center gap-1.5"
              >
                <Plus className="w-4 h-4" />
                Register New Emergency
              </button>
            </div>

            <div className="overflow-x-auto">
              <table className="w-full text-left text-xs sm:text-sm">
                <thead className="bg-neutral-50 text-neutral-500 uppercase tracking-wider font-semibold border-b border-neutral-100">
                  <tr>
                    <th className="px-6 py-4">Patient Name</th>
                    <th className="px-6 py-4">Condition</th>
                    <th className="px-6 py-4">Priority</th>
                    <th className="px-6 py-4">Required</th>
                    <th className="px-6 py-4">Raised</th>
                    <th className="px-6 py-4">Status</th>
                    <th className="px-6 py-4 text-right">Actions</th>
                  </tr>
                </thead>
                <tbody className="divide-y divide-neutral-100 text-neutral-700 font-medium">
                  {cases.length === 0 ? (
                    <tr>
                      <td colSpan={7} className="px-6 py-12 text-center text-neutral-400">
                        No emergencies submitted yet. Click &quot;Register New Emergency&quot; to begin.
                      </td>
                    </tr>
                  ) : (
                    cases.map((c) => {
                      const statusColor =
                        c.status === 'APPROVED'
                          ? 'bg-emerald-50 text-emerald-700'
                          : c.status === 'PENDING'
                          ? 'bg-amber-50 text-amber-800'
                          : c.status === 'FUNDED'
                          ? 'bg-purple-50 text-purple-700'
                          : c.status === 'CLOSED'
                          ? 'bg-neutral-100 text-neutral-600'
                          : 'bg-red-50 text-red-700';

                      return (
                        <tr key={c.id} className="hover:bg-neutral-50/50">
                          <td className="px-6 py-4 font-bold text-neutral-900">
                            {c.patient_name}
                          </td>
                          <td className="px-6 py-4 text-neutral-600">{c.disease}</td>
                          <td className="px-6 py-4 font-bold text-xs">
                            <span className="px-2 py-0.5 rounded bg-red-50 text-red-700">
                              {c.priority}
                            </span>
                          </td>
                          <td className="px-6 py-4 font-bold text-neutral-900">
                            {formatCurrency(c.amount_needed)}
                          </td>
                          <td className="px-6 py-4 font-bold text-amber-700">
                            {formatCurrency(c.amount_raised)}
                          </td>
                          <td className="px-6 py-4">
                            <span className={`inline-block px-2.5 py-0.5 rounded-full text-xs font-bold ${statusColor}`}>
                              {c.status}
                            </span>
                          </td>
                          <td className="px-6 py-4 text-right">
                            {c.status === 'CLOSED' ? (
                              <span className="text-xs text-neutral-400 font-semibold">Settled</span>
                            ) : (
                              <button
                                onClick={() => {
                                  setSelectedCaseToSettle(c);
                                  setSettleModalOpen(true);
                                }}
                                className="px-3 py-1.5 rounded-lg border border-neutral-200 text-xs font-bold text-neutral-700 hover:bg-neutral-100"
                              >
                                Settle Discharge
                              </button>
                            )}
                          </td>
                        </tr>
                      );
                    })
                  )}
                </tbody>
              </table>
            </div>
          </div>
        )}

        {/* Tab Content: DOCTORS */}
        {activeTab === 'doctors' && (
          <div className="bg-white rounded-3xl border border-neutral-200/80 shadow-xs overflow-hidden">
            <div className="p-6 border-b border-neutral-100 flex items-center justify-between">
              <div>
                <h2 className="text-xl font-bold text-neutral-900">Authorized Doctors Directory</h2>
                <p className="text-xs text-neutral-500 mt-0.5">
                  Doctors registered with signatures for automated OCR prescription matching and fraud prevention.
                </p>
              </div>
              <button
                onClick={() => setDoctorModalOpen(true)}
                className="px-3.5 py-2 rounded-xl gold-gradient text-white text-xs font-bold shadow-xs hover:shadow-md transition-all flex items-center gap-1.5"
              >
                <Plus className="w-4 h-4" />
                Add Authorized Doctor
              </button>
            </div>

            <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-5 p-6">
              {doctors.length === 0 ? (
                <div className="col-span-3 py-12 text-center text-neutral-400 text-sm">
                  No doctors registered yet. Add a doctor with digital signature.
                </div>
              ) : (
                doctors.map((doc) => (
                  <div
                    key={doc.id}
                    className="p-5 rounded-2xl border border-neutral-200/70 bg-neutral-50/50 flex flex-col justify-between"
                  >
                    <div>
                      <div className="flex items-center justify-between gap-2 mb-2">
                        <span className="px-2 py-0.5 rounded text-[10px] font-bold uppercase bg-blue-50 text-blue-700">
                          {doc.department}
                        </span>
                        <span className="text-[11px] font-semibold text-emerald-700 flex items-center gap-1">
                          <CheckCircle className="w-3 h-3" />
                          Signature Verified
                        </span>
                      </div>
                      <h4 className="font-bold text-neutral-900 text-base">{doc.doctor_name}</h4>
                      <p className="text-xs text-neutral-500 font-mono mt-0.5">
                        Reg: {doc.registration_number}
                      </p>
                    </div>

                    <div className="mt-4 pt-3 border-t border-neutral-200/60 flex items-center justify-between text-xs text-neutral-400">
                      <span>Status: Active</span>
                      <span>Verified Onboarding</span>
                    </div>
                  </div>
                ))
              )}
            </div>
          </div>
        )}

        {/* Tab Content: NOTIFICATIONS */}
        {activeTab === 'notifications' && (
          <div className="bg-white rounded-3xl border border-neutral-200/80 shadow-xs overflow-hidden">
            <div className="p-6 border-b border-neutral-100">
              <h2 className="text-xl font-bold text-neutral-900">Hospital Operational Alerts</h2>
              <p className="text-xs text-neutral-500 mt-0.5">
                Notifications regarding emergency approvals, donor funding releases, and administrative messages.
              </p>
            </div>
            <div className="divide-y divide-neutral-100">
              {notifications.length === 0 ? (
                <div className="py-12 text-center text-neutral-400 text-sm">
                  No notifications found.
                </div>
              ) : (
                notifications.map((notif, idx) => (
                  <div key={idx} className="p-5 flex items-start gap-4 hover:bg-neutral-50/50">
                    <div className="w-8 h-8 rounded-full bg-blue-50 border border-blue-100 flex items-center justify-center text-blue-600 shrink-0">
                      <Bell className="w-4 h-4" />
                    </div>
                    <div>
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

        {/* Modal: Create Emergency Case */}
        {caseModalOpen && (
          <div className="fixed inset-0 z-50 flex items-center justify-center p-4 bg-black/40 backdrop-blur-xs">
            <div className="bg-white rounded-3xl shadow-2xl border border-neutral-100 p-8 max-w-lg w-full relative">
              <button
                onClick={() => setCaseModalOpen(false)}
                className="absolute top-6 right-6 p-2 rounded-full text-neutral-400 hover:text-neutral-700"
              >
                ✕
              </button>

              <h3 className="text-2xl font-bold text-neutral-900 mb-1">
                Register New Emergency Case
              </h3>
              <p className="text-xs text-neutral-500 mb-6">
                Case will be routed to Review Administration for clinical and document verification.
              </p>

              {caseError && (
                <div className="p-3.5 mb-4 rounded-xl bg-red-50 border border-red-200 text-red-700 text-xs font-semibold">
                  {caseError}
                </div>
              )}

              <form onSubmit={handleCreateCase} className="space-y-4">
                <div>
                  <label className="block text-xs font-bold text-neutral-600 uppercase mb-1">
                    Patient Name *
                  </label>
                  <input
                    type="text"
                    value={newPatientName}
                    onChange={(e) => setNewPatientName(e.target.value)}
                    placeholder="e.g. Ramesh Patel"
                    className="w-full px-4 py-2.5 bg-neutral-50 border border-neutral-200 rounded-xl text-xs sm:text-sm focus:outline-none focus:ring-2 focus:ring-amber-500/20"
                    required
                  />
                </div>

                <div>
                  <label className="block text-xs font-bold text-neutral-600 uppercase mb-1">
                    Medical Diagnosis / Condition *
                  </label>
                  <input
                    type="text"
                    value={newDisease}
                    onChange={(e) => setNewDisease(e.target.value)}
                    placeholder="e.g. Acute Coronary Syndrome"
                    className="w-full px-4 py-2.5 bg-neutral-50 border border-neutral-200 rounded-xl text-xs sm:text-sm focus:outline-none focus:ring-2 focus:ring-amber-500/20"
                    required
                  />
                </div>

                <div className="grid grid-cols-2 gap-3">
                  <div>
                    <label className="block text-xs font-bold text-neutral-600 uppercase mb-1">
                      Amount Needed (₹) *
                    </label>
                    <input
                      type="number"
                      value={newAmountNeeded}
                      onChange={(e) => setNewAmountNeeded(e.target.value)}
                      placeholder="e.g. 150000"
                      className="w-full px-4 py-2.5 bg-neutral-50 border border-neutral-200 rounded-xl text-xs sm:text-sm focus:outline-none focus:ring-2 focus:ring-amber-500/20"
                      required
                    />
                  </div>
                  <div>
                    <label className="block text-xs font-bold text-neutral-600 uppercase mb-1">
                      Priority Level
                    </label>
                    <select
                      value={newPriority}
                      onChange={(e) => setNewPriority(e.target.value)}
                      className="w-full px-4 py-2.5 bg-neutral-50 border border-neutral-200 rounded-xl text-xs sm:text-sm focus:outline-none focus:ring-2 focus:ring-amber-500/20"
                    >
                      <option value="CRITICAL">Critical (Immediate Care)</option>
                      <option value="HIGH">High Priority</option>
                      <option value="MEDIUM">Medium Priority</option>
                    </select>
                  </div>
                </div>

                <div>
                  <label className="block text-xs font-bold text-neutral-600 uppercase mb-1">
                    Upload Prescription / Hospital Estimate
                  </label>
                  <input
                    type="file"
                    onChange={(e) => setMedicalDocFile(e.target.files?.[0] || null)}
                    className="w-full text-xs text-neutral-500 file:mr-4 file:py-2 file:px-4 file:rounded-xl file:border-0 file:text-xs file:font-semibold file:bg-neutral-100 file:text-neutral-700 hover:file:bg-neutral-200 cursor-pointer"
                  />
                  <span className="text-[10px] text-neutral-400 mt-1 block">
                    File will be processed via OCR and doctor signature verification.
                  </span>
                </div>

                <button
                  type="submit"
                  disabled={submittingCase}
                  className="w-full py-3.5 gold-gradient text-white rounded-xl font-bold text-xs sm:text-sm shadow-md hover:shadow-lg transition-all flex items-center justify-center gap-2 mt-6"
                >
                  <Upload className="w-4 h-4" />
                  {submittingCase ? 'Submitting to Review Admin...' : 'Submit Emergency for Review'}
                </button>
              </form>
            </div>
          </div>
        )}

        {/* Modal: Add Doctor */}
        {doctorModalOpen && (
          <div className="fixed inset-0 z-50 flex items-center justify-center p-4 bg-black/40 backdrop-blur-xs">
            <div className="bg-white rounded-3xl shadow-2xl border border-neutral-100 p-8 max-w-md w-full relative">
              <button
                onClick={() => setDoctorModalOpen(false)}
                className="absolute top-6 right-6 p-2 rounded-full text-neutral-400 hover:text-neutral-700"
              >
                ✕
              </button>

              <h3 className="text-2xl font-bold text-neutral-900 mb-1">
                Add Authorized Doctor
              </h3>
              <p className="text-xs text-neutral-500 mb-6">
                Registered doctors can endorse medical estimates for automated OCR verification.
              </p>

              {docError && (
                <div className="p-3 mb-4 rounded-xl bg-red-50 border border-red-200 text-red-700 text-xs font-semibold">
                  {docError}
                </div>
              )}

              <form onSubmit={handleAddDoctor} className="space-y-4">
                <div>
                  <label className="block text-xs font-bold text-neutral-600 uppercase mb-1">
                    Doctor Name *
                  </label>
                  <input
                    type="text"
                    value={docName}
                    onChange={(e) => setDocName(e.target.value)}
                    placeholder="e.g. Dr. Priya Sharma"
                    className="w-full px-4 py-2.5 bg-neutral-50 border border-neutral-200 rounded-xl text-xs sm:text-sm focus:outline-none focus:ring-2 focus:ring-amber-500/20"
                    required
                  />
                </div>

                <div>
                  <label className="block text-xs font-bold text-neutral-600 uppercase mb-1">
                    Medical Council Reg. Number *
                  </label>
                  <input
                    type="text"
                    value={docRegNum}
                    onChange={(e) => setDocRegNum(e.target.value)}
                    placeholder="e.g. MCI-2024-8841"
                    className="w-full px-4 py-2.5 bg-neutral-50 border border-neutral-200 rounded-xl text-xs sm:text-sm focus:outline-none focus:ring-2 focus:ring-amber-500/20"
                    required
                  />
                </div>

                <div>
                  <label className="block text-xs font-bold text-neutral-600 uppercase mb-1">
                    Department
                  </label>
                  <input
                    type="text"
                    value={docDepartment}
                    onChange={(e) => setDocDepartment(e.target.value)}
                    placeholder="e.g. Cardiology, Oncology, ICU"
                    className="w-full px-4 py-2.5 bg-neutral-50 border border-neutral-200 rounded-xl text-xs sm:text-sm focus:outline-none focus:ring-2 focus:ring-amber-500/20"
                    required
                  />
                </div>

                <div>
                  <label className="block text-xs font-bold text-neutral-600 uppercase mb-1">
                    Doctor Signature Image *
                  </label>
                  <input
                    type="file"
                    accept="image/*"
                    onChange={(e) => setDocSigFile(e.target.files?.[0] || null)}
                    className="w-full text-xs text-neutral-500 file:mr-4 file:py-2 file:px-4 file:rounded-xl file:border-0 file:text-xs file:font-semibold file:bg-neutral-100 file:text-neutral-700 hover:file:bg-neutral-200 cursor-pointer"
                    required
                  />
                  <span className="text-[10px] text-neutral-400 mt-1 block">
                    Used to authenticate prescription stamps against fraud.
                  </span>
                </div>

                <button
                  type="submit"
                  disabled={submittingDoc}
                  className="w-full py-3.5 gold-gradient text-white rounded-xl font-bold text-xs sm:text-sm shadow-md hover:shadow-lg transition-all flex items-center justify-center gap-2 mt-6"
                >
                  <CheckCircle className="w-4 h-4" />
                  {submittingDoc ? 'Registering Doctor...' : 'Save Doctor Profile'}
                </button>
              </form>
            </div>
          </div>
        )}

        {/* Modal: Settle Case */}
        {settleModalOpen && selectedCaseToSettle && (
          <div className="fixed inset-0 z-50 flex items-center justify-center p-4 bg-black/40 backdrop-blur-xs">
            <div className="bg-white rounded-3xl shadow-2xl border border-neutral-100 p-8 max-w-lg w-full relative">
              <button
                onClick={() => setSettleModalOpen(false)}
                className="absolute top-6 right-6 p-2 rounded-full text-neutral-400 hover:text-neutral-700"
              >
                ✕
              </button>

              <h3 className="text-2xl font-bold text-neutral-900 mb-1">
                Discharge & Settle Emergency
              </h3>
              <p className="text-xs text-neutral-500 mb-6">
                Complete clinical treatment for <strong>{selectedCaseToSettle.patient_name}</strong> and notify donors.
              </p>

              <form onSubmit={handleSettleCase} className="space-y-4">
                <div>
                  <label className="block text-xs font-bold text-neutral-600 uppercase mb-1">
                    Treatment Summary *
                  </label>
                  <textarea
                    rows={3}
                    value={treatmentSummary}
                    onChange={(e) => setTreatmentSummary(e.target.value)}
                    placeholder="e.g. Successfully completed emergency bypass graft surgery. Patient discharged in stable condition."
                    className="w-full px-4 py-2.5 bg-neutral-50 border border-neutral-200 rounded-xl text-xs sm:text-sm focus:outline-none focus:ring-2 focus:ring-amber-500/20"
                    required
                  />
                </div>

                <div>
                  <label className="block text-xs font-bold text-neutral-600 uppercase mb-1">
                    Thank You Note to Donors
                  </label>
                  <textarea
                    rows={2}
                    value={thankYouNote}
                    onChange={(e) => setThankYouNote(e.target.value)}
                    placeholder="A heartfelt message of gratitude to the contributors..."
                    className="w-full px-4 py-2.5 bg-neutral-50 border border-neutral-200 rounded-xl text-xs sm:text-sm focus:outline-none focus:ring-2 focus:ring-amber-500/20"
                  />
                </div>

                <div>
                  <label className="block text-xs font-bold text-neutral-600 uppercase mb-1">
                    Recovery Photo (Optional)
                  </label>
                  <input
                    type="file"
                    accept="image/*"
                    onChange={(e) => setRecoveryImage(e.target.files?.[0] || null)}
                    className="w-full text-xs text-neutral-500 file:mr-4 file:py-2 file:px-4 file:rounded-xl file:border-0 file:text-xs file:font-semibold file:bg-neutral-100 file:text-neutral-700 hover:file:bg-neutral-200 cursor-pointer"
                  />
                </div>

                <button
                  type="submit"
                  disabled={settling}
                  className="w-full py-3.5 gold-gradient text-white rounded-xl font-bold text-xs sm:text-sm shadow-md hover:shadow-lg transition-all flex items-center justify-center gap-2 mt-6"
                >
                  <CheckCircle className="w-4 h-4" />
                  {settling ? 'Settling Case...' : 'Mark Treatment Complete & Settle'}
                </button>
              </form>
            </div>
          </div>
        )}
      </div>
    </RoleGuard>
  );
}

export default function HospitalDashboard() {
  return (
    <React.Suspense fallback={<div className="p-8 text-neutral-400 text-xs">Loading hospital dashboard...</div>}>
      <HospitalDashboardContent />
    </React.Suspense>
  );
}
