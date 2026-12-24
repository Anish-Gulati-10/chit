import Image from 'next/image';
import { repo } from '@/lib/links';
import icon from '@/public/icon.png';

export default function Footer() {
  return (
    <footer>
      <span className="brand"><Image src={icon} alt="" width={22} height={22} />Chit</span>
      <span><a href={repo}>GitHub</a> · <a href={`${repo}/blob/main/LICENSE`}>MIT license</a></span>
    </footer>
  );
}
