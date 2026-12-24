const faq = [
  ['Is it free?', 'Yes. Chit is free and open source under the MIT license.'],
  ['Why does macOS block it the first time?', 'The app is not notarized by Apple. Open System Settings → Privacy & Security and click “Open Anyway”.'],
  ['Where are my tasks stored?', 'Only on your Mac, in ~/Library/Application Support/StickyTodo/tasks.json.'],
  ['Will it remind me with a notification?', 'No. A task saved for a day simply appears on the note that day.'],
  ['Which Macs does it run on?', 'macOS 15 or later, on Apple silicon and Intel.'],
];

export default function Faq() {
  return (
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
  );
}
