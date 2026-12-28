import React, { useId } from 'react';

interface ChatbotLogoProps {
  size?: number;
  className?: string;
}

/**
 * 3D-shaded volumetric vector emblem of the MedAid Medical Assistant:
 * multi-stop spherical ceramic pearl head, metallic brushed-gold headset & bevels,
 * glass visor with curved specular glaze, radial eye glow, and elevated 3D speech crest.
 */
export default function ChatbotLogo({ size = 46, className = '' }: ChatbotLogoProps) {
  const uid = useId().replace(/:/g, '');
  const pearl3D = `mac-3d-pearl-${uid}`;
  const body3D = `mac-3d-body-${uid}`;
  const gold3D = `mac-3d-gold-${uid}`;
  const goldRim = `mac-3d-gold-rim-${uid}`;
  const visor3D = `mac-3d-visor-${uid}`;
  const glassSheen = `mac-3d-glass-${uid}`;
  const specCap = `mac-3d-spec-${uid}`;
  const eyeGlow = `mac-3d-eye-${uid}`;
  const heartGlow = `mac-3d-heart-${uid}`;
  const dropShadow = `mac-3d-shadow-${uid}`;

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
        {/* 3D Spherical Ceramic Pearl Shading (Top-Left Key Light) */}
        <radialGradient id={pearl3D} cx="36%" cy="28%" r="68%" fx="32%" fy="24%">
          <stop offset="0%" stopColor="#FFFFFF" />
          <stop offset="48%" stopColor="#F5F0E6" />
          <stop offset="82%" stopColor="#D7CEBC" />
          <stop offset="100%" stopColor="#B3A792" />
        </radialGradient>

        <radialGradient id={body3D} cx="42%" cy="25%" r="72%">
          <stop offset="0%" stopColor="#FFFFFF" />
          <stop offset="58%" stopColor="#EFE9DC" />
          <stop offset="100%" stopColor="#BFB49E" />
        </radialGradient>

        {/* Metallic Brushed 3D Gold (5-stop Cylindrical Specular) */}
        <linearGradient id={gold3D} x1="16" y1="10" x2="112" y2="118" gradientUnits="userSpaceOnUse">
          <stop offset="0%" stopColor="#FFF5B8" />
          <stop offset="28%" stopColor="#F7CA4E" />
          <stop offset="62%" stopColor="#D49613" />
          <stop offset="86%" stopColor="#8E5D05" />
          <stop offset="100%" stopColor="#C98E1B" />
        </linearGradient>

        <linearGradient id={goldRim} x1="0" y1="0" x2="1" y2="1">
          <stop offset="0%" stopColor="#FFF6C4" />
          <stop offset="50%" stopColor="#DC9E1B" />
          <stop offset="100%" stopColor="#7A4E04" />
        </linearGradient>

        {/* Deep Glass Visor Concave Gradient */}
        <radialGradient id={visor3D} cx="48%" cy="62%" r="62%">
          <stop offset="0%" stopColor="#352B20" />
          <stop offset="65%" stopColor="#191410" />
          <stop offset="100%" stopColor="#0C0A08" />
        </radialGradient>

        {/* Glossy Glass Visor Reflection Arc */}
        <linearGradient id={glassSheen} x1="34" y1="39" x2="66" y2="62" gradientUnits="userSpaceOnUse">
          <stop offset="0%" stopColor="#FFFFFF" stopOpacity="0.28" />
          <stop offset="55%" stopColor="#FFFFFF" stopOpacity="0.06" />
          <stop offset="100%" stopColor="#FFFFFF" stopOpacity="0" />
        </linearGradient>

        {/* Top Ceramic Specular Cap */}
        <linearGradient id={specCap} x1="56" y1="16" x2="56" y2="38" gradientUnits="userSpaceOnUse">
          <stop offset="0%" stopColor="#FFFFFF" stopOpacity="0.85" />
          <stop offset="100%" stopColor="#FFFFFF" stopOpacity="0" />
        </linearGradient>

        {/* Soft Eye & Core Glow */}
        <radialGradient id={eyeGlow} cx="50%" cy="45%" r="55%">
          <stop offset="0%" stopColor="#FFFBE0" />
          <stop offset="48%" stopColor="#FFD257" />
          <stop offset="100%" stopColor="#E09412" />
        </radialGradient>

        <radialGradient id={heartGlow} cx="50%" cy="42%" r="58%">
          <stop offset="0%" stopColor="#FFFCE6" />
          <stop offset="58%" stopColor="#F8C23C" />
          <stop offset="100%" stopColor="#C88109" />
        </radialGradient>

        {/* Elevated 3D Shadow Filter */}
        <filter id={dropShadow} x="-15%" y="-15%" width="135%" height="135%">
          <feDropShadow dx="0" dy="3" stdDeviation="2.5" floodColor="#090704" floodOpacity="0.35" />
        </filter>
      </defs>

      {/* Ambient Ground Shadow */}
      <ellipse cx="58" cy="121" rx="28" ry="4" fill="#090704" fillOpacity="0.25" />

      {/* Left 3D Antenna & Gold Sphere */}
      <path d="M18.5 52V27" stroke={`url(#${gold3D})`} strokeWidth="4" strokeLinecap="round" />
      <circle cx="18.5" cy="24" r="5" fill={`url(#${gold3D})`} stroke="#7A4E04" strokeWidth="1.2" />
      <circle cx="16.8" cy="22.3" r="1.6" fill="#FFFDF0" fillOpacity="0.85" />

      {/* Neck Cylinder + Chamfered Gold Collar */}
      <rect x="46" y="79" width="24" height="13" rx="6" fill="#2F2923" />
      <path d="M47 84.5H69" stroke="#6E6357" strokeWidth="2" />
      <path d="M36 88C44 95 72 95 80 88L84 95C73 102 43 102 32 95Z" fill={`url(#${gold3D})`} />

      {/* 3D Ceramic Shoulder Bust */}
      <path
        d="M27 104C27 94 37 89 58 89C79 89 89 94 89 104L86 115C84 119 72 121 58 121C44 121 32 119 30 115Z"
        fill={`url(#${body3D})`}
        stroke="#B8AC96"
        strokeWidth="1.6"
        filter={`url(#${dropShadow})`}
      />
      {/* Gold Flank Shoulder Trim */}
      <path d="M29 108L43 120C36 119.5 31 117 29.5 113Z" fill={`url(#${gold3D})`} />
      <path d="M87 108L73 120C80 119.5 85 117 86.5 113Z" fill={`url(#${gold3D})`} />

      {/* Glowing 3D Heart Core Medallion */}
      <circle cx="58" cy="105.5" r="11" fill={`url(#${gold3D})`} stroke="#7A4E04" strokeWidth="1.4" />
      <circle cx="58" cy="105.5" r="8" fill={`url(#${heartGlow})`} />
      <path
        d="M58 110.8C58 110.8 52 107.1 52 103.3C52 101.4 53.5 100 55.3 100C56.4 100 57.4 100.6 58 101.5C58.6 100.6 59.6 100 60.7 100C62.5 100 64 101.4 64 103.3C64 107.1 58 110.8 58 110.8Z"
        fill="#FFFFFF"
      />

      {/* 3D Headset Earcups */}
      <rect x="13" y="47" width="13" height="26" rx="6.5" fill={`url(#${gold3D})`} stroke="#7A4E04" strokeWidth="1.4" />
      <rect x="90" y="47" width="13" height="26" rx="6.5" fill={`url(#${gold3D})`} stroke="#7A4E04" strokeWidth="1.4" />
      <rect x="15.5" y="51" width="3.5" height="11" rx="1.75" fill="#FFF7C7" fillOpacity="0.6" />

      {/* 3D Ceramic Robot Head */}
      <path
        d="M21 55C21 26.5 37.5 16 58 16C78.5 16 95 26.5 95 55C95 73 80 83 58 83C36 83 21 73 21 55Z"
        fill={`url(#${pearl3D})`}
        stroke="#C5B8A0"
        strokeWidth="1.8"
        filter={`url(#${dropShadow})`}
      />

      {/* Glossy Ceramic Top Specular Highlight */}
      <ellipse cx="53" cy="25" rx="22" ry="7.5" fill={`url(#${specCap})`} />

      {/* Bold Forehead 3D Gold Cross */}
      <path
        d="M54 21H62V26H67V34H62V39H54V34H49V26H54V21Z"
        fill={`url(#${gold3D})`}
        stroke="#855605"
        strokeWidth="1.2"
        strokeLinejoin="round"
      />

      {/* Concave Dark Glass Visor */}
      <path
        d="M29.5 56C29.5 42.5 40 39 58 39C76 39 86.5 42.5 86.5 56C86.5 69.5 76 76.5 58 76.5C40 76.5 29.5 69.5 29.5 56Z"
        fill={`url(#${visor3D})`}
        stroke="#D8C9AD"
        strokeWidth="2.4"
      />

      {/* Curved Glass Reflection Glaze */}
      <path
        d="M32.5 51.5C33.5 43.2 42 41 58 41C68.5 41 75 42.2 79 44.5C68 48.5 46 49.5 32.5 55Z"
        fill={`url(#${glassSheen})`}
      />

      {/* Soft Eye Ambient Bloom */}
      <circle cx="44.5" cy="54" r="9.5" fill="#FFD257" fillOpacity="0.18" />
      <circle cx="71.5" cy="54" r="9.5" fill="#FFD257" fillOpacity="0.18" />

      {/* 3D Luminous Friendly Eyes */}
      <rect x="38" y="48.5" width="13" height="11" rx="5.5" fill={`url(#${eyeGlow})`} />
      <rect x="65" y="48.5" width="13" height="11" rx="5.5" fill={`url(#${eyeGlow})`} />

      {/* Luminous Warm Golden Smile */}
      <path
        d="M49 64.5C52.5 69 63.5 69 67 64.5"
        stroke={`url(#${eyeGlow})`}
        strokeWidth="3.6"
        strokeLinecap="round"
      />

      {/* 3D Boom Microphone Arm */}
      <path d="M96.5 69C94.5 79 86 84 74 84.5" stroke={`url(#${gold3D})`} strokeWidth="3.4" strokeLinecap="round" />
      <rect x="67" y="81.5" width="10" height="6" rx="3" fill={`url(#${gold3D})`} stroke="#7A4E04" strokeWidth="1.2" />

      {/* Floating 3D Speech Bubble with Embossed Medical Cross & Bold ECG */}
      <g filter={`url(#${dropShadow})`}>
        <path
          d="M84 7H115C119.4 7 123 10.6 123 15V37C123 41.4 119.4 45 115 45H90.5L80.5 52.5L83 44C79 42.8 76 39.8 76 37V15C76 10.6 79.6 7 84 7Z"
          fill={`url(#${pearl3D})`}
          stroke={`url(#${goldRim})`}
          strokeWidth="3.4"
          strokeLinejoin="round"
        />
        <path
          d="M95 14.5H104V21.5H111V30.5H104V37.5H95V30.5H88V21.5H95V14.5Z"
          fill={`url(#${gold3D})`}
          stroke="#855605"
          strokeWidth="1.2"
          strokeLinejoin="round"
        />
        <path
          d="M90.5 26H95.2L97.5 20.8L100 31.2L102.5 23.8L104.2 26H108.5"
          stroke="#FFFFFF"
          strokeWidth="2.4"
          strokeLinecap="round"
          strokeLinejoin="round"
        />
      </g>
    </svg>
  );
}
