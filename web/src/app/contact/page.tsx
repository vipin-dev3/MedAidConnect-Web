'use client';

import React, { useState } from 'react';
import Navbar from '@/components/Navbar';
import Footer from '@/components/Footer';
import { useAuth } from '@/context/AuthContext';
import { api } from '@/lib/api';
import { Mail, Phone, MapPin, Send, MessageSquare, CheckCircle, AlertCircle, ShieldCheck } from 'lucide-react';
import AuthModal from '@/components/AuthModal';

export default function ContactPage() {
  const { user } = useAuth();
  const [authModalOpen, setAuthModalOpen] = useState(false);

  const [subject, setSubject] = useState('');
  const [category, setCategory] = useState('GENERAL');
  const [message, setMessage] = useState('');
  const [submitting, setSubmitting] = useState(false);
  const [submitted, setSubmitted] = useState(false);
  const [error, setError] = useState('');

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!user) {
      setAuthModalOpen(true);
      return;
    }

    if (!message) return;

    try {
      setSubmitting(true);
      setError('');
      await api.post('/feedback/', {
        subject: subject || 'General Inquiry',
        category,
        message,
      });

      setSubmitted(true);
      setSubject('');
      setMessage('');
    } catch {
      setError('Failed to submit feedback. Please check your network connection.');
    } finally {
      setSubmitting(false);
    }
  };

  return (
    <div className="min-h-dvh bg-[#FAFAFA] dark:bg-[#0B0D11] flex flex-col transition-colors overflow-x-clip">
      <Navbar />

      <main className="flex-1 py-12 sm:py-16">
        <div className="max-w-6xl mx-auto px-4 sm:px-6 lg:px-8">
          <div className="text-center max-w-2xl mx-auto mb-12 sm:mb-16">
            <div className="inline-flex items-center gap-1.5 px-3 py-1 rounded-full bg-amber-50 dark:bg-amber-500/15 text-amber-800 dark:text-amber-300 border border-amber-200/70 dark:border-amber-500/25 text-xs font-bold uppercase tracking-wider mb-3">
              <MessageSquare className="w-3.5 h-3.5 text-amber-600 dark:text-amber-400 shrink-0" />
              <span>Direct Support & Liaison Desk</span>
            </div>
            <h1 className="text-fluid-h1 font-black text-neutral-900 dark:text-zinc-100 tracking-tight">
              Contact & Support Center
            </h1>
            <p className="mt-4 text-fluid-body text-neutral-600 dark:text-zinc-400">
              Have questions regarding our zero-misuse escrow model, hospital onboarding, or verification? We are here to assist.
            </p>
          </div>

          <div className="grid grid-cols-1 lg:grid-cols-12 gap-6 sm:gap-8 items-start">
            {/* Contact Info Sidebar */}
            <div className="lg:col-span-5 bg-white dark:bg-[#131720] rounded-3xl border border-neutral-200/80 dark:border-[#262B36] p-6 sm:p-8 shadow-xs space-y-6 sm:space-y-8">
              <div>
                <h3 className="text-xl font-bold text-neutral-900 dark:text-zinc-100 mb-1">Direct Communications</h3>
                <p className="text-xs text-neutral-500 dark:text-zinc-400">Reach our medical compliance and technical desks directly.</p>
              </div>

              <div className="space-y-5 text-sm">
                <div className="flex items-start gap-4">
                  <div className="w-11 h-11 rounded-2xl bg-amber-50 dark:bg-amber-500/15 text-amber-600 dark:text-amber-400 flex items-center justify-center shrink-0">
                    <Mail className="w-5 h-5" />
                  </div>
                  <div className="min-w-0">
                    <span className="block font-bold text-neutral-900 dark:text-zinc-100">Email Inquiries</span>
                    <a
                      href="mailto:support@medaidconnect.org"
                      className="text-neutral-600 dark:text-zinc-400 hover:text-amber-700 dark:hover:text-amber-400 break-all inline-flex items-center min-h-[36px]"
                    >
                      support@medaidconnect.org
                    </a>
                  </div>
                </div>

                <div className="flex items-start gap-4">
                  <div className="w-11 h-11 rounded-2xl bg-emerald-50 dark:bg-emerald-500/15 text-emerald-600 dark:text-emerald-400 flex items-center justify-center shrink-0">
                    <Phone className="w-5 h-5" />
                  </div>
                  <div className="min-w-0">
                    <span className="block font-bold text-neutral-900 dark:text-zinc-100">Hospital Emergency Hotline</span>
                    <span className="text-neutral-600 dark:text-zinc-400 tabular-nums">+91 (800) 123-MEDAID</span>
                  </div>
                </div>

                <div className="flex items-start gap-4">
                  <div className="w-11 h-11 rounded-2xl bg-purple-50 dark:bg-purple-500/15 text-purple-600 dark:text-purple-400 flex items-center justify-center shrink-0">
                    <MapPin className="w-5 h-5" />
                  </div>
                  <div className="min-w-0">
                    <span className="block font-bold text-neutral-900 dark:text-zinc-100">Registered Office</span>
                    <span className="text-neutral-600 dark:text-zinc-400">
                      MedAidConnect Foundation, Healthcare Innovation Hub, Bangalore, India
                    </span>
                  </div>
                </div>
              </div>

              <div className="p-4 rounded-2xl bg-neutral-50 dark:bg-[#1B202C] border border-neutral-200/60 dark:border-[#262B36] flex items-center gap-3">
                <ShieldCheck className="w-5 h-5 text-emerald-600 dark:text-emerald-400 shrink-0" />
                <span className="text-xs text-neutral-600 dark:text-zinc-300 font-medium leading-relaxed">
                  Verified institutional queries receive priority response within 2 hours.
                </span>
              </div>
            </div>

            {/* Ticket Submission Form */}
            <div className="lg:col-span-7 bg-white dark:bg-[#131720] rounded-3xl border border-neutral-200/80 dark:border-[#262B36] p-6 sm:p-8 shadow-xs">
              <h3 className="text-xl font-bold text-neutral-900 dark:text-zinc-100 mb-1">Submit an Inquiry or Feedback</h3>
              <p className="text-xs text-neutral-500 dark:text-zinc-400 mb-6">
                Your submission is tracked in the administrative dashboard for quality assurance.
              </p>

              {submitted ? (
                <div className="py-10 text-center space-y-3">
                  <div className="w-12 h-12 rounded-full bg-emerald-50 dark:bg-emerald-500/15 text-emerald-600 dark:text-emerald-400 flex items-center justify-center mx-auto">
                    <CheckCircle className="w-6 h-6" />
                  </div>
                  <h4 className="text-lg font-bold text-neutral-900 dark:text-zinc-100">Inquiry Received</h4>
                  <p className="text-xs text-neutral-500 dark:text-zinc-400 max-w-sm mx-auto">
                    Thank you! Platform administrators have been notified and will review your ticket shortly.
                  </p>
                  <button
                    type="button"
                    onClick={() => setSubmitted(false)}
                    className="mt-4 min-h-[44px] px-5 py-2 rounded-xl text-xs font-bold text-amber-700 dark:text-amber-400 hover:bg-amber-50 dark:hover:bg-amber-500/10"
                  >
                    Submit Another Inquiry
                  </button>
                </div>
              ) : (
                <form onSubmit={handleSubmit} className="space-y-4">
                  {error && (
                    <div className="p-3 rounded-xl bg-red-50 dark:bg-red-500/10 border border-red-200 dark:border-red-500/25 text-red-700 dark:text-red-400 text-xs font-semibold flex items-center gap-2">
                      <AlertCircle className="w-4 h-4 shrink-0" />
                      <span>{error}</span>
                    </div>
                  )}

                  {!user && (
                    <div className="p-3.5 rounded-xl bg-amber-50/70 dark:bg-amber-500/10 border border-amber-200/60 dark:border-amber-500/25 text-xs text-amber-900 dark:text-amber-200 font-medium flex flex-col sm:flex-row sm:items-center justify-between gap-3">
                      <span>Sign in to link this inquiry with your donor or hospital account.</span>
                      <button
                        type="button"
                        onClick={() => setAuthModalOpen(true)}
                        className="min-h-[44px] px-4 rounded-lg gold-gradient text-white text-xs font-bold shrink-0"
                      >
                        Sign In
                      </button>
                    </div>
                  )}

                  <div>
                    <label
                      htmlFor="contact-subject"
                      className="block text-xs font-bold text-neutral-600 dark:text-zinc-400 uppercase mb-1"
                    >
                      Subject *
                    </label>
                    <input
                      id="contact-subject"
                      type="text"
                      value={subject}
                      onChange={(e) => setSubject(e.target.value)}
                      placeholder="e.g. Partner Hospital Verification Details"
                      className="w-full min-h-[46px] px-4 py-2.5 bg-neutral-50 dark:bg-[#1B202C] border border-neutral-200 dark:border-[#2A3140] text-neutral-900 dark:text-zinc-100 placeholder:text-neutral-400 dark:placeholder:text-zinc-500 rounded-xl text-base sm:text-sm focus:outline-none focus:ring-2 focus:ring-amber-500/25"
                      required
                    />
                  </div>

                  <div>
                    <label
                      htmlFor="contact-category"
                      className="block text-xs font-bold text-neutral-600 dark:text-zinc-400 uppercase mb-1"
                    >
                      Category
                    </label>
                    <select
                      id="contact-category"
                      value={category}
                      onChange={(e) => setCategory(e.target.value)}
                      className="w-full min-h-[46px] px-4 py-2.5 bg-neutral-50 dark:bg-[#1B202C] border border-neutral-200 dark:border-[#2A3140] text-neutral-900 dark:text-zinc-100 rounded-xl text-base sm:text-sm font-semibold focus:outline-none focus:ring-2 focus:ring-amber-500/25"
                    >
                      <option value="GENERAL">General Platform Inquiry</option>
                      <option value="HOSPITAL">Hospital Partnership & Escrow</option>
                      <option value="DONOR">Donation & Tax Exemption Receipt</option>
                      <option value="BUG">Technical or UI Issue</option>
                    </select>
                  </div>

                  <div>
                    <label
                      htmlFor="contact-message"
                      className="block text-xs font-bold text-neutral-600 dark:text-zinc-400 uppercase mb-1"
                    >
                      Message *
                    </label>
                    <textarea
                      id="contact-message"
                      rows={5}
                      value={message}
                      onChange={(e) => setMessage(e.target.value)}
                      placeholder="Describe your inquiry, feedback, or suggestion in detail..."
                      className="w-full px-4 py-3 bg-neutral-50 dark:bg-[#1B202C] border border-neutral-200 dark:border-[#2A3140] text-neutral-900 dark:text-zinc-100 placeholder:text-neutral-400 dark:placeholder:text-zinc-500 rounded-xl text-base sm:text-sm focus:outline-none focus:ring-2 focus:ring-amber-500/25"
                      required
                    />
                  </div>

                  <button
                    type="submit"
                    disabled={submitting}
                    className="w-full min-h-[48px] py-3 gold-gradient text-white font-bold rounded-xl shadow-md hover:shadow-lg transition-all flex items-center justify-center gap-2 text-sm"
                  >
                    <Send className="w-4 h-4 shrink-0" />
                    <span>{submitting ? 'Transmitting...' : 'Send Message to Support'}</span>
                  </button>
                </form>
              )}
            </div>
          </div>
        </div>
      </main>

      <Footer />
      <AuthModal isOpen={authModalOpen} onClose={() => setAuthModalOpen(false)} />
    </div>
  );
}
