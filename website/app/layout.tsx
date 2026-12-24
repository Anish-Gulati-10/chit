import type { Metadata } from 'next';
import { Inter } from 'next/font/google';
import './globals.css';

const inter = Inter({ subsets: ['latin'] });

export const metadata: Metadata = {
  title: 'Chit: a sticky note for your Mac desktop',
  description: 'Jot down the small things of the day on a handwritten sticky note that lives on your Mac desktop. Free and open source.',
  icons: { icon: '/icon.png' },
};

export default function Layout({ children }: { children: React.ReactNode }) {
  return (
    <html lang="en" data-scroll-behavior="smooth">
      <body className={inter.className}>{children}</body>
    </html>
  );
}
