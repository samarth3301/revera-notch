import { REPOSITORY_URL } from "@/lib/links";

const HIGHLIGHTS = [
  {
    stat: "0",
    unit: "bytes sent",
    title: "Private by design",
    body: "No accounts, no analytics, no servers. Everything Revera does happens on your Mac.",
  },
  {
    stat: "1",
    unit: "JSON file",
    title: "Settings you can read",
    body: "Every option lives in settings.json. Edit it in any editor and the notch updates as you save.",
  },
  {
    stat: "7",
    unit: "features",
    title: "One hover away",
    body: "Music, calendar, shelf, timer, HUD, battery and mirror, all tucked into the notch.",
  },
];

const FAQ = [
  {
    q: "Is Revera really free?",
    a: "Yes. It's open source under the GPL v3 license. There's no trial, no subscription and no paid tier.",
  },
  {
    q: "Does it work on Macs without a notch?",
    a: "Yes. Revera draws a notch-shaped panel at the top of displays without one. Choose which displays it appears on in settings.",
  },
  {
    q: "Will it slow down my Mac or drain the battery?",
    a: "No. Revera's animation loop sleeps whenever nothing is moving, so it uses almost no CPU while idle.",
  },
  {
    q: "Why does macOS say it can't be opened?",
    a: "Revera isn't notarized with a paid Apple developer account yet. Approve it once in System Settings, Privacy & Security, and it opens normally from then on.",
  },
  {
    q: "What permissions does it need?",
    a: "None to start. Calendar, camera and Accessibility are only requested when you turn on a feature that uses them.",
  },
];

export function Highlights() {
  return (
    <section className="highlights" aria-label="Why Revera">
      {HIGHLIGHTS.map(({ stat, unit, title, body }) => (
        <article key={title} className="highlight">
          <p className="highlight-stat">
            {stat}
            <span>{unit}</span>
          </p>
          <h3>{title}</h3>
          <p>{body}</p>
        </article>
      ))}
    </section>
  );
}

export function Faq() {
  return (
    <section className="faq" aria-labelledby="faq-title">
      <div className="faq-head">
        <span className="section-eyebrow">FAQ</span>
        <h2 id="faq-title">Questions, answered.</h2>
        <p>
          Something else? Ask on <a href={`${REPOSITORY_URL}/issues`}>GitHub</a>
          .
        </p>
      </div>
      <div className="faq-list">
        {FAQ.map(({ q, a }) => (
          <details key={q}>
            <summary>{q}</summary>
            <p>{a}</p>
          </details>
        ))}
      </div>
    </section>
  );
}
