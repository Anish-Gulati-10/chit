import Link from 'next/link';
import Image from 'next/image';
import GitHubIcon from './GitHubIcon';
import { download, repo } from '@/lib/links';
import icon from '@/public/icon.png';

export default function Navbar() {
  return (
    <nav>
      <Link className="brand" href="#top"><Image src={icon} alt="" width={28} height={28} />Chit</Link>
      <div className="links">
        <Link href="#features">Features</Link>
        <Link href="#install">Install</Link>
        <Link href="#faq">FAQ</Link>
      </div>
      <div className="end">
        <Link className="github" href={repo} aria-label="Chit on GitHub" title="GitHub">
          <GitHubIcon />
        </Link>
        <Link className="button dark small" href={download}>Download</Link>
      </div>
    </nav>
  );
}
