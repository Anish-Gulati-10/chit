const repo = 'https://github.com/Anish-Gulati-10/chit';
const download = `${repo}/releases/latest`;

const features = [
  ['blue', 'Write it in seconds', 'Type, press Return, done. Click any task to change it and drag to put the important one on top.', '/today.png', 'Today’s tasks on the sticky note'],
  ['dark', 'Save it for later', 'Pick a day in the next week, or the weekend. The task stays out of sight until then.', '/later.png', 'Tasks waiting for the weekend and a chosen day'],
  ['green', 'See what you did', 'Unticked tasks carry over. History shows everything you finished in the last 7 days.', '/history.png', 'Ticked tasks from the last 7 days'],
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
        <a className="brand" href="#top"><img src="/icon.png" alt="" width="28" height="28" />Chit</a>
        <div className="links">
          <a href="#features">Features</a>
          <a href="#install">Install</a>
          <a href="#faq">FAQ</a>
          <a href={repo}>GitHub</a>
        </div>
        <a className="button dark small" href={download}>Download</a>
      </nav>

      <header className="hero" id="top">
        <p className="badge">★ Free for macOS</p>
        <h1>The small things,<br />right on your desktop.</h1>
        <p className="lead">Call mom. Pick up flowers. Message the channel. Chit is one handwritten sticky note for everything too small for a task manager.</p>
        <div className="actions">
          <a className="button dark" href={download}>Download for Mac</a>
          <a className="button light" href={repo}>View source</a>
        </div>
        <div className="stage">
          <img className="side left" src="/history.png" alt="" />
          <img className="main" src="/today.png" alt="The Chit sticky note with today’s tasks" />
          <img className="side right" src="/later.png" alt="" />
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
              <img src={src} alt={alt} />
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
        <span className="brand"><img src="/icon.png" alt="" width="22" height="22" />Chit</span>
        <span><a href={repo}>GitHub</a> · <a href={`${repo}/blob/main/LICENSE`}>MIT license</a></span>
      </footer>
    </div>
  );
}
