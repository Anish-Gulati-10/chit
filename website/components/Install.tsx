import Link from 'next/link';
import { download } from '@/lib/links';

export default function Install() {
  return (
    <section className="panel" id="install">
      <h2>On your desktop <span>in three steps.</span></h2>
      <ol>
        <li><b>Download</b> the zip from the latest release and unzip it.</li>
        <li><b>Move</b> Chit.app to Applications and open it.</li>
        <li><b>Allow</b> it once: System Settings → Privacy &amp; Security → Open Anyway.</li>
      </ol>
      <Link className="button dark" href={download}>Download for Mac</Link>
    </section>
  );
}
