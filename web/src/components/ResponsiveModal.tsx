'use client';

import React, { useEffect } from 'react';
import { X } from 'lucide-react';
import { motion, AnimatePresence } from 'framer-motion';

interface ResponsiveModalProps {
  isOpen: boolean;
  onClose: () => void;
  children: React.ReactNode;
  maxWidthClass?: string;
  ariaLabel?: string;
}

/**
 * Mobile-first bottom sheet on small viewports (< sm) and centered dialog on >= sm.
 * Respects safe-area insets and avoids trapping focus behind mobile keyboards.
 */
export default function ResponsiveModal({
  isOpen,
  onClose,
  children,
  maxWidthClass = 'max-w-lg',
  ariaLabel = 'Modal dialog',
}: ResponsiveModalProps) {
  useEffect(() => {
    if (!isOpen) return;
    const handleKeyDown = (event: KeyboardEvent) => {
      if (event.key === 'Escape') {
        onClose();
      }
    };
    window.addEventListener('keydown', handleKeyDown);
    return () => window.removeEventListener('keydown', handleKeyDown);
  }, [isOpen, onClose]);

  return (
    <AnimatePresence>
      {isOpen && (
        <div
          className="fixed inset-0 z-50 flex items-end sm:items-center justify-center p-0 sm:p-4 bg-black/55 backdrop-blur-xs h-dvh"
          role="dialog"
          aria-modal="true"
          aria-label={ariaLabel}
          onClick={(e) => {
            if (e.target === e.currentTarget) onClose();
          }}
        >
          <motion.div
            initial={{ opacity: 0, y: 24, scale: 0.98 }}
            animate={{ opacity: 1, y: 0, scale: 1 }}
            exit={{ opacity: 0, y: 24, scale: 0.98 }}
            transition={{ duration: 0.2, ease: 'easeOut' }}
            className={`relative w-full ${maxWidthClass} bg-white dark:bg-[#131720] text-neutral-900 dark:text-neutral-100 rounded-t-3xl sm:rounded-3xl shadow-2xl border border-neutral-200/80 dark:border-[#262B36] px-5 pt-4 sm:p-8 safe-bottom-sheet overflow-y-auto overscroll-contain max-h-[90svh]`}
          >
            {/* Mobile drag handle indicator */}
            <div className="sm:hidden w-12 h-1.5 rounded-full bg-neutral-300 dark:bg-neutral-700 mx-auto mb-3" />

            <button
              type="button"
              onClick={onClose}
              aria-label="Close modal"
              className="absolute top-3 right-3 sm:top-5 sm:right-5 min-w-[44px] min-h-[44px] rounded-full text-neutral-500 dark:text-neutral-400 hover:text-neutral-800 dark:hover:text-white hover:bg-neutral-100 dark:hover:bg-[#1B202C] flex items-center justify-center transition-colors"
            >
              <X className="w-5 h-5" />
            </button>

            {children}
          </motion.div>
        </div>
      )}
    </AnimatePresence>
  );
}
