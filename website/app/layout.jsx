import './globals.css';

export const metadata = {
  title: 'Chit: a sticky note for your Mac desktop',
  description: 'Jot down the small things of the day on a handwritten sticky note that lives on your Mac desktop. Free and open source.',
  icons: { icon: '/icon.png' },
};

export default function Layout({ children }) {
  return (
    <html lang="en">
      <body>{children}</body>
    </html>
  );
}
