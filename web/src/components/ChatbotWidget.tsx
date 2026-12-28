'use client';

import React, { useEffect, useRef, useState, useSyncExternalStore } from 'react';
import Link from 'next/link';
import { usePathname } from 'next/navigation';
import { useAuth } from '@/context/AuthContext';
import { api, getApiErrorMessage } from '@/lib/api';
import { getRoleLabel } from '@/lib/auth-utils';
import {
  getSpeechErrorMessage,
  getSpeechRecognitionConstructor,
  isSpeechRecognitionSupported,
  mergeTranscript,
  SpeechRecognitionInstance,
} from '@/lib/speech';
import { ChatbotApiResponse, ChatbotMessage } from '@/types';
import ChatbotLogo from './ChatbotLogo';
import { ColdStartNotice, Skeleton } from './LoadingSkeleton';
import { ArrowRight, Check, Copy, Mic, MicOff, RotateCcw, Send, X } from 'lucide-react';
import { AnimatePresence, motion } from 'framer-motion';

const DEFAULT_SUGGESTIONS: Record<string, string[]> = {
  PUBLIC: [
    'Show urgent cases',
    'Emergency Pool balance',
    'How does zero-misuse escrow work?',
  ],
  DONOR: [
    'Show my donation summary',
    'Urgent emergencies right now',
    'How does hospital escrow work?',
  ],
  HOSPITAL_ADMIN: [
    'What is my hospital status?',
    'How does case verification work?',
    'Emergency Pool balance',
  ],
  REVIEW_ADMIN: [
    'How many cases await review?',
    'How do I verify an emergency?',
    'Active approved cases',
  ],
  SUPER_ADMIN: [
    'Platform status summary',
    'Pending hospital approvals',
    'Emergency Pool balance',
  ],
};

function getWelcomeMessage(role?: string, username?: string): ChatbotMessage {
  const greetingName = username ? `, ${username}` : '';
  return {
    id: 'welcome',
    role: 'assistant',
    content: `Hello${greetingName}! I'm MedAid Assistant. Ask me about verified emergency cases, the Emergency Medical Pool, direct hospital escrow, or your dashboard workflow.`,
    actions: [
      { label: 'Active Emergencies', href: '/emergencies' },
      { label: 'About Escrow', href: '/about' },
    ],
  };
}

export default function ChatbotWidget() {
  const pathname = usePathname();
  const { user } = useAuth();
  const roleKey = user?.role || 'PUBLIC';
  const isDashboard = pathname?.startsWith('/dashboard');

  const [isOpen, setIsOpen] = useState(false);
  const [input, setInput] = useState('');
  const [sending, setSending] = useState(false);
  const [copiedId, setCopiedId] = useState<string | null>(null);
  const [serverSuggestions, setServerSuggestions] = useState<string[] | null>(null);
  const [listening, setListening] = useState(false);
  const [voiceError, setVoiceError] = useState<string | null>(null);
  const [messages, setMessages] = useState<ChatbotMessage[]>(() => [
    getWelcomeMessage(user?.role, user?.username),
  ]);

  const scrollEndRef = useRef<HTMLDivElement | null>(null);
  const inputRef = useRef<HTMLInputElement | null>(null);
  const msgCounterRef = useRef<number>(1);
  const recognitionRef = useRef<SpeechRecognitionInstance | null>(null);
  const baseInputRef = useRef<string>('');

  const speechSupported = useSyncExternalStore(
    () => () => {},
    () => isSpeechRecognitionSupported(),
    () => false
  );

  const suggestions =
    serverSuggestions ?? DEFAULT_SUGGESTIONS[roleKey] ?? DEFAULT_SUGGESTIONS.PUBLIC;

  useEffect(() => {
    return () => {
      recognitionRef.current?.abort();
    };
  }, []);

  useEffect(() => {
    if (!isOpen) {
      recognitionRef.current?.stop();
      return;
    }
    scrollEndRef.current?.scrollIntoView({ behavior: 'smooth' });
    const timer = setTimeout(() => inputRef.current?.focus(), 120);

    const onKeyDown = (event: KeyboardEvent) => {
      if (event.key === 'Escape') {
        setIsOpen(false);
      }
    };
    window.addEventListener('keydown', onKeyDown);
    return () => {
      clearTimeout(timer);
      window.removeEventListener('keydown', onKeyDown);
    };
  }, [isOpen, messages.length, sending]);

  const stopVoiceInput = () => {
    recognitionRef.current?.stop();
    setListening(false);
  };

  const toggleVoiceInput = () => {
    if (listening) {
      stopVoiceInput();
      return;
    }

    const RecognitionCtor = getSpeechRecognitionConstructor();
    if (!RecognitionCtor) {
      setVoiceError('Voice input is not supported in this browser.');
      return;
    }

    setVoiceError(null);
    baseInputRef.current = input;

    const recognition = new RecognitionCtor();
    recognition.lang =
      typeof navigator !== 'undefined' && navigator.language ? navigator.language : 'en-IN';
    recognition.interimResults = true;
    recognition.continuous = false;
    recognition.maxAlternatives = 1;

    recognition.onresult = (event) => {
      let spoken = '';
      for (let i = 0; i < event.results.length; i++) {
        spoken += event.results[i][0]?.transcript || '';
      }
      setInput(mergeTranscript(baseInputRef.current, spoken));
    };

    recognition.onerror = (event) => {
      if (event.error !== 'aborted') {
        setVoiceError(getSpeechErrorMessage(event.error));
      }
      setListening(false);
    };

    recognition.onend = () => {
      setListening(false);
      recognitionRef.current = null;
      inputRef.current?.focus();
    };

    try {
      recognitionRef.current = recognition;
      setListening(true);
      recognition.start();
    } catch {
      setListening(false);
      recognitionRef.current = null;
      setVoiceError(getSpeechErrorMessage());
    }
  };

  const sendMessage = async (rawText: string) => {
    const trimmed = rawText.trim();
    if (!trimmed || sending) return;

    if (listening) {
      stopVoiceInput();
    }
    setVoiceError(null);

    const userId = `user-${msgCounterRef.current++}`;
    const userMsg: ChatbotMessage = {
      id: userId,
      role: 'user',
      content: trimmed,
    };

    const nextHistory = [...messages, userMsg]
      .filter((m) => m.id !== 'welcome')
      .slice(-10)
      .map((m) => ({ role: m.role, content: m.content }));

    setMessages((prev) => [...prev, userMsg]);
    setInput('');
    setSending(true);

    try {
      const res = await api.post<ChatbotApiResponse>('/chatbot/', {
        message: trimmed,
        history: nextHistory.slice(0, -1),
      });

      const assistantMsg: ChatbotMessage = {
        id: `bot-${msgCounterRef.current++}`,
        role: 'assistant',
        content: res.data.reply,
        actions: res.data.actions,
        engine: res.data.engine,
      };

      setMessages((prev) => [...prev, assistantMsg]);
      if (Array.isArray(res.data.suggestions) && res.data.suggestions.length > 0) {
        setServerSuggestions(res.data.suggestions);
      }
    } catch (err: unknown) {
      const errorText = getApiErrorMessage(
        err,
        'Unable to reach MedAid Assistant right now. If the backend just woke from sleep, please try again in a moment.'
      );
      setMessages((prev) => [
        ...prev,
        {
          id: `err-${msgCounterRef.current++}`,
          role: 'assistant',
          content: errorText,
          actions: [{ label: 'Browse Active Emergencies', href: '/emergencies' }],
        },
      ]);
    } finally {
      setSending(false);
    }
  };

  const handleSubmit = (e: React.FormEvent) => {
    e.preventDefault();
    void sendMessage(input);
  };

  const handleReset = () => {
    setMessages([getWelcomeMessage(user?.role, user?.username)]);
    setServerSuggestions(null);
  };

  const handleCopy = async (id: string, content: string) => {
    try {
      await navigator.clipboard.writeText(content);
      setCopiedId(id);
      setTimeout(() => setCopiedId(null), 1600);
    } catch {
      setCopiedId(null);
    }
  };

  const roleBadge = user ? getRoleLabel(user.role) : 'Public Visitor';

  return (
    <>
      {/* Floating Safe-Area Aware Launcher */}
      {!isOpen && (
        <button
          type="button"
          onClick={() => setIsOpen(true)}
          aria-label="Open MedAid Assistant chatbot"
          aria-expanded={isOpen}
          className={`fixed right-4 sm:right-6 z-40 min-w-[56px] min-h-[56px] px-3 sm:px-4 py-2 rounded-full bg-neutral-950 text-white border border-amber-400/50 shadow-2xl gold-glow hover:scale-[1.03] active:scale-[0.98] transition-all flex items-center gap-2.5 ${
            isDashboard
              ? 'bottom-[calc(4.75rem+env(safe-area-inset-bottom))] md:bottom-6'
              : 'bottom-[calc(1rem+env(safe-area-inset-bottom))] sm:bottom-6'
          }`}
        >
          <ChatbotLogo size={36} className="shrink-0" />
          <span className="hidden sm:inline text-xs font-bold tracking-tight pr-1">
            MedAid Assistant
          </span>
        </button>
      )}

      {/* Responsive Chat Drawer (Mobile Bottom Sheet / Desktop Floating Panel) */}
      <AnimatePresence>
        {isOpen && (
          <div
            className="fixed inset-0 z-50 flex items-end justify-center sm:inset-auto sm:bottom-6 sm:right-6 bg-black/35 sm:bg-transparent backdrop-blur-xs sm:backdrop-blur-none"
            role="dialog"
            aria-modal="true"
            aria-label="MedAid Assistant Chat"
            onClick={(e) => {
              if (e.target === e.currentTarget) setIsOpen(false);
            }}
          >
            <motion.div
              initial={{ opacity: 0, y: 24, scale: 0.98 }}
              animate={{ opacity: 1, y: 0, scale: 1 }}
              exit={{ opacity: 0, y: 24, scale: 0.98 }}
              transition={{ duration: 0.18, ease: 'easeOut' }}
              className="w-full sm:w-[400px] bg-white rounded-t-3xl sm:rounded-3xl shadow-2xl border border-neutral-200/90 flex flex-col max-h-[86svh] sm:h-[580px] overflow-hidden"
            >
              {/* Mobile Bottom-Sheet Drag Pill */}
              <div className="sm:hidden pt-2.5 pb-1 bg-neutral-950 flex justify-center">
                <div className="w-11 h-1.5 rounded-full bg-neutral-700" />
              </div>

              {/* Header */}
              <div className="px-4 py-3.5 bg-neutral-950 text-white flex items-center justify-between gap-2 border-b border-amber-500/20">
                <div className="flex items-center gap-3 min-w-0">
                  <ChatbotLogo size={38} className="shrink-0" />
                  <div className="min-w-0">
                    <h2 className="text-sm font-extrabold tracking-tight text-white truncate">
                      MedAid Assistant
                    </h2>
                    <div className="flex items-center gap-1.5 text-[11px] text-amber-300 font-medium">
                      <span className="w-1.5 h-1.5 rounded-full bg-emerald-400 shrink-0" />
                      <span className="truncate">{roleBadge}</span>
                    </div>
                  </div>
                </div>

                <div className="flex items-center gap-1 shrink-0">
                  <button
                    type="button"
                    onClick={handleReset}
                    aria-label="Reset conversation"
                    title="New conversation"
                    className="min-w-[44px] min-h-[44px] sm:min-w-[38px] sm:min-h-[38px] rounded-xl text-neutral-300 hover:text-white hover:bg-white/10 flex items-center justify-center transition-colors"
                  >
                    <RotateCcw className="w-4 h-4" />
                  </button>
                  <button
                    type="button"
                    onClick={() => setIsOpen(false)}
                    aria-label="Close MedAid Assistant"
                    title="Close"
                    className="min-w-[44px] min-h-[44px] sm:min-w-[38px] sm:min-h-[38px] rounded-xl text-neutral-300 hover:text-white hover:bg-white/10 flex items-center justify-center transition-colors"
                  >
                    <X className="w-5 h-5" />
                  </button>
                </div>
              </div>

              {/* Message Feed */}
              <div className="flex-1 overflow-y-auto overscroll-contain p-4 space-y-4 bg-neutral-50/70">
                <ColdStartNotice active={sending} delayMs={3500} />

                {messages.map((msg) => (
                  <div
                    key={msg.id}
                    className={`flex gap-2.5 ${msg.role === 'user' ? 'justify-end' : 'justify-start'}`}
                  >
                    {msg.role === 'assistant' && (
                      <ChatbotLogo size={28} className="shrink-0 mt-0.5" />
                    )}

                    <div
                      className={`max-w-[84%] space-y-2 ${
                        msg.role === 'user'
                          ? 'bg-neutral-900 text-white rounded-2xl rounded-br-sm px-3.5 py-2.5 text-xs sm:text-sm leading-relaxed'
                          : 'bg-white text-neutral-800 border border-neutral-200/80 rounded-2xl rounded-tl-sm px-3.5 py-3 text-xs sm:text-sm leading-relaxed shadow-2xs'
                      }`}
                    >
                      <p className="whitespace-pre-line">{msg.content}</p>

                      {msg.role === 'assistant' && msg.actions && msg.actions.length > 0 && (
                        <div className="flex flex-wrap gap-1.5 pt-1">
                          {msg.actions.map((action) => (
                            <Link
                              key={action.href}
                              href={action.href}
                              onClick={() => setIsOpen(false)}
                              className="min-h-[36px] px-2.5 py-1 rounded-lg bg-amber-50 hover:bg-amber-100 border border-amber-200/80 text-amber-900 text-[11px] font-bold inline-flex items-center gap-1 transition-colors"
                            >
                              <span>{action.label}</span>
                              <ArrowRight className="w-3 h-3 shrink-0" />
                            </Link>
                          ))}
                        </div>
                      )}

                      {msg.role === 'assistant' && msg.id !== 'welcome' && (
                        <div className="flex items-center justify-between gap-2 pt-1 border-t border-neutral-100 text-[10px] text-neutral-400">
                          <span>
                            {msg.engine === 'gemini' ? 'Gemini Verified Grounding' : 'Live DB Assistant'}
                          </span>
                          <button
                            type="button"
                            onClick={() => void handleCopy(msg.id, msg.content)}
                            aria-label="Copy response"
                            className="inline-flex items-center gap-1 px-2 py-1 rounded-md hover:bg-neutral-100 text-neutral-500 hover:text-neutral-800 transition-colors"
                          >
                            {copiedId === msg.id ? (
                              <>
                                <Check className="w-3 h-3 text-emerald-600" />
                                <span className="text-emerald-700 font-semibold">Copied</span>
                              </>
                            ) : (
                              <>
                                <Copy className="w-3 h-3" />
                                <span>Copy</span>
                              </>
                            )}
                          </button>
                        </div>
                      )}
                    </div>
                  </div>
                ))}

                {sending && (
                  <div className="flex gap-2.5 justify-start" role="status" aria-label="MedAid Assistant is typing">
                    <ChatbotLogo size={28} className="shrink-0 mt-0.5" />
                    <div className="bg-white border border-neutral-200/80 rounded-2xl rounded-tl-sm p-3.5 w-56 space-y-2 shadow-2xs">
                      <Skeleton className="h-3.5 w-40" />
                      <Skeleton className="h-3.5 w-48" />
                      <Skeleton className="h-3.5 w-28" />
                    </div>
                  </div>
                )}

                <div ref={scrollEndRef} />
              </div>

              {/* Starter / Follow-up Prompt Chips */}
              <div className="px-3 pt-2 pb-1.5 bg-white border-t border-neutral-100">
                <div className="touch-scroll-x no-scrollbar flex items-center gap-1.5">
                  {suggestions.map((prompt) => (
                    <button
                      key={prompt}
                      type="button"
                      disabled={sending}
                      onClick={() => void sendMessage(prompt)}
                      className="min-h-[36px] px-3 py-1 rounded-full bg-neutral-100 hover:bg-amber-50 hover:text-amber-900 border border-neutral-200/70 hover:border-amber-200 text-neutral-700 text-[11px] font-semibold whitespace-nowrap shrink-0 transition-colors disabled:opacity-50"
                    >
                      {prompt}
                    </button>
                  ))}
                </div>
              </div>

              {/* Input Composer */}
              <form
                onSubmit={handleSubmit}
                className="p-3 bg-white border-t border-neutral-100 safe-bottom-sheet sm:pb-3 space-y-2"
              >
                {(listening || voiceError) && (
                  <div
                    role="status"
                    aria-live="polite"
                    className={`px-3 py-1.5 rounded-xl text-[11px] font-semibold flex items-center justify-between gap-2 ${
                      voiceError
                        ? 'bg-red-50 text-red-700 border border-red-200/80'
                        : 'bg-amber-50 text-amber-900 border border-amber-200/80'
                    }`}
                  >
                    <div className="flex items-center gap-2 min-w-0">
                      {!voiceError && (
                        <span className="w-2 h-2 rounded-full bg-red-600 animate-pulse motion-reduce:animate-none shrink-0" />
                      )}
                      <span className="truncate">
                        {voiceError || 'Listening... speak your question cleanly.'}
                      </span>
                    </div>
                    {voiceError && (
                      <button
                        type="button"
                        onClick={() => setVoiceError(null)}
                        aria-label="Dismiss voice notice"
                        className="text-red-700 hover:text-red-900 font-bold px-1 shrink-0"
                      >
                        Dismiss
                      </button>
                    )}
                  </div>
                )}

                <div className="flex items-center gap-2">
                  <input
                    ref={inputRef}
                    type="text"
                    value={input}
                    onChange={(e) => setInput(e.target.value)}
                    enterKeyHint="send"
                    placeholder={listening ? 'Listening...' : 'Ask about cases, pool, or escrow...'}
                    aria-label="Message MedAid Assistant"
                    maxLength={1000}
                    className="flex-1 min-h-[44px] px-3.5 py-2 bg-neutral-50 border border-neutral-200 rounded-xl text-base sm:text-sm text-neutral-900 focus:outline-none focus:ring-2 focus:ring-amber-500/25 focus:border-amber-500"
                  />
                  {speechSupported && (
                    <button
                      type="button"
                      onClick={toggleVoiceInput}
                      disabled={sending}
                      aria-label={listening ? 'Stop voice input' : 'Start voice-to-text input'}
                      aria-pressed={listening}
                      title={listening ? 'Stop listening' : 'Speak question'}
                      className={`min-w-[44px] min-h-[44px] rounded-xl border flex items-center justify-center shrink-0 transition-all disabled:opacity-45 ${
                        listening
                          ? 'bg-red-600 border-red-600 text-white shadow-md shadow-red-500/25 animate-pulse motion-reduce:animate-none'
                          : 'bg-neutral-50 border-neutral-200 text-neutral-700 hover:text-amber-800 hover:bg-amber-50 hover:border-amber-300'
                      }`}
                    >
                      {listening ? <MicOff className="w-4 h-4" /> : <Mic className="w-4 h-4" />}
                    </button>
                  )}
                  <button
                    type="submit"
                    disabled={sending || !input.trim()}
                    aria-label="Send message"
                    className="min-w-[44px] min-h-[44px] rounded-xl gold-gradient text-white shadow-md shadow-amber-500/20 hover:shadow-lg transition-all flex items-center justify-center shrink-0 disabled:opacity-45"
                  >
                    <Send className="w-4 h-4" />
                  </button>
                </div>
              </form>
            </motion.div>
          </div>
        )}
      </AnimatePresence>
    </>
  );
}
