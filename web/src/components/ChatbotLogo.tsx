import React from 'react';
import Image from 'next/image';

interface ChatbotLogoProps {
  size?: number;
  className?: string;
}

/**
 * High-resolution 3D rendered MedAid Medical Assistant emblem with clean
 * alpha transparency for both light and dark surfaces.
 */
export default function ChatbotLogo({ size = 48, className = '' }: ChatbotLogoProps) {
  return (
    <Image
      src="/medaid-assistant-logo.png"
      alt=""
      aria-hidden="true"
      width={size}
      height={size}
      sizes={`${size}px`}
      priority
      className={`object-contain select-none pointer-events-none ${className}`}
      style={{ width: size, height: size }}
    />
  );
}
