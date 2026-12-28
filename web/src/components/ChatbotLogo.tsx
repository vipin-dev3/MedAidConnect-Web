import React, { useId } from 'react';

interface ChatbotLogoProps {
  size?: number;
  className?: string;
}

/**
 * Clean vector SVG of the MedAid Medical Assistant mascot:
 * pearl-white & brushed-gold robot bust with glowing golden eyes/smile,
 * forehead & speech-bubble ECG medical crosses, and chest heart emblem.
 */
export default function ChatbotLogo({ size = 40, className = '' }: ChatbotLogoProps) {
  const uid = useId().replace(/:/g, '');
  const goldId = `mac-bot-gold-${uid}`;
  const goldDarkId = `mac-bot-gold-dark-${uid}`;
  const pearlId = `mac-bot-pearl-${uid}`;
  const visorId = `mac-bot-visor-${uid}`;
  const glowId = `mac-bot-glow-${uid}`;

  return (
    <svg
      width={size}
      height={size}
      viewBox="0 0 128 128"
      fill="none"
      xmlns="http://www.w3.org/2000/svg"
      aria-hidden="true"
      className={className}
    >
      <defs>
        <linearGradient id={goldId} x1="18" y1="12" x2="112" y2="118" gradientUnits="userSpaceOnUse">
          <stop offset="0%" stopColor="#FBE082" />
          <stop offset="50%" stopColor="#DBA01E" />
          <stop offset="100%" stopColor="#9A6807" />
        </linearGradient>

        <linearGradient id={goldDarkId} x1="0" y1="0" x2="1" y2="1">
          <stop offset="0%" stopColor="#C88E14" />
          <stop offset="100%" stopColor="#7C5104" />
        </linearGradient>

        <linearGradient id={pearlId} x1="30" y1="18" x2="90" y2="118" gradientUnits="userSpaceOnUse">
          <stop offset="0%" stopColor="#FFFFFF" />
          <stop offset="68%" stopColor="#F4EFE4" />
          <stop offset="100%" stopColor="#DDD2BE" />
        </linearGradient>

        <linearGradient id={visorId} x1="36" y1="38" x2="82" y2="70" gradientUnits="userSpaceOnUse">
          <stop offset="0%" stopColor="#352B21" />
          <stop offset="100%" stopColor="#15110E" />
        </linearGradient>

        <radialGradient id={glowId} cx="50%" cy="50%" r="50%">
          <stop offset="0%" stopColor="#FFF7CC" />
          <stop offset="55%" stopColor="#F8C13C" />
          <stop offset="100%" stopColor="#D79413" />
        </radialGradient>
      </defs>

      {/* Left Antenna */}
      <path d="M22 47V27" stroke={`url(#${goldId})`} strokeWidth="3.2" strokeLinecap="round" />
      <circle cx="22" cy="24.5" r="4" fill={`url(#${goldId})`} stroke="#8C5D05" strokeWidth="1" />

      {/* Right Antenna */}
      <path d="M96 47V34" stroke={`url(#${goldId})`} strokeWidth="2.8" strokeLinecap="round" />

      {/* Neck & Metallic Collar */}
      <rect x="50" y="75" width="18" height="12" rx="4" fill="#3B352E" />
      <path d="M51 80H67" stroke="#7A7065" strokeWidth="1.5" />
      <path
        d="M42 84C48 89 70 89 76 84L79 90C71 96 47 96 39 90Z"
        fill={`url(#${goldId})`}
      />

      {/* Shoulder Joint Stubs */}
      <path
        d="M27 98C27 90 33 86 40 87L38 111C32 111 27 107 27 101Z"
        fill={`url(#${pearlId})`}
        stroke="#C7B696"
        strokeWidth="1.5"
      />
      <path
        d="M91 98C91 90 85 86 78 87L80 111C86 111 91 107 91 101Z"
        fill={`url(#${pearlId})`}
        stroke="#C7B696"
        strokeWidth="1.5"
      />
      <path d="M28 94C29 90 33 87 37 87" stroke={`url(#${goldId})`} strokeWidth="2.5" strokeLinecap="round" />
      <path d="M90 94C89 90 85 87 81 87" stroke={`url(#${goldId})`} strokeWidth="2.5" strokeLinecap="round" />

      {/* Torso Chest Plate */}
      <path
        d="M37 88C45 92 73 92 81 88L84 111C83 116 73 119 59 119C45 119 35 116 34 111Z"
        fill={`url(#${pearlId})`}
        stroke="#C7B696"
        strokeWidth="1.6"
      />

      {/* Lower Gold Waist Accents */}
      <path d="M35 107L46 117.5C40 117 35.5 114.5 34.5 111Z" fill={`url(#${goldId})`} />
      <path d="M83 107L72 117.5C78 117 82.5 114.5 83.5 111Z" fill={`url(#${goldId})`} />

      {/* Chest Heart Medallion */}
      <circle cx="59" cy="103" r="10.5" fill={`url(#${goldId})`} stroke="#8C5D05" strokeWidth="1.2" />
      <circle cx="59" cy="103" r="7.8" fill={`url(#${glowId})`} />
      <path
        d="M59 108.4C59 108.4 53.2 104.8 53.2 100.9C53.2 99 54.7 97.6 56.5 97.6C57.6 97.6 58.5 98.2 59 99C59.5 98.2 60.4 97.6 61.5 97.6C63.3 97.6 64.8 99 64.8 100.9C64.8 104.8 59 108.4 59 108.4Z"
        fill="#FFFFFF"
      />
      <path d="M59 100.3V105.1M56.6 102.7H61.4" stroke={`url(#${goldDarkId})`} strokeWidth="1.5" strokeLinecap="round" />

      {/* Left & Right Headset Earcups */}
      <rect x="17" y="45" width="11" height="22" rx="5.5" fill={`url(#${goldId})`} stroke="#8C5D05" strokeWidth="1.2" />
      <rect x="90" y="45" width="11" height="22" rx="5.5" fill={`url(#${goldId})`} stroke="#8C5D05" strokeWidth="1.2" />

      {/* Helmet Dome */}
      <path
        d="M25 53C25 27.5 41 18 59 18C77 18 93 27.5 93 53C93 69 80 78 59 78C38 78 25 69 25 53Z"
        fill={`url(#${pearlId})`}
        stroke="#C7B696"
        strokeWidth="1.7"
      />

      {/* Subtle Helmet Panel Seams */}
      <path d="M46 21C44 27 43.5 32 44 37" stroke="#D9CEBA" strokeWidth="1.3" strokeLinecap="round" />
      <path d="M72 21C74 27 74.5 32 74 37" stroke="#D9CEBA" strokeWidth="1.3" strokeLinecap="round" />

      {/* Forehead Gold Cross with White ECG */}
      <path
        d="M55.5 23.5H62.5V27.5H66.5V34.5H62.5V38.5H55.5V34.5H51.5V27.5H55.5V23.5Z"
        fill={`url(#${goldId})`}
        stroke="#9A6807"
        strokeWidth="0.9"
        strokeLinejoin="round"
      />
      <path
        d="M52.5 31H56L57.5 27.5L59.5 34.5L61.2 29.3L62.4 31H65.5"
        stroke="#FFFFFF"
        strokeWidth="1.4"
        strokeLinecap="round"
        strokeLinejoin="round"
      />

      {/* Dark Visor Screen */}
      <path
        d="M32.5 53.5C32.5 41.5 42 38.5 59 38.5C76 38.5 85.5 41.5 85.5 53.5C85.5 65.5 76 72 59 72C42 72 32.5 65.5 32.5 53.5Z"
        fill={`url(#${visorId})`}
        stroke="#D8CBB4"
        strokeWidth="2"
      />

      {/* Glowing Golden Friendly Eyes */}
      <rect x="41.5" y="46.5" width="11.5" height="10" rx="5" fill={`url(#${glowId})`} />
      <rect x="65" y="46.5" width="11.5" height="10" rx="5" fill={`url(#${glowId})`} />

      {/* Glowing Golden Smile */}
      <path
        d="M51 61.5C53.8 65.5 64.2 65.5 67 61.5"
        stroke={`url(#${glowId})`}
        strokeWidth="3"
        strokeLinecap="round"
      />

      {/* Headset Boom Microphone */}
      <path
        d="M95.5 65C94 74 86 78.5 74.5 79"
        stroke={`url(#${goldId})`}
        strokeWidth="2.8"
        strokeLinecap="round"
      />
      <rect x="69" y="76.5" width="8.5" height="5" rx="2.5" fill={`url(#${goldId})`} stroke="#8C5D05" strokeWidth="0.9" />

      {/* Gold-Trimmed Medical Speech Bubble */}
      <path
        d="M84 9H113C117.4 9 121 12.6 121 17V36C121 40.4 117.4 44 113 44H90.5L81.5 50.5L83.5 43.2C79.8 42.1 77 39.3 77 36V17C77 12.6 80.6 9 84 9Z"
        fill={`url(#${pearlId})`}
        stroke={`url(#${goldId})`}
        strokeWidth="3"
        strokeLinejoin="round"
      />

      {/* Speech Bubble Gold Medical Cross + ECG */}
      <path
        d="M94.5 16.5H103.5V22H109V31H103.5V36.5H94.5V31H89V22H94.5V16.5Z"
        fill={`url(#${goldId})`}
        stroke="#9A6807"
        strokeWidth="1"
        strokeLinejoin="round"
      />
      <path
        d="M90.5 26.5H95L97 22L99.5 31L101.8 24.2L103.4 26.5H107.5"
        stroke="#FFFFFF"
        strokeWidth="1.9"
        strokeLinecap="round"
        strokeLinejoin="round"
      />
    </svg>
  );
}
