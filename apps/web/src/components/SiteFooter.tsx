import Image from "next/image";
import { DOWNLOAD_URL, REPOSITORY_URL } from "@/lib/links";
import { FooterMark } from "./FooterMark";

const LINKS = [
  { label: "Download", href: DOWNLOAD_URL },
  { label: "Changelog", href: "/changelog" },
  { label: "Source", href: REPOSITORY_URL },
  { label: "Privacy", href: "/privacy" },
  { label: "Terms", href: "/terms" },
  { label: "License", href: `${REPOSITORY_URL}/blob/main/LICENSE` },
];

export function SiteFooter() {
  return (
    <footer className="site-footer">
      <a className="footer-notch" href="#top" aria-label="Back to top">
        <i />
        <i />
        <i />
        <i />
      </a>
      <div className="footer-top">
        <Image
          className="footer-logo"
          src="/logo.png"
          alt="Revera"
          width={64}
          height={64}
        />
        <p className="footer-pitch">
          Made for the notch on your Mac.
          <span>Free, open source, and yours to change.</span>
        </p>
        <nav className="footer-nav" aria-label="Footer">
          {LINKS.map(({ label, href }) => (
            <a key={label} href={href}>
              {label}
            </a>
          ))}
        </nav>
      </div>
      <div className="footer-bottom">
        <span>© 2026 samarth3301</span>
        <span>macOS 15 or later</span>
      </div>
      <FooterMark />
    </footer>
  );
}
