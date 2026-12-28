'use client';

import React, { useState } from 'react';
import { useRouter } from 'next/navigation';
import { useAuth } from '@/context/AuthContext';
import { getDashboardPath } from '@/lib/auth-utils';
import { api, getApiErrorMessage } from '@/lib/api';
import { Lock, User, AlertCircle, CheckCircle, UserPlus, LogIn } from 'lucide-react';
import ResponsiveModal from './ResponsiveModal';

interface AuthModalProps {
  isOpen: boolean;
  onClose: () => void;
}

export default function AuthModal({ isOpen, onClose }: AuthModalProps) {
  const router = useRouter();
  const { login } = useAuth();

  const [mode, setMode] = useState<'LOGIN' | 'REGISTER'>('LOGIN');
  const [regType, setRegType] = useState<'DONOR' | 'HOSPITAL'>('DONOR');

  // Form states
  const [username, setUsername] = useState('vipin_donor');
  const [password, setPassword] = useState('team@7');
  const [email, setEmail] = useState('');
  const [phone, setPhone] = useState('');

  // Hospital-specific fields
  const [hospitalName, setHospitalName] = useState('');
  const [regNumber, setRegNumber] = useState('');
  const [address, setAddress] = useState('');

  const [loading, setLoading] = useState(false);
  const [error, setError] = useState<string | null>(null);
  const [success, setSuccess] = useState<string | null>(null);

  const handleLoginSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    setError(null);
    setSuccess(null);
    setLoading(true);

    try {
      const loggedUser = await login(username.trim(), password.trim());
      const dest = getDashboardPath(loggedUser.role);
      setSuccess(`Welcome back, ${loggedUser.username}! Redirecting to ${loggedUser.role} dashboard...`);

      setTimeout(() => {
        onClose();
        router.push(dest);
      }, 700);
    } catch (err: unknown) {
      setError(
        getApiErrorMessage(err, 'Invalid credentials. Please verify your username and password.')
      );
    } finally {
      setLoading(false);
    }
  };

  const handleRegisterSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    setError(null);
    setSuccess(null);
    setLoading(true);

    try {
      if (regType === 'DONOR') {
        await api.post('/register/', {
          username: username.trim(),
          email: email.trim(),
          password: password.trim(),
          phone: phone.trim(),
        });
        const loggedUser = await login(username.trim(), password.trim());
        setSuccess('Account created successfully! Taking you to your Donor Dashboard...');
        setTimeout(() => {
          onClose();
          router.push(getDashboardPath(loggedUser.role));
        }, 800);
      } else {
        await api.post('/register/hospital/', {
          username: username.trim(),
          password: password.trim(),
          email: email.trim(),
          phone: phone.trim(),
          hospital_name: hospitalName.trim(),
          registration_number: regNumber.trim(),
          address: address.trim(),
          account_holder_name: hospitalName.trim(),
          bank_name: 'HDFC Bank',
          account_number: '999888777666',
          ifsc_code: 'HDFC0001234',
        });
        setSuccess('Hospital registered successfully! Awaiting Super Admin review.');
        setTimeout(() => {
          setMode('LOGIN');
          setPreset('hospitaladmin', 'team@7');
        }, 2000);
      }
    } catch (err: unknown) {
      setError(
        getApiErrorMessage(err, 'Registration failed. Please check form details.')
      );
    } finally {
      setLoading(false);
    }
  };

  const setPreset = (u: string, p: string) => {
    setUsername(u);
    setPassword(p);
    setError(null);
  };

  return (
    <ResponsiveModal
      isOpen={isOpen}
      onClose={onClose}
      maxWidthClass="max-w-lg"
      ariaLabel={mode === 'LOGIN' ? 'Sign In to MedAidConnect' : 'Create New Account'}
    >
      {/* Header */}
      <div className="text-center mb-5 pr-6 sm:pr-0">
        <div className="w-12 h-12 rounded-2xl gold-gradient mx-auto mb-3 flex items-center justify-center text-white shadow-lg shadow-amber-500/25">
          {mode === 'LOGIN' ? <Lock className="w-6 h-6" /> : <UserPlus className="w-6 h-6" />}
        </div>
        <h3 className="text-xl sm:text-2xl font-black text-neutral-900 dark:text-neutral-50 tracking-tight">
          {mode === 'LOGIN' ? 'Sign In to MedAidConnect' : 'Create New Account'}
        </h3>
        <p className="text-xs text-neutral-500 dark:text-neutral-400 mt-1">
          Secure role-based healthcare fundraising and disbursement portal
        </p>
      </div>

      {/* Mode Switcher Tabs */}
      <div className="flex bg-neutral-100 dark:bg-[#1B202C] p-1 rounded-xl mb-5 text-xs font-bold gap-1">
        <button
          type="button"
          onClick={() => {
            setMode('LOGIN');
            setError(null);
          }}
          className={`flex-1 min-h-[44px] sm:min-h-[38px] rounded-lg transition-all ${
            mode === 'LOGIN' ? 'bg-white dark:bg-[#252C3D] text-neutral-900 dark:text-neutral-50 shadow-xs' : 'text-neutral-500 dark:text-neutral-400 hover:text-neutral-900 dark:hover:text-neutral-100'
          }`}
        >
          Sign In
        </button>
        <button
          type="button"
          onClick={() => {
            setMode('REGISTER');
            setError(null);
          }}
          className={`flex-1 min-h-[44px] sm:min-h-[38px] rounded-lg transition-all ${
            mode === 'REGISTER' ? 'bg-white dark:bg-[#252C3D] text-neutral-900 dark:text-neutral-50 shadow-xs' : 'text-neutral-500 dark:text-neutral-400 hover:text-neutral-900 dark:hover:text-neutral-100'
          }`}
        >
          Register Account
        </button>
      </div>

      {/* Quick Demo Credentials in LOGIN mode */}
      {mode === 'LOGIN' && (
        <div className="mb-5 p-3.5 bg-amber-50/70 dark:bg-amber-500/10 border border-amber-200/60 dark:border-amber-500/30 rounded-2xl">
          <span className="text-[11px] font-bold text-amber-800 dark:text-amber-300 uppercase tracking-wider block mb-2">
            1-Click Role Logins:
          </span>
          <div className="grid grid-cols-1 sm:grid-cols-2 gap-2 text-xs">
            <button
              type="button"
              onClick={() => setPreset('vipin_donor', 'team@7')}
              className="min-h-[44px] sm:min-h-[38px] px-3 bg-white dark:bg-[#1B202C] rounded-lg border border-amber-200 dark:border-[#2E3545] text-amber-900 dark:text-amber-200 font-semibold hover:bg-amber-100/50 dark:hover:bg-[#232938] transition-colors text-left"
            >
              Donor: <span className="font-mono">vipin_donor</span>
            </button>
            <button
              type="button"
              onClick={() => setPreset('hospitaladmin', 'team@7')}
              className="min-h-[44px] sm:min-h-[38px] px-3 bg-white dark:bg-[#1B202C] rounded-lg border border-amber-200 dark:border-[#2E3545] text-amber-900 dark:text-amber-200 font-semibold hover:bg-amber-100/50 dark:hover:bg-[#232938] transition-colors text-left"
            >
              Hospital: <span className="font-mono">hospitaladmin</span>
            </button>
            <button
              type="button"
              onClick={() => setPreset('reviewadmin', 'team@7')}
              className="min-h-[44px] sm:min-h-[38px] px-3 bg-white dark:bg-[#1B202C] rounded-lg border border-amber-200 dark:border-[#2E3545] text-amber-900 dark:text-amber-200 font-semibold hover:bg-amber-100/50 dark:hover:bg-[#232938] transition-colors text-left"
            >
              Reviewer: <span className="font-mono">reviewadmin</span>
            </button>
            <button
              type="button"
              onClick={() => setPreset('superadmin', 'team@7')}
              className="min-h-[44px] sm:min-h-[38px] px-3 bg-white dark:bg-[#1B202C] rounded-lg border border-amber-200 dark:border-[#2E3545] text-amber-900 dark:text-amber-200 font-semibold hover:bg-amber-100/50 dark:hover:bg-[#232938] transition-colors text-left"
            >
              Admin: <span className="font-mono">superadmin</span>
            </button>
          </div>
        </div>
      )}

      {error && (
        <div className="mb-4 p-3 bg-red-50 dark:bg-red-500/15 border border-red-200 dark:border-red-500/30 rounded-xl flex items-center gap-2.5 text-red-700 dark:text-red-300 text-xs font-semibold">
          <AlertCircle className="w-4 h-4 shrink-0" />
          <span>{error}</span>
        </div>
      )}

      {success && (
        <div className="mb-4 p-3 bg-emerald-50 dark:bg-emerald-500/15 border border-emerald-200 dark:border-emerald-500/30 rounded-xl flex items-center gap-2.5 text-emerald-700 dark:text-emerald-300 text-xs font-semibold">
          <CheckCircle className="w-4 h-4 shrink-0" />
          <span>{success}</span>
        </div>
      )}

      {/* LOGIN FORM */}
      {mode === 'LOGIN' ? (
        <form onSubmit={handleLoginSubmit} className="space-y-4">
          <div>
            <label
              htmlFor="auth-login-username"
              className="block text-xs font-bold text-neutral-700 dark:text-neutral-300 uppercase tracking-wider mb-1.5"
            >
              Username
            </label>
            <div className="relative">
              <User className="absolute left-3.5 top-1/2 -translate-y-1/2 w-4 h-4 text-neutral-400" />
              <input
                id="auth-login-username"
                type="text"
                autoComplete="username"
                autoCapitalize="none"
                required
                value={username}
                onChange={(e) => setUsername(e.target.value)}
                className="w-full min-h-[46px] pl-10 pr-4 py-2.5 bg-neutral-50 dark:bg-[#1B202C] border border-neutral-200 dark:border-[#2A303E] text-neutral-900 dark:text-neutral-100 rounded-xl text-base sm:text-sm focus:outline-none focus:ring-2 focus:ring-amber-500/20"
                placeholder="Enter username"
              />
            </div>
          </div>

          <div>
            <label
              htmlFor="auth-login-password"
              className="block text-xs font-bold text-neutral-700 dark:text-neutral-300 uppercase tracking-wider mb-1.5"
            >
              Password
            </label>
            <div className="relative">
              <Lock className="absolute left-3.5 top-1/2 -translate-y-1/2 w-4 h-4 text-neutral-400" />
              <input
                id="auth-login-password"
                type="password"
                autoComplete="current-password"
                required
                value={password}
                onChange={(e) => setPassword(e.target.value)}
                className="w-full min-h-[46px] pl-10 pr-4 py-2.5 bg-neutral-50 dark:bg-[#1B202C] border border-neutral-200 dark:border-[#2A303E] text-neutral-900 dark:text-neutral-100 rounded-xl text-base sm:text-sm focus:outline-none focus:ring-2 focus:ring-amber-500/20"
                placeholder="Enter password"
              />
            </div>
          </div>

          <button
            type="submit"
            disabled={loading}
            className="w-full min-h-[48px] py-3 mt-2 gold-gradient text-white font-bold rounded-xl shadow-lg shadow-amber-600/25 hover:shadow-xl transition-all disabled:opacity-50 text-sm flex items-center justify-center gap-2"
          >
            {loading ? (
              <div className="w-5 h-5 border-2 border-white/30 border-t-white rounded-full animate-spin" />
            ) : (
              <>
                <LogIn className="w-4 h-4 shrink-0" />
                <span>Sign In & Enter Dashboard</span>
              </>
            )}
          </button>
        </form>
      ) : (
        /* REGISTER FORM */
        <form onSubmit={handleRegisterSubmit} className="space-y-4">
          <div className="flex gap-2 mb-2">
            <button
              type="button"
              onClick={() => setRegType('DONOR')}
              className={`flex-1 min-h-[44px] px-3 rounded-xl text-xs font-bold border transition-colors ${
                regType === 'DONOR'
                  ? 'gold-gradient text-white border-transparent'
                  : 'bg-neutral-50 dark:bg-[#1B202C] text-neutral-700 dark:text-neutral-300 border-neutral-200 dark:border-[#2A303E]'
              }`}
            >
              Donor Account
            </button>
            <button
              type="button"
              onClick={() => setRegType('HOSPITAL')}
              className={`flex-1 min-h-[44px] px-3 rounded-xl text-xs font-bold border transition-colors ${
                regType === 'HOSPITAL'
                  ? 'gold-gradient text-white border-transparent'
                  : 'bg-neutral-50 dark:bg-[#1B202C] text-neutral-700 dark:text-neutral-300 border-neutral-200 dark:border-[#2A303E]'
              }`}
            >
              Hospital Institutional
            </button>
          </div>

          <div className="grid grid-cols-1 sm:grid-cols-2 gap-3">
            <div>
              <label
                htmlFor="auth-reg-username"
                className="block text-[11px] font-bold text-neutral-600 dark:text-neutral-400 uppercase mb-1"
              >
                Username *
              </label>
              <input
                id="auth-reg-username"
                type="text"
                autoComplete="username"
                autoCapitalize="none"
                required
                value={username}
                onChange={(e) => setUsername(e.target.value)}
                placeholder="Username"
                className="w-full min-h-[44px] px-3 py-2 bg-neutral-50 dark:bg-[#1B202C] border border-neutral-200 dark:border-[#2A303E] text-neutral-900 dark:text-neutral-100 rounded-xl text-base sm:text-sm focus:outline-none"
              />
            </div>
            <div>
              <label
                htmlFor="auth-reg-password"
                className="block text-[11px] font-bold text-neutral-600 dark:text-neutral-400 uppercase mb-1"
              >
                Password *
              </label>
              <input
                id="auth-reg-password"
                type="password"
                autoComplete="new-password"
                required
                value={password}
                onChange={(e) => setPassword(e.target.value)}
                placeholder="Password"
                className="w-full min-h-[44px] px-3 py-2 bg-neutral-50 dark:bg-[#1B202C] border border-neutral-200 dark:border-[#2A303E] text-neutral-900 dark:text-neutral-100 rounded-xl text-base sm:text-sm focus:outline-none"
              />
            </div>
          </div>

          <div className="grid grid-cols-1 sm:grid-cols-2 gap-3">
            <div>
              <label
                htmlFor="auth-reg-email"
                className="block text-[11px] font-bold text-neutral-600 dark:text-neutral-400 uppercase mb-1"
              >
                Email *
              </label>
              <input
                id="auth-reg-email"
                type="email"
                inputMode="email"
                autoComplete="email"
                required
                value={email}
                onChange={(e) => setEmail(e.target.value)}
                placeholder="name@example.com"
                className="w-full min-h-[44px] px-3 py-2 bg-neutral-50 dark:bg-[#1B202C] border border-neutral-200 dark:border-[#2A303E] text-neutral-900 dark:text-neutral-100 rounded-xl text-base sm:text-sm focus:outline-none"
              />
            </div>
            <div>
              <label
                htmlFor="auth-reg-phone"
                className="block text-[11px] font-bold text-neutral-600 dark:text-neutral-400 uppercase mb-1"
              >
                Phone *
              </label>
              <input
                id="auth-reg-phone"
                type="tel"
                inputMode="tel"
                autoComplete="tel"
                required
                value={phone}
                onChange={(e) => setPhone(e.target.value)}
                placeholder="+91 9876543210"
                className="w-full min-h-[44px] px-3 py-2 bg-neutral-50 dark:bg-[#1B202C] border border-neutral-200 dark:border-[#2A303E] text-neutral-900 dark:text-neutral-100 rounded-xl text-base sm:text-sm focus:outline-none"
              />
            </div>
          </div>

          {regType === 'HOSPITAL' && (
            <div className="space-y-3 pt-2 border-t border-neutral-100 dark:border-[#262B36]">
              <div className="grid grid-cols-1 sm:grid-cols-2 gap-3">
                <div>
                  <label
                    htmlFor="auth-reg-hospital-name"
                    className="block text-[11px] font-bold text-neutral-600 dark:text-neutral-400 uppercase mb-1"
                  >
                    Hospital Name *
                  </label>
                  <input
                    id="auth-reg-hospital-name"
                    type="text"
                    autoComplete="organization"
                    required
                    value={hospitalName}
                    onChange={(e) => setHospitalName(e.target.value)}
                    placeholder="e.g. City General Hospital"
                    className="w-full min-h-[44px] px-3 py-2 bg-neutral-50 dark:bg-[#1B202C] border border-neutral-200 dark:border-[#2A303E] text-neutral-900 dark:text-neutral-100 rounded-xl text-base sm:text-sm focus:outline-none"
                  />
                </div>
                <div>
                  <label
                    htmlFor="auth-reg-hospital-reg"
                    className="block text-[11px] font-bold text-neutral-600 dark:text-neutral-400 uppercase mb-1"
                  >
                    Reg Number *
                  </label>
                  <input
                    id="auth-reg-hospital-reg"
                    type="text"
                    required
                    value={regNumber}
                    onChange={(e) => setRegNumber(e.target.value)}
                    placeholder="e.g. HOSP-2024-991"
                    className="w-full min-h-[44px] px-3 py-2 bg-neutral-50 dark:bg-[#1B202C] border border-neutral-200 dark:border-[#2A303E] text-neutral-900 dark:text-neutral-100 rounded-xl text-base sm:text-sm focus:outline-none"
                  />
                </div>
              </div>
              <div>
                <label
                  htmlFor="auth-reg-hospital-address"
                  className="block text-[11px] font-bold text-neutral-600 dark:text-neutral-400 uppercase mb-1"
                >
                  Official Hospital Address *
                </label>
                <input
                  id="auth-reg-hospital-address"
                  type="text"
                  autoComplete="street-address"
                  required
                  value={address}
                  onChange={(e) => setAddress(e.target.value)}
                  placeholder="Hospital address and city"
                  className="w-full min-h-[44px] px-3 py-2 bg-neutral-50 dark:bg-[#1B202C] border border-neutral-200 dark:border-[#2A303E] text-neutral-900 dark:text-neutral-100 rounded-xl text-base sm:text-sm focus:outline-none"
                />
              </div>
            </div>
          )}

          <button
            type="submit"
            disabled={loading}
            className="w-full min-h-[48px] py-3 mt-2 gold-gradient text-white font-bold rounded-xl shadow-lg shadow-amber-600/25 hover:shadow-xl transition-all disabled:opacity-50 text-sm flex items-center justify-center gap-2"
          >
            {loading ? (
              <div className="w-5 h-5 border-2 border-white/30 border-t-white rounded-full animate-spin" />
            ) : (
              <>
                <UserPlus className="w-4 h-4 shrink-0" />
                <span>Complete Registration</span>
              </>
            )}
          </button>
        </form>
      )}
    </ResponsiveModal>
  );
}
