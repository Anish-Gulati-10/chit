import Image, { type StaticImageData } from 'next/image';
import historyShot from '@/public/history.png';
import laterShot from '@/public/later.png';
import todayShot from '@/public/today.png';

const features: [string, string, string, StaticImageData, string][] = [
  ['blue', 'Write it in seconds', 'Type, press Return, done. Click any task to change it and drag to put the important one on top.', todayShot, 'Today’s tasks on the sticky note'],
  ['dark', 'Save it for later', 'Pick a day in the next week, or the weekend. The task stays out of sight until then.', laterShot, 'Tasks waiting for the weekend and a chosen day'],
  ['green', 'See what you did', 'Unticked tasks carry over. History shows everything you finished in the last 7 days.', historyShot, 'Ticked tasks from the last 7 days'],
];

export default function Features() {
  return (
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
  );
}
