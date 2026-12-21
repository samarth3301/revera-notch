import Image from "next/image";
import { DOWNLOAD_URL } from "@/lib/links";

const NAV = [
  { label: "Changelog", href: "/changelog" },
  { label: "Privacy", href: "/privacy" },
  { label: "Terms", href: "/terms" },
];

export function SiteHeader({ current }: { current?: string }) {
  return (
    <header className="site-header">
      <a className="wordmark" href="/">
        <Image src="/logo.png" alt="" width={30} height={30} />
        Revera
      </a>
      <nav aria-label="Main">
        {NAV.map(({ label, href }) => (
          <a
            key={href}
            href={href}
            aria-current={current === href ? "page" : undefined}
          >
            {label}
          </a>
        ))}
        <a className="button" href={DOWNLOAD_URL} download>
          Download
        </a>
      </nav>
    </header>
  );
}
