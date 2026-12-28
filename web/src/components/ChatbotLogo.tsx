import React, { useId } from 'react';

interface ChatbotLogoProps {
  size?: number;
  className?: string;
}

/**
 * Flagship MedAidConnect Bespoke Golden Emblem:
 * Layered champagne-gold shield-bubble with precision bevel, dark obsidian core,
 * glowing medical ECG waveform, and diamond care beacon.
 */
export default function ChatbotLogo({ size = 36, className = '' }: ChatbotLogoProps) {
  const uid = useId().replace(/:/g, '');
  const rimGradId = `mac-gold-rim-${uid}`;
  const shieldGradId = `mac-gold-body-${uid}`;
  const coreGradId = `mac-core-obsidian-${uid}`;
  const glossGradId = `mac-gold-gloss-${uid}`;

  return (
    <svg
      width={size}
      height={size}
      viewBox="0 0 64 64"
      fill="none"
      xmlns="http://www.w3.org/2000/svg"
      aria-hidden="true"
      className={className}
    >
      <defs>
        <linearGradient id={rimGradId} x1="8" y1="4" x2="56" y2="60" gradientUnits="userSpaceOnUse">
          <stop offset="0%" stopColor="#FFF0B8" />
          <stop offset="45%" stopColor="#DFAB25" />
          <stop offset="100%" stopColor="#855804" />
        </linearGradient>

        <linearGradient id={shieldGradId} x1="10" y1="6" x2="54" y2="56" gradientUnits="userSpaceOnUse">
          <stop offset="0%" stopColor="#FCE081" />
          <stop offset="50%" stopColor="#D49A14" />
          <stop offset="100%" stopColor="#946507" />
        </linearGradient>

        <linearGradient id={coreGradId} x1="16" y1="16" x2="48" y2="46" gradientUnits="userSpaceOnUse">
          <stop offset="0%" stopColor="#27221B" />
          <stop offset="100%" stopColor="#12100E" />
        </linearGradient>

        <linearGradient id={glossGradId} x1="16" y1="8" x2="40" y2="32" gradientUnits="userSpaceOnUse">
          <stop offset="0%" stopColor="#FFFFFF" stopOpacity="0.52" />
          <stop offset="100%" stopColor="#FFFFFF" stopOpacity="0" />
        </linearGradient>
      </defs>

      {/* Outer Brushed Gold Shield-Chat Silhouette */}
      <path
        d="M32 5C42.2 5 51.2 8.9 54.8 11.9C56.4 13.2 57.2 15.1 57.2 17.1V31.4C57.2 39.2 53.3 46.1 47.7 51.2L51.1 57.6C51.7 58.8 50.5 60.1 49.2 59.6L40.1 55.9C37.5 57.2 34.8 58 32 58.2C18.8 56.2 6.8 45.5 6.8 31.4V17.1C6.8 15.1 7.6 13.2 9.2 11.9C12.8 8.9 21.8 5 32 5Z"
        fill={`url(#${shieldGradId})`}
        stroke={`url(#${rimGradId})`}
        strokeWidth="1.6"
      />

      {/* Specular Champagne Highlight */}
      <path
        d="M32 8.5C23 8.5 15.4 11.7 12.2 14.2C11.2 15 10.6 16.1 10.6 17.3V26.2C19.5 20.1 34.8 15.8 53.4 18.2V17.3C53.4 16.1 52.8 15 51.8 14.2C48.6 11.7 41 8.5 32 8.5Z"
        fill={`url(#${glossGradId})`}
      />

      {/* Precision Obsidian Medical Crest Core */}
      <rect
        x="14.5"
        y="18"
        width="35"
        height="26"
        rx="10.5"
        fill={`url(#${coreGradId})`}
        stroke="#FBE393"
        strokeOpacity="0.65"
        strokeWidth="1.25"
      />

      {/* Luminous Golden-White ECG Pulse */}
      <path
        d="M18.2 31.5H23.8L26.8 23.4L31.4 38.6L35.2 27.6L38 31.5H45.2"
        stroke="#FFFDF4"
        strokeWidth="2.6"
        strokeLinecap="round"
        strokeLinejoin="round"
      />

      {/* Gold-Crowned Diamond Pulse Beacon */}
      <path
        d="M45.5 27.9L47.3 31.5L45.5 35.1L43.7 31.5L45.5 27.9Z"
        fill="#FCE081"
      />
    </svg>
  );
}
