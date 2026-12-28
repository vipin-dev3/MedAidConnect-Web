import Navbar from '@/components/Navbar';
import Hero from '@/components/Hero';
import EmergencyFeed from '@/components/EmergencyFeed';
import PoolSection from '@/components/PoolSection';
import BlockchainLedger from '@/components/BlockchainLedger';
import Footer from '@/components/Footer';

export default function Home() {
  return (
    <div className="min-h-dvh flex flex-col bg-[#FAFAFA] dark:bg-[#0B0D11] transition-colors overflow-x-clip">
      <Navbar />
      <main className="flex-1">
        <Hero />
        <PoolSection />
        <EmergencyFeed />
        <BlockchainLedger />
      </main>
      <Footer />
    </div>
  );
}
