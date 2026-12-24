import Image, { type StaticImageData } from 'next/image';
import historyShot from '@/public/history.png';
import icon from '@/public/icon.png';
import laterShot from '@/public/later.png';
import todayShot from '@/public/today.png';

const repo = 'https://github.com/Anish-Gulati-10/chit';
const download = `${repo}/releases/latest`;

const features: [string, string, string, StaticImageData, string][] = [
  ['blue', 'Write it in seconds', 'Type, press Return, done. Click any task to change it and drag to put the important one on top.', todayShot, 'Today’s tasks on the sticky note'],
  ['dark', 'Save it for later', 'Pick a day in the next week, or the weekend. The task stays out of sight until then.', laterShot, 'Tasks waiting for the weekend and a chosen day'],
  ['green', 'See what you did', 'Unticked tasks carry over. History shows everything you finished in the last 7 days.', historyShot, 'Ticked tasks from the last 7 days'],
];

const more = ['Lives on your desktop', 'Pin above other apps', 'Handwritten feel', 'No account', 'Data stays on your Mac', 'Open source (MIT)'];

const faq = [
  ['Is it free?', 'Yes. Chit is free and open source under the MIT license.'],
  ['Why does macOS block it the first time?', 'The app is not notarized by Apple. Open System Settings → Privacy & Security and click “Open Anyway”.'],
  ['Where are my tasks stored?', 'Only on your Mac, in ~/Library/Application Support/StickyTodo/tasks.json.'],
  ['Will it remind me with a notification?', 'No. A task saved for a day simply appears on the note that day.'],
  ['Which Macs does it run on?', 'macOS 15 or later, on Apple silicon and Intel.'],
];

export default function Home() {
  return (
    <div className="sheet">
      <nav>
        <a className="brand" href="#top"><Image src={icon} alt="" width={28} height={28} />Chit</a>
        <div className="links">
          <a href="#features">Features</a>
          <a href="#install">Install</a>
          <a href="#faq">FAQ</a>
        </div>
        <div className="end">
          <a className="github" href={repo} aria-label="Chit on GitHub" title="GitHub">
            <svg width="22" height="22" viewBox="0 0 16 16" fill="currentColor" aria-hidden="true">
              <path d="M8 0C3.58 0 0 3.58 0 8c0 3.54 2.29 6.53 5.47 7.59.4.07.55-.17.55-.38 0-.19-.01-.82-.01-1.49-2.01.37-2.53-.49-2.69-.94-.09-.23-.48-.94-.82-1.13-.28-.15-.68-.52-.01-.53.63-.01 1.08.58 1.23.82.72 1.21 1.87.87 2.33.66.07-.52.28-.87.51-1.07-1.78-.2-3.64-.89-3.64-3.95 0-.87.31-1.59.82-2.15-.08-.2-.36-1.02.08-2.12 0 0 .67-.21 2.2.82a7.4 7.4 0 0 1 4 0c1.53-1.04 2.2-.82 2.2-.82.44 1.1.16 1.92.08 2.12.51.56.82 1.27.82 2.15 0 3.07-1.87 3.75-3.65 3.95.29.25.54.73.54 1.48 0 1.07-.01 1.93-.01 2.2 0 .21.15.46.55.38A8.01 8.01 0 0 0 16 8c0-4.42-3.58-8-8-8z" />
            </svg>
          </a>
          <a className="button dark small" href={download}>Download</a>
        </div>
      </nav>

      <header className="hero" id="top">
        <h1>The small things,<br />right on your desktop.</h1>
        <p className="lead">Call mom. Pick up flowers. Message the channel. Chit is one handwritten sticky note for everything too small for a task manager.</p>
        <div className="actions">
          <a className="button dark" href={download}>Download for Mac</a>
          <a className="button light" href={repo}>View source</a>
        </div>
        <div className="stage">
          <Image className="side left" src={historyShot} alt="" priority />
          <Image className="main" src={todayShot} alt="The Chit sticky note with today’s tasks" priority />
          <Image className="side right" src={laterShot} alt="" priority />
        </div>
      </header>

      <ul className="chips">{more.map((m) => <li key={m}>{m}</li>)}</ul>

      <section id="features">
        <div className="heading">
          <h2>Everything a note needs, <span>and nothing else.</span></h2>
          <p>No projects, tags or notifications. Just today’s list, what can wait, and what you got done.</p>
        </div>
        <div className="cards">
          {features.map(([tone, title, text, src, alt]) => (
            <article className={tone} key={title}>
              <h3>{title}</h3>
              <p>{text}</p>
              <Image src={src} alt={alt} />
            </article>
          ))}
        </div>
      </section>

      <section className="panel" id="install">
        <h2>On your desktop <span>in three steps.</span></h2>
        <ol>
          <li><b>Download</b> the zip from the latest release and unzip it.</li>
          <li><b>Move</b> Chit.app to Applications and open it.</li>
          <li><b>Allow</b> it once: System Settings → Privacy &amp; Security → Open Anyway.</li>
        </ol>
        <a className="button dark" href={download}>Download for Mac</a>
      </section>

      <section id="faq" className="faq">
        <h2>Common questions, <span>quick answers.</span></h2>
        <div>
          {faq.map(([q, a]) => (
            <details key={q}>
              <summary>{q}</summary>
              <p>{a}</p>
            </details>
          ))}
        </div>
      </section>

      <footer>
        <span className="brand"><Image src={icon} alt="" width={22} height={22} />Chit</span>
        <span><a href={repo}>GitHub</a> · <a href={`${repo}/blob/main/LICENSE`}>MIT license</a></span>
      </footer>
    </div>
  );
}
