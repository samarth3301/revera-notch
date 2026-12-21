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
        <i />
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
