import Link from 'next/link';
import Image from 'next/image';
import { download, repo } from '@/lib/links';
import historyShot from '@/public/history.png';
import laterShot from '@/public/later.png';
import todayShot from '@/public/today.png';

export default function Hero() {
  return (
    <header className="hero" id="top">
      <h1>The small things,<br />right on your desktop.</h1>
      <p className="lead">Call mom. Pick up flowers. Message the channel. Chit is one handwritten sticky note for everything too small for a task manager.</p>
      <div className="actions">
        <Link className="button dark" href={download}>Download for Mac</Link>
        <Link className="button light" href={repo}>View source</Link>
      </div>
      <div className="stage">
        <Image className="side left" src={historyShot} alt="" priority />
        <Image className="main" src={todayShot} alt="The Chit sticky note with today’s tasks" priority />
        <Image className="side right" src={laterShot} alt="" priority />
      </div>
    </header>
  );
}
