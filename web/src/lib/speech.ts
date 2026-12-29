export interface SpeechRecognitionAlternativeLike {
  transcript: string;
}

export interface SpeechRecognitionResultLike {
  isFinal: boolean;
  length: number;
  [index: number]: SpeechRecognitionAlternativeLike;
}

export interface SpeechRecognitionEventLike {
  resultIndex: number;
  results: {
    length: number;
    [index: number]: SpeechRecognitionResultLike;
  };
}

export interface SpeechRecognitionErrorEventLike {
  error: string;
}

export interface SpeechRecognitionInstance {
  lang: string;
  interimResults: boolean;
  continuous: boolean;
  maxAlternatives: number;
  onresult: ((event: SpeechRecognitionEventLike) => void) | null;
  onerror: ((event: SpeechRecognitionErrorEventLike) => void) | null;
  onend: (() => void) | null;
  start: () => void;
  stop: () => void;
  abort: () => void;
}

export type SpeechRecognitionConstructor = new () => SpeechRecognitionInstance;

export function getSpeechRecognitionConstructor(): SpeechRecognitionConstructor | null {
  if (typeof window === 'undefined') return null;
  const win = window as unknown as {
    SpeechRecognition?: SpeechRecognitionConstructor;
    webkitSpeechRecognition?: SpeechRecognitionConstructor;
  };
  return win.SpeechRecognition || win.webkitSpeechRecognition || null;
}

export function isSpeechRecognitionSupported(): boolean {
  return getSpeechRecognitionConstructor() !== null;
}

export function mergeTranscript(baseText: string, spokenText: string): string {
  const base = baseText.trim();
  const spoken = spokenText.trim();
  if (!spoken) return baseText;
  if (!base) return spoken;
  return `${base} ${spoken}`;
}

export function getSpeechErrorMessage(errorCode?: string): string {
  switch (errorCode) {
    case 'not-allowed':
    case 'service-not-allowed':
      return 'Microphone permission denied. Enable mic access in your browser settings to use voice input.';
    case 'no-speech':
      return 'No speech detected. Tap the mic again and speak clearly.';
    case 'audio-capture':
      return 'No working microphone detected. Enable a mic in Windows Sound/Privacy settings, try Chrome or Edge, or type below.';
    case 'network':
      return 'Browser speech service is unavailable (Brave blocks Google speech by default). Use Chrome/Edge or type below.';
    default:
      return 'Voice input stopped unexpectedly. Please try again.';
  }
}
