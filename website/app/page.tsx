import Chips from '@/components/Chips';
import Faq from '@/components/Faq';
import Features from '@/components/Features';
import Footer from '@/components/Footer';
import Hero from '@/components/Hero';
import Install from '@/components/Install';
import Navbar from '@/components/Navbar';

export default function Home() {
  return (
    <div className="sheet">
      <Navbar />
      <Hero />
      <Chips />
      <Features />
      <Install />
      <Faq />
      <Footer />
    </div>
  );
}
