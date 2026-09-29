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
    } catch (err: any) {
      setError('Failed to submit feedback. Please check your network connection.');
    } finally {
      setSubmitting(false);
    }
  };

  return (
    <div className="min-h-screen bg-neutral-50/50 flex flex-col">
      <Navbar />

      <main className="flex-1 py-16">
        <div className="max-w-6xl mx-auto px-4 sm:px-6 lg:px-8">
          <div className="text-center max-w-2xl mx-auto mb-16">
            <div className="inline-flex items-center gap-1.5 px-3 py-1 rounded-full bg-amber-50 text-amber-800 text-xs font-bold uppercase tracking-wider mb-3">
              <MessageSquare className="w-3.5 h-3.5 text-amber-600" />
              Direct Support & Liaison Desk
            </div>
            <h1 className="text-3xl sm:text-5xl font-black text-neutral-900 tracking-tight">
              Contact & Support Center
            </h1>
            <p className="mt-4 text-sm sm:text-base text-neutral-600">
              Have questions regarding our zero-misuse escrow model, hospital onboarding, or verification? We are here to assist.
            </p>
          </div>

          <div className="grid grid-cols-1 lg:grid-cols-12 gap-8 items-start">
            {/* Contact Info Sidebar */}
            <div className="lg:col-span-5 bg-white rounded-3xl border border-neutral-200/80 p-8 shadow-xs space-y-8">
              <div>
                <h3 className="text-xl font-bold text-neutral-900 mb-1">Direct Communications</h3>
                <p className="text-xs text-neutral-500">Reach our medical compliance and technical desks directly.</p>
              </div>

              <div className="space-y-6 text-xs sm:text-sm">
                <div className="flex items-start gap-4">
                  <div className="w-10 h-10 rounded-2xl bg-amber-50 text-amber-600 flex items-center justify-center shrink-0">
                    <Mail className="w-5 h-5" />
                  </div>
                  <div>
                    <span className="block font-bold text-neutral-900">Email Inquiries</span>
                    <a href="mailto:support@medaidconnect.org" className="text-neutral-500 hover:text-amber-700">
                      support@medaidconnect.org
                    </a>
                  </div>
                </div>

                <div className="flex items-start gap-4">
                  <div className="w-10 h-10 rounded-2xl bg-emerald-50 text-emerald-600 flex items-center justify-center shrink-0">
                    <Phone className="w-5 h-5" />
                  </div>
                  <div>
                    <span className="block font-bold text-neutral-900">Hospital Emergency Hotline</span>
                    <span className="text-neutral-500">+91 (800) 123-MEDAID</span>
                  </div>
                </div>

                <div className="flex items-start gap-4">
                  <div className="w-10 h-10 rounded-2xl bg-purple-50 text-purple-600 flex items-center justify-center shrink-0">
                    <MapPin className="w-5 h-5" />
                  </div>
                  <div>
                    <span className="block font-bold text-neutral-900">Registered Office</span>
                    <span className="text-neutral-500">
                      MedAidConnect Foundation, Healthcare Innovation Hub, Bangalore, India
                    </span>
                  </div>
                </div>
              </div>

              <div className="p-4 rounded-2xl bg-neutral-50 border border-neutral-200/60 flex items-center gap-3">
                <ShieldCheck className="w-5 h-5 text-emerald-600 shrink-0" />
                <span className="text-xs text-neutral-600 font-medium">
                  Verified institutional queries receive priority response within 2 hours.
                </span>
              </div>
            </div>

            {/* Ticket Submission Form */}
            <div className="lg:col-span-7 bg-white rounded-3xl border border-neutral-200/80 p-8 shadow-xs">
              <h3 className="text-xl font-bold text-neutral-900 mb-1">Submit an Inquiry or Feedback</h3>
              <p className="text-xs text-neutral-500 mb-6">
                Your submission is tracked in the administrative dashboard for quality assurance.
              </p>

              {submitted ? (
                <div className="py-12 text-center space-y-3">
                  <div className="w-12 h-12 rounded-full bg-emerald-50 text-emerald-600 flex items-center justify-center mx-auto">
                    <CheckCircle className="w-6 h-6" />
                  </div>
                  <h4 className="text-lg font-bold text-neutral-900">Inquiry Received</h4>
                  <p className="text-xs text-neutral-500 max-w-sm mx-auto">
                    Thank you! Platform administrators have been notified and will review your ticket shortly.
                  </p>
                  <button
                    onClick={() => setSubmitted(false)}
                    className="mt-4 px-4 py-2 rounded-xl text-xs font-bold text-amber-700 hover:bg-amber-50"
                  >
                    Submit Another Inquiry
                  </button>
                </div>
              ) : (
                <form onSubmit={handleSubmit} className="space-y-4">
                  {error && (
                    <div className="p-3 rounded-xl bg-red-50 border border-red-200 text-red-700 text-xs font-semibold flex items-center gap-2">
                      <AlertCircle className="w-4 h-4 shrink-0" />
                      <span>{error}</span>
                    </div>
                  )}

                  {!user && (
                    <div className="p-3.5 rounded-xl bg-amber-50/70 border border-amber-200/60 text-xs text-amber-900 font-medium flex items-center justify-between">
                      <span>Sign in to link this inquiry with your donor or hospital account.</span>
                      <button
                        type="button"
                        onClick={() => setAuthModalOpen(true)}
                        className="px-3 py-1 rounded-lg gold-gradient text-white text-xs font-bold shrink-0 ml-2"
                      >
                        Sign In
                      </button>
                    </div>
                  )}

                  <div>
                    <label className="block text-xs font-bold text-neutral-600 uppercase mb-1">
                      Subject *
                    </label>
                    <input
                      type="text"
                      value={subject}
                      onChange={(e) => setSubject(e.target.value)}
                      placeholder="e.g. Partner Hospital Verification Details"
                      className="w-full px-4 py-2.5 bg-neutral-50 border border-neutral-200 rounded-xl text-xs sm:text-sm focus:outline-none focus:ring-2 focus:ring-amber-500/20"
                      required
                    />
                  </div>

                  <div>
                    <label className="block text-xs font-bold text-neutral-600 uppercase mb-1">
                      Category
                    </label>
                    <select
                      value={category}
                      onChange={(e) => setCategory(e.target.value)}
                      className="w-full px-4 py-2.5 bg-neutral-50 border border-neutral-200 rounded-xl text-xs sm:text-sm font-semibold focus:outline-none"
                    >
                      <option value="GENERAL">General Platform Inquiry</option>
                      <option value="HOSPITAL">Hospital Partnership & Escrow</option>
                      <option value="DONOR">Donation & Tax Exemption Receipt</option>
                      <option value="BUG">Technical or UI Issue</option>
                    </select>
                  </div>

                  <div>
                    <label className="block text-xs font-bold text-neutral-600 uppercase mb-1">
                      Message *
                    </label>
                    <textarea
                      rows={5}
                      value={message}
                      onChange={(e) => setMessage(e.target.value)}
                      placeholder="Describe your inquiry, feedback, or suggestion in detail..."
                      className="w-full px-4 py-2.5 bg-neutral-50 border border-neutral-200 rounded-xl text-xs sm:text-sm focus:outline-none focus:ring-2 focus:ring-amber-500/20"
                      required
                    />
                  </div>

                  <button
                    type="submit"
                    disabled={submitting}
                    className="w-full py-3.5 gold-gradient text-white font-bold rounded-xl shadow-md hover:shadow-lg transition-all flex items-center justify-center gap-2 text-xs sm:text-sm"
                  >
                    <Send className="w-4 h-4" />
                    {submitting ? 'Transmitting...' : 'Send Message to Support'}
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
