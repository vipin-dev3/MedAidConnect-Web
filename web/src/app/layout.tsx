import type { Metadata, Viewport } from 'next';
import { Inter, Poppins } from 'next/font/google';
import './globals.css';
import { AuthProvider } from '@/context/AuthContext';
import MotionProvider from '@/components/MotionProvider';
import ChatbotWidget from '@/components/ChatbotWidget';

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
  themeColor: '#fafafa',
};

export default function RootLayout({
  children,
}: {
  children: React.ReactNode;
}) {
  return (
    <html lang="en" className={`${inter.variable} ${poppins.variable} scroll-smooth bg-[#FAFAFA]`}>
      <head>
        <script src="https://checkout.razorpay.com/v1/checkout.js" async />
      </head>
      <body className="font-sans antialiased min-h-dvh flex flex-col bg-[#FAFAFA] text-[#18181b] overflow-x-clip">
        <MotionProvider>
          <AuthProvider>
            {children}
            <ChatbotWidget />
          </AuthProvider>
        </MotionProvider>
      </body>
    </html>
  );
}
