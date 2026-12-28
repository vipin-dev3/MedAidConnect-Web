import React, { useId } from 'react';

interface ChatbotLogoProps {
  size?: number;
  className?: string;
}

/**
 * Unique MedAidConnect Golden Shield-Bubble with ECG Pulse Emblem.
 * Designed strictly for the clinical gold aesthetic (#f3cf68 -> #d4a017 -> #966f10).
 */
export default function ChatbotLogo({ size = 36, className = '' }: ChatbotLogoProps) {
  const uid = useId().replace(/:/g, '');
  const shieldGradId = `mac-shield-gold-${uid}`;
  const highlightGradId = `mac-shield-hi-${uid}`;

  return (
    <svg
      width={size}
      height={size}
      viewBox="0 0 56 56"
      fill="none"
      xmlns="http://www.w3.org/2000/svg"
      aria-hidden="true"
      className={className}
    >
      <defs>
        <linearGradient id={shieldGradId} x1="6" y1="4" x2="50" y2="52" gradientUnits="userSpaceOnUse">
          <stop offset="0%" stopColor="#F5D36C" />
          <stop offset="52%" stopColor="#D4A017" />
          <stop offset="100%" stopColor="#9A6E0B" />
        </linearGradient>
        <linearGradient id={highlightGradId} x1="12" y1="6" x2="36" y2="28" gradientUnits="userSpaceOnUse">
          <stop offset="0%" stopColor="#FFFFFF" stopOpacity="0.42" />
          <stop offset="100%" stopColor="#FFFFFF" stopOpacity="0" />
        </linearGradient>
      </defs>

      {/* Shield-Chat Hybrid Outer Crest */}
      <path
        d="M28 5C36.6 5 44.2 8.2 47.4 10.6C48.8 11.7 49.5 13.3 49.5 15V27.6C49.5 34.4 46.1 40.3 41.2 44.7L44.2 50.6C44.8 51.7 43.7 52.8 42.5 52.3L34.7 49C32.5 50.1 30.2 50.8 28 51C16.8 49.3 6.5 40 6.5 27.6V15C6.5 13.3 7.2 11.7 8.6 10.6C11.8 8.2 19.4 5 28 5Z"
        fill={`url(#${shieldGradId})`}
        stroke="#FFF8E1"
        strokeOpacity="0.55"
        strokeWidth="1.5"
      />

      {/* Subtle Specular Crest Gloss */}
      <path
        d="M28 8C20.5 8 14 10.7 11.2 12.8C10.4 13.4 9.8 14.3 9.8 15.3V24.5C16.2 18.8 28.4 14.4 46.2 16.3V15.3C46.2 14.3 45.6 13.4 44.8 12.8C42 10.7 35.5 8 28 8Z"
        fill={`url(#${highlightGradId})`}
      />

      {/* Inner Minimalist Medical Frame */}
      <rect
        x="13"
        y="16.5"
        width="30"
        height="21.5"
        rx="8.5"
        fill="#18181B"
        fillOpacity="0.16"
        stroke="#FFFBEB"
        strokeOpacity="0.4"
        strokeWidth="1.2"
      />

      {/* Golden-White ECG Heartbeat Pulse Line */}
      <path
        d="M15.5 27.5H20.8L23.4 20.5L27.6 34.2L30.8 24.4L33.4 27.5H40.5"
        stroke="#FFFFFF"
        strokeWidth="2.6"
        strokeLinecap="round"
        strokeLinejoin="round"
      />

      {/* Radiant Care Beacon Node */}
      <circle cx="40.5" cy="27.5" r="2.3" fill="#FFFDF5" />
    </svg>
  );
}
