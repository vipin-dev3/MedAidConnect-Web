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
import { parseBoldSegments, parseChatBlocks } from '@/lib/chatbot-format';
import ChatbotLogo from './ChatbotLogo';
import { ColdStartNotice, Skeleton } from './LoadingSkeleton';
import {
  ArrowRight,
  Check,
  Copy,
  Mic,
  MicOff,
  RotateCcw,
  Send,
  ShieldCheck,
  X,
} from 'lucide-react';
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
    content: `Hello${greetingName}! I'm MedAid Assistant. Ask me about verified emergency cases, the Emergency Medical Pool, direct hospital escrow, or your role workflow.`,
    actions: [
      { label: 'Active Emergencies', href: '/emergencies' },
      { label: 'About Escrow', href: '/about' },
    ],
  };
}

function InlineRichText({ text }: { text: string }) {
  const segments = parseBoldSegments(text);
  return (
    <>
      {segments.map((seg, idx) =>
        seg.bold ? (
          <strong key={idx} className="font-bold text-neutral-900 dark:text-zinc-100">
            {seg.text}
          </strong>
        ) : (
          <React.Fragment key={idx}>{seg.text}</React.Fragment>
        )
      )}
    </>
  );
}

function FormattedAssistantContent({ content }: { content: string }) {
  const blocks = parseChatBlocks(content);
  return (
    <div className="space-y-2 text-[13px] sm:text-sm leading-relaxed text-neutral-800 dark:text-neutral-200">
      {blocks.map((block, index) => {
        if (block.type === 'table') {
          return (
            <div
              key={index}
              className="touch-scroll-x rounded-xl border border-neutral-200/80 dark:border-[#2A303E] bg-neutral-50/70 dark:bg-[#1B202C] overflow-hidden"
            >
              <table className="w-full text-left text-[11px] sm:text-xs border-collapse">
                <thead className="bg-neutral-100/90 dark:bg-[#232938] text-neutral-700 dark:text-zinc-200 border-b border-neutral-200/80 dark:border-[#2A303E]">
                  <tr>
                    {block.headers.map((header, hIdx) => (
                      <th key={hIdx} className="px-2.5 py-2 font-bold whitespace-nowrap">
                        <InlineRichText text={header} />
                      </th>
                    ))}
                  </tr>
                </thead>
                <tbody className="divide-y divide-neutral-200/60 dark:divide-[#262B36]">
                  {block.rows.map((row, rIdx) => (
                    <tr key={rIdx} className="hover:bg-white/70 dark:hover:bg-white/[0.02]">
                      {row.map((cell, cIdx) => (
                        <td
                          key={cIdx}
                          className="px-2.5 py-2 text-neutral-800 dark:text-zinc-200 tabular-nums align-top"
                        >
                          <InlineRichText text={cell} />
                        </td>
                      ))}
                    </tr>
                  ))}
                </tbody>
              </table>
            </div>
          );
        }

        if (block.type === 'bullet') {
          return (
            <div
              key={index}
              className="flex items-start gap-2.5 pl-2.5 pr-2 py-1.5 rounded-xl bg-neutral-50/90 dark:bg-[#1B202C] border border-neutral-200/60 dark:border-[#2A303E]"
            >
              <span className="w-1.5 h-1.5 rounded-full bg-amber-500 dark:bg-amber-400 mt-1.5 shrink-0" />
              <span className="text-xs sm:text-[13px] text-neutral-800 dark:text-neutral-200 leading-snug">
                <InlineRichText text={block.text} />
              </span>
            </div>
          );
        }

        return (
          <p key={index}>
            <InlineRichText text={block.text} />
          </p>
        );
      })}
    </div>
  );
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
    const timer = setTimeout(() => inputRef.current?.focus(), 140);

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

    const userMsg: ChatbotMessage = {
      id: `user-${msgCounterRef.current++}`,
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
    setVoiceError(null);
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
      {/* Flagship Safe-Area Aware Floating Launcher */}
      {!isOpen && (
        <button
          type="button"
          onClick={() => setIsOpen(true)}
          aria-label="Open MedAid Assistant chatbot"
          aria-expanded={isOpen}
          className={`fixed right-4 sm:right-6 z-40 min-w-[60px] min-h-[60px] px-2.5 sm:px-4 py-2 rounded-full bg-gradient-to-br from-neutral-950 via-neutral-900 to-neutral-950 text-white border border-amber-400/55 ring-1 ring-inset ring-white/10 shadow-[0_14px_34px_-8px_rgba(0,0,0,0.55),0_8px_24px_-6px_rgba(212,160,23,0.42)] hover:border-amber-300/80 hover:scale-[1.03] active:scale-[0.98] transition-all flex items-center gap-3 ${
            isDashboard
              ? 'bottom-[calc(4.75rem+env(safe-area-inset-bottom))] md:bottom-6'
              : 'bottom-[calc(1rem+env(safe-area-inset-bottom))] sm:bottom-6'
          }`}
        >
          <ChatbotLogo size={48} className="shrink-0 drop-shadow-[0_2px_8px_rgba(245,211,108,0.35)]" />
          <div className="hidden sm:flex flex-col items-start pr-1 text-left">
            <span className="text-xs font-extrabold tracking-tight text-white leading-tight">
              MedAid Assistant
            </span>
            <span className="text-[10px] font-semibold text-amber-300/90 flex items-center gap-1 leading-tight mt-0.5">
              <span className="w-1.5 h-1.5 rounded-full bg-emerald-400 shrink-0" />
              <span>Verified AI Desk</span>
            </span>
          </div>
        </button>
      )}

      {/* Luxury Responsive Chat Modal / Mobile Bottom Sheet */}
      <AnimatePresence>
        {isOpen && (
          <div
            className="fixed inset-0 z-50 flex items-end justify-center sm:inset-auto sm:bottom-6 sm:right-6 bg-neutral-950/45 sm:bg-transparent backdrop-blur-sm sm:backdrop-blur-none"
            role="dialog"
            aria-modal="true"
            aria-label="MedAid Assistant Chat"
            onClick={(e) => {
              if (e.target === e.currentTarget) setIsOpen(false);
            }}
          >
            <motion.div
              initial={{ opacity: 0, y: 24, scale: 0.97 }}
              animate={{ opacity: 1, y: 0, scale: 1 }}
              exit={{ opacity: 0, y: 24, scale: 0.97 }}
              transition={{ duration: 0.22, ease: 'easeOut' }}
              className="w-full sm:w-[416px] bg-white dark:bg-[#131720] rounded-t-[28px] sm:rounded-[28px] shadow-[0_24px_64px_-12px_rgba(0,0,0,0.45),0_0_0_1px_rgba(212,160,23,0.22)] flex flex-col max-h-[88svh] sm:h-[600px] overflow-hidden"
            >
              {/* Mobile Drag Handle */}
              <div className="sm:hidden pt-2.5 pb-1 bg-neutral-950 flex justify-center">
                <div className="w-12 h-1.5 rounded-full bg-neutral-700/90" />
              </div>

              {/* Obsidian & Champagne Gold Header */}
              <div className="relative px-4 sm:px-5 py-3.5 bg-gradient-to-br from-neutral-950 via-neutral-900 to-neutral-950 text-white overflow-hidden">
                {/* Ambient Golden Halo behind Emblem */}
                <div className="absolute -left-6 -top-8 w-36 h-36 rounded-full bg-amber-500/20 blur-2xl pointer-events-none" />

                <div className="relative flex items-center justify-between gap-2">
                  <div className="flex items-center gap-3 min-w-0">
                    <div className="p-0.5 rounded-2xl bg-amber-400/15 border border-amber-400/30 shadow-inner shrink-0">
                      <ChatbotLogo size={44} />
                    </div>
                    <div className="min-w-0">
                      <div className="flex items-center gap-2">
                        <h2 className="text-sm sm:text-[15px] font-extrabold tracking-tight text-white truncate">
                          MedAid Assistant
                        </h2>
                        <span className="hidden sm:inline-block px-2 py-0.5 rounded-full bg-amber-400/15 border border-amber-300/30 text-[9px] font-extrabold uppercase tracking-wider text-amber-200 shrink-0">
                          Concierge
                        </span>
                      </div>
                      <div className="flex items-center gap-1.5 text-[11px] text-neutral-300 font-medium mt-0.5">
                        <span className="w-1.5 h-1.5 rounded-full bg-emerald-400 shrink-0" />
                        <span className="truncate">{roleBadge} • Live RBAC Sync</span>
                      </div>
                    </div>
                  </div>

                  <div className="flex items-center gap-1.5 shrink-0">
                    <button
                      type="button"
                      onClick={handleReset}
                      aria-label="Reset conversation"
                      title="New conversation"
                      className="min-w-[44px] min-h-[44px] sm:min-w-[36px] sm:min-h-[36px] rounded-xl bg-white/6 hover:bg-white/15 border border-white/10 text-neutral-200 hover:text-white flex items-center justify-center transition-colors"
                    >
                      <RotateCcw className="w-4 h-4" />
                    </button>
                    <button
                      type="button"
                      onClick={() => setIsOpen(false)}
                      aria-label="Close MedAid Assistant"
                      title="Close"
                      className="min-w-[44px] min-h-[44px] sm:min-w-[36px] sm:min-h-[36px] rounded-xl bg-white/6 hover:bg-white/15 border border-white/10 text-neutral-200 hover:text-white flex items-center justify-center transition-colors"
                    >
                      <X className="w-4 h-4" />
                    </button>
                  </div>
                </div>
              </div>

              {/* Hairline Gold Divider */}
              <div className="h-[2px] w-full bg-gradient-to-r from-amber-200/30 via-amber-500/80 to-amber-200/30 shrink-0" />

              {/* Message Feed */}
              <div className="flex-1 overflow-y-auto overscroll-contain p-4 space-y-4 bg-gradient-to-b from-[#FAF9F5] to-neutral-50/90 dark:from-[#0E1219] dark:to-[#11151E]">
                <ColdStartNotice active={sending} delayMs={3500} />

                {messages.map((msg) => {
                  const isWelcome = msg.id === 'welcome';

                  if (isWelcome) {
                    return (
                      <div
                        key={msg.id}
                        className="rounded-2xl bg-gradient-to-br from-amber-50/90 via-white to-white dark:from-amber-500/12 dark:via-[#161B26] dark:to-[#131720] border border-amber-200/80 dark:border-amber-500/30 p-4 shadow-[0_6px_20px_-8px_rgba(212,160,23,0.22)] space-y-3"
                      >
                        <div className="flex items-center justify-between gap-2">
                          <div className="inline-flex items-center gap-1.5 text-[11px] font-bold uppercase tracking-wider text-amber-800 dark:text-amber-300">
                            <ShieldCheck className="w-3.5 h-3.5 text-amber-600 dark:text-amber-400 shrink-0" />
                            <span>Verified Platform Guide</span>
                          </div>
                          <ChatbotLogo size={32} className="shrink-0" />
                        </div>

                        <p className="text-[13px] sm:text-sm text-neutral-700 dark:text-neutral-300 leading-relaxed">
                          {msg.content}
                        </p>

                        {msg.actions && msg.actions.length > 0 && (
                          <div className="flex flex-wrap gap-2 pt-0.5">
                            {msg.actions.map((action) => (
                              <Link
                                key={action.href}
                                href={action.href}
                                onClick={() => setIsOpen(false)}
                                className="min-h-[38px] px-3 py-1.5 rounded-xl bg-white dark:bg-[#1B202C] hover:bg-amber-50 dark:hover:bg-[#232938] border border-amber-200/90 dark:border-amber-500/35 text-amber-900 dark:text-amber-200 text-xs font-bold inline-flex items-center gap-1.5 shadow-2xs transition-colors"
                              >
                                <span>{action.label}</span>
                                <ArrowRight className="w-3.5 h-3.5 text-amber-600 dark:text-amber-400 shrink-0" />
                              </Link>
                            ))}
                          </div>
                        )}
                      </div>
                    );
                  }

                  return (
                    <div
                      key={msg.id}
                      className={`flex gap-2.5 ${msg.role === 'user' ? 'justify-end' : 'justify-start'}`}
                    >
                      {msg.role === 'assistant' && (
                        <ChatbotLogo size={34} className="shrink-0 mt-0.5" />
                      )}

                      <div
                        className={`max-w-[85%] space-y-2.5 ${
                          msg.role === 'user'
                            ? 'bg-gradient-to-br from-neutral-900 to-neutral-800 dark:from-amber-600/25 dark:to-amber-700/20 text-white border border-neutral-700/70 dark:border-amber-400/35 rounded-2xl rounded-br-sm px-4 py-2.5 text-[13px] sm:text-sm leading-relaxed shadow-sm'
                            : 'bg-white dark:bg-[#161B26] text-neutral-800 dark:text-neutral-200 border border-neutral-200/90 dark:border-[#262B36] rounded-2xl rounded-tl-sm px-4 py-3.5 shadow-[0_4px_16px_-6px_rgba(0,0,0,0.08)]'
                        }`}
                      >
                        {msg.role === 'user' ? (
                          <p className="whitespace-pre-line">{msg.content}</p>
                        ) : (
                          <FormattedAssistantContent content={msg.content} />
                        )}

                        {msg.role === 'assistant' && msg.actions && msg.actions.length > 0 && (
                          <div className="flex flex-wrap gap-1.5 pt-1">
                            {msg.actions.map((action) => (
                              <Link
                                key={action.href}
                                href={action.href}
                                onClick={() => setIsOpen(false)}
                                className="min-h-[36px] px-3 py-1 rounded-xl bg-amber-50/90 dark:bg-amber-500/12 hover:bg-amber-100 dark:hover:bg-amber-500/20 border border-amber-200/80 dark:border-amber-500/30 text-amber-900 dark:text-amber-200 text-[11px] font-bold inline-flex items-center gap-1 transition-colors"
                              >
                                <span>{action.label}</span>
                                <ArrowRight className="w-3 h-3 text-amber-700 dark:text-amber-300 shrink-0" />
                              </Link>
                            ))}
                          </div>
                        )}

                        {msg.role === 'assistant' && (
                          <div className="flex items-center justify-between gap-2 pt-2 border-t border-neutral-100 dark:border-[#262B36] text-[10px] text-neutral-500 dark:text-neutral-400">
                            <span className="inline-flex items-center gap-1.5 font-semibold">
                              <span className="w-1.5 h-1.5 rounded-full bg-amber-500 dark:bg-amber-400 shrink-0" />
                              {msg.engine === 'gemini' ? 'Gemini Verified Grounding' : 'Live DB Grounding'}
                            </span>
                            <button
                              type="button"
                              onClick={() => void handleCopy(msg.id, msg.content)}
                              aria-label="Copy response"
                              className="inline-flex items-center gap-1 px-2 py-1 rounded-lg hover:bg-neutral-100 dark:hover:bg-[#1B202C] text-neutral-500 dark:text-neutral-400 hover:text-neutral-900 dark:hover:text-neutral-100 transition-colors"
                            >
                              {copiedId === msg.id ? (
                                <>
                                  <Check className="w-3 h-3 text-emerald-600 dark:text-emerald-400" />
                                  <span className="text-emerald-700 dark:text-emerald-300 font-semibold">Copied</span>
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
                  );
                })}

                {sending && (
                  <div className="flex gap-2.5 justify-start" role="status" aria-label="MedAid Assistant is typing">
                    <ChatbotLogo size={34} className="shrink-0 mt-0.5" />
                    <div className="bg-white dark:bg-[#161B26] border border-neutral-200/90 dark:border-[#262B36] rounded-2xl rounded-tl-sm p-4 w-60 space-y-2.5 shadow-[0_4px_16px_-6px_rgba(0,0,0,0.08)]">
                      <Skeleton className="h-3.5 w-40" />
                      <Skeleton className="h-3.5 w-48" />
                      <Skeleton className="h-3.5 w-28" />
                    </div>
                  </div>
                )}

                <div ref={scrollEndRef} />
              </div>

              {/* Prompt Suggestion Rail */}
              <div className="px-3.5 pt-2.5 pb-1.5 bg-white dark:bg-[#131720] border-t border-neutral-200/70 dark:border-[#262B36]">
                <div className="touch-scroll-x no-scrollbar flex items-center gap-2 pr-2">
                  {suggestions.map((prompt) => (
                    <button
                      key={prompt}
                      type="button"
                      disabled={sending}
                      onClick={() => void sendMessage(prompt)}
                      className="min-h-[36px] px-3.5 py-1 rounded-full bg-[#FAF9F5] dark:bg-[#1B202C] hover:bg-amber-50 dark:hover:bg-[#232938] text-neutral-700 dark:text-neutral-200 hover:text-amber-950 dark:hover:text-amber-200 border border-neutral-200/90 dark:border-[#2A303E] hover:border-amber-300 dark:hover:border-amber-400/50 text-[11px] font-semibold whitespace-nowrap shrink-0 transition-all shadow-2xs disabled:opacity-50"
                    >
                      {prompt}
                    </button>
                  ))}
                </div>
              </div>

              {/* Recessed Pill Input Composer */}
              <form
                onSubmit={handleSubmit}
                className="p-3 bg-white dark:bg-[#131720] safe-bottom-sheet sm:pb-3.5 space-y-2"
              >
                {(listening || voiceError) && (
                  <div
                    role="status"
                    aria-live="polite"
                    className={`px-3.5 py-2 rounded-xl text-[11px] font-semibold flex items-center justify-between gap-2 ${
                      voiceError
                        ? 'bg-red-50 dark:bg-red-500/15 text-red-700 dark:text-red-300 border border-red-200/80 dark:border-red-500/30'
                        : 'bg-amber-50 dark:bg-amber-500/15 text-amber-900 dark:text-amber-200 border border-amber-200/80 dark:border-amber-500/30'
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
                        className="text-red-700 dark:text-red-300 hover:text-red-900 font-bold px-1 shrink-0"
                      >
                        Dismiss
                      </button>
                    )}
                  </div>
                )}

                <div className="flex items-center gap-1.5 p-1.5 rounded-2xl bg-neutral-100/85 dark:bg-[#1B202C] border border-neutral-200/90 dark:border-[#2A303E] focus-within:bg-white dark:focus-within:bg-[#1B202C] focus-within:border-amber-400 focus-within:ring-4 focus-within:ring-amber-500/10 transition-all">
                  <input
                    ref={inputRef}
                    type="text"
                    value={input}
                    onChange={(e) => setInput(e.target.value)}
                    enterKeyHint="send"
                    placeholder={listening ? 'Listening...' : 'Ask about cases, pool, or escrow...'}
                    aria-label="Message MedAid Assistant"
                    maxLength={1000}
                    className="flex-1 min-h-[44px] px-3 py-2 bg-transparent text-base sm:text-sm text-neutral-900 dark:text-neutral-100 placeholder:text-neutral-400 dark:placeholder:text-neutral-500 focus:outline-none"
                  />
                  {speechSupported && (
                    <button
                      type="button"
                      onClick={toggleVoiceInput}
                      disabled={sending}
                      aria-label={listening ? 'Stop voice input' : 'Start voice-to-text input'}
                      aria-pressed={listening}
                      title={listening ? 'Stop listening' : 'Speak question'}
                      className={`min-w-[44px] min-h-[44px] rounded-xl flex items-center justify-center shrink-0 transition-all disabled:opacity-45 ${
                        listening
                          ? 'bg-red-600 text-white shadow-md shadow-red-500/25 animate-pulse motion-reduce:animate-none'
                          : 'bg-white dark:bg-[#232938] border border-neutral-200/80 dark:border-[#323A4E] text-neutral-700 dark:text-neutral-200 hover:text-amber-800 dark:hover:text-amber-300 hover:bg-amber-50 dark:hover:bg-[#2A3245] hover:border-amber-300 shadow-2xs'
                      }`}
                    >
                      {listening ? <MicOff className="w-4 h-4" /> : <Mic className="w-4 h-4" />}
                    </button>
                  )}
                  <button
                    type="submit"
                    disabled={sending || !input.trim()}
                    aria-label="Send message"
                    className="min-w-[44px] min-h-[44px] rounded-xl gold-gradient text-white shadow-md shadow-amber-500/25 hover:shadow-lg transition-all flex items-center justify-center shrink-0 disabled:opacity-40 disabled:shadow-none"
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
