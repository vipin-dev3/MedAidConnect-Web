'use client';

import React, { useState } from 'react';
import { Check, Copy, Hash, WrapText } from 'lucide-react';

interface HashBadgeProps {
  hash?: string | null;
  fallbackLabel?: string;
}

/**
 * Displays blockchain hashes or cryptographic IDs with a horizontal/wrap toggle
 * and a reachable copy button sized comfortably for touchscreens.
 */
export default function HashBadge({
  hash,
  fallbackLabel = 'Verified in Batch',
}: HashBadgeProps) {
  const [wrapped, setWrapped] = useState(false);
  const [copied, setCopied] = useState(false);

  if (!hash) {
    return (
      <span className="font-mono text-xs text-neutral-500 dark:text-neutral-400 tabular-nums">
        {fallbackLabel}
      </span>
    );
  }

  const handleCopy = async () => {
    try {
      await navigator.clipboard.writeText(hash);
      setCopied(true);
      setTimeout(() => setCopied(false), 1800);
    } catch {
      setCopied(false);
    }
  };

  return (
    <div className="flex items-center gap-1.5 max-w-full">
      <div
        className={`flex items-center gap-1.5 px-2.5 py-1.5 rounded-lg bg-neutral-100/90 dark:bg-[#1B202C] border border-neutral-200/80 dark:border-[#2C3344] font-mono text-xs text-neutral-700 dark:text-neutral-200 tabular-nums ${
          wrapped
            ? 'break-all whitespace-normal'
            : 'touch-scroll-x whitespace-nowrap max-w-[170px] sm:max-w-[220px]'
        }`}
      >
        <Hash className="w-3.5 h-3.5 text-neutral-400 shrink-0" />
        <span>{hash}</span>
      </div>

      <button
        type="button"
        onClick={() => setWrapped((prev) => !prev)}
        aria-label={wrapped ? 'Compact hash display' : 'Wrap full hash'}
        title={wrapped ? 'Compact hash' : 'Wrap full hash'}
        className="min-w-[44px] min-h-[44px] lg:min-w-[36px] lg:min-h-[36px] rounded-lg border border-neutral-200 dark:border-[#2C3344] bg-white dark:bg-[#1B202C] text-neutral-600 dark:text-neutral-300 hover:text-neutral-900 dark:hover:text-white hover:bg-neutral-50 dark:hover:bg-[#232938] flex items-center justify-center shrink-0 transition-colors"
      >
        <WrapText className="w-3.5 h-3.5" />
      </button>

      <button
        type="button"
        onClick={handleCopy}
        aria-label={copied ? 'Hash copied' : 'Copy transaction hash'}
        title={copied ? 'Copied' : 'Copy hash'}
        className={`min-w-[44px] min-h-[44px] lg:min-w-[36px] lg:min-h-[36px] rounded-lg border flex items-center justify-center shrink-0 transition-colors ${
          copied
            ? 'border-emerald-300 dark:border-emerald-500/40 bg-emerald-50 dark:bg-emerald-500/15 text-emerald-700 dark:text-emerald-300'
            : 'border-neutral-200 dark:border-[#2C3344] bg-white dark:bg-[#1B202C] text-neutral-600 dark:text-neutral-300 hover:text-neutral-900 dark:hover:text-white hover:bg-neutral-50 dark:hover:bg-[#232938]'
        }`}
      >
        {copied ? <Check className="w-3.5 h-3.5" /> : <Copy className="w-3.5 h-3.5" />}
      </button>
    </div>
  );
}
