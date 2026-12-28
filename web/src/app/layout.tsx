import type { Metadata, Viewport } from 'next';
import { Inter, Poppins } from 'next/font/google';
import './globals.css';
import { AuthProvider } from '@/context/AuthContext';
import { ThemeProvider } from '@/context/ThemeContext';
import MotionProvider from '@/components/MotionProvider';
import ChatbotWidget from '@/components/ChatbotWidget';
import { THEME_INIT_SCRIPT } from '@/lib/theme';

const inter = Inter({
  subsets: ['latin'],
  variable: '--font-inter',
});

const poppins = Poppins({
  weight: ['400', '500', '600', '700', '800'],
  subsets: ['latin'],
  variable: '--font-poppins',
});

export const metadata: Metadata = {
  title: 'MedAidConnect | Emergency Healthcare Crowdfunding',
  description: 'Zero-Misuse medical emergency crowdfunding with direct hospital escrow and blockchain auditing.',
};

export const viewport: Viewport = {
  width: 'device-width',
  initialScale: 1,
  viewportFit: 'cover',
  themeColor: [
    { media: '(prefers-color-scheme: dark)', color: '#0b0d11' },
    { media: '(prefers-color-scheme: light)', color: '#fafafa' },
  ],
};

export default function RootLayout({
  children,
}: {
  children: React.ReactNode;
}) {
  return (
    <html
      lang="en"
      suppressHydrationWarning
      className={`dark ${inter.variable} ${poppins.variable} scroll-smooth bg-[#FAFAFA] dark:bg-[#0B0D11]`}
    >
      <head>
        <script dangerouslySetInnerHTML={{ __html: THEME_INIT_SCRIPT }} />
        <script src="https://checkout.razorpay.com/v1/checkout.js" async />
      </head>
      <body className="font-sans antialiased min-h-dvh flex flex-col bg-[#FAFAFA] dark:bg-[#0B0D11] text-[#18181b] dark:text-[#F4F4F5] overflow-x-clip">
        <ThemeProvider>
          <MotionProvider>
            <AuthProvider>
              {children}
              <ChatbotWidget />
            </AuthProvider>
          </MotionProvider>
        </ThemeProvider>
      </body>
    </html>
  );
}
