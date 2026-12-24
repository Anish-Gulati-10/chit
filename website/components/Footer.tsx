import Link from 'next/link';
import Image from 'next/image';
import { repo } from '@/lib/links';
import icon from '@/public/icon.png';

export default function Footer() {
  return (
    <footer>
      <span className="brand"><Image src={icon} alt="" width={22} height={22} />Chit</span>
      <span><Link href={repo}>GitHub</Link> · <Link href={`${repo}/blob/main/LICENSE`}>MIT license</Link></span>
    </footer>
  );
}
