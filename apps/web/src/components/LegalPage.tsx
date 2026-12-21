import type { ReactNode } from "react";
import { SiteFooter } from "./SiteFooter";
import { SiteHeader } from "./SiteHeader";
import "@/styles/legal.css";

export type LegalSection = { id: string; title: string; body: ReactNode };

export function LegalPage({
  path,
  eyebrow,
  title,
  updated,
  lede,
  sections,
}: {
  path: string;
  eyebrow: string;
  title: string;
  updated: string;
  lede: string;
  sections: LegalSection[];
}) {
  return (
    <>
      <SiteHeader current={path} />
      <main className="legal">
        <section className="legal-hero">
          <span className="eyebrow">{eyebrow}</span>
          <h1>{title}</h1>
          <p className="lede">{lede}</p>
          <p className="legal-updated">Last updated {updated}</p>
        </section>

        <div className="legal-body">
          <nav className="legal-toc" aria-label="On this page">
            <span>On this page</span>
            <ol>
              {sections.map(({ id, title }) => (
                <li key={id}>
                  <a href={`#${id}`}>{title}</a>
                </li>
              ))}
            </ol>
          </nav>

          <article className="legal-content">
            {sections.map(({ id, title, body }, index) => (
              <section key={id} id={id}>
                <h2>
                  <span>{String(index + 1).padStart(2, "0")}</span>
                  {title}
                </h2>
                {body}
              </section>
            ))}
          </article>
        </div>
      </main>
      <SiteFooter />
    </>
  );
}
