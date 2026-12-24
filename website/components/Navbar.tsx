import Image from 'next/image';
import GitHubIcon from './GitHubIcon';
import { download, repo } from '@/lib/links';
import icon from '@/public/icon.png';

export default function Navbar() {
  return (
    <nav>
      <a className="brand" href="#top"><Image src={icon} alt="" width={28} height={28} />Chit</a>
      <div className="links">
        <a href="#features">Features</a>
        <a href="#install">Install</a>
        <a href="#faq">FAQ</a>
      </div>
      <div className="end">
        <a className="github" href={repo} aria-label="Chit on GitHub" title="GitHub">
          <GitHubIcon />
        </a>
        <a className="button dark small" href={download}>Download</a>
      </div>
    </nav>
  );
}
