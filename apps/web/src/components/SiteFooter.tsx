import { DOWNLOAD_URL, REPOSITORY_URL } from "@/lib/links";

const COLUMNS = [
  {
    title: "Revera",
    links: [
      { label: "Download", href: DOWNLOAD_URL },
      { label: "Changelog", href: "/changelog" },
      { label: "How to install", href: "#install" },
    ],
  },
  {
    title: "Open source",
    links: [
      { label: "Source on GitHub", href: REPOSITORY_URL },
      { label: "Report a problem", href: `${REPOSITORY_URL}/issues` },
      { label: "GPL-3.0 license", href: `${REPOSITORY_URL}/blob/main/LICENSE` },
    ],
  },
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
        <p className="footer-pitch">
          Made for the notch on your Mac.
          <span>Free, open source, and yours to change.</span>
        </p>
        <nav className="footer-links" aria-label="Footer">
          {COLUMNS.map(({ title, links }) => (
            <div key={title}>
              <h2>{title}</h2>
              <ul>
                {links.map(({ label, href }) => (
                  <li key={label}>
                    <a href={href}>{label}</a>
                  </li>
                ))}
              </ul>
            </div>
          ))}
        </nav>
      </div>
      <div className="footer-bottom">
        <span>© 2026 samarth3301</span>
        <span>macOS 15 or later</span>
      </div>
      <p className="footer-mark" aria-hidden="true">
        Revera
      </p>
    </footer>
  );
}
