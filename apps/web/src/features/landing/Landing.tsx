import Image from "next/image";
import type { CSSProperties } from "react";
import { CopyButton } from "@/components/CopyButton";
import { FeaturePreview } from "@/features/showcase/FeaturePreview";
import { STORY_FEATURES } from "@/features/story/story-features";
import { DOWNLOAD_URL, REPOSITORY_URL } from "@/lib/links";
import { BeforeAfter } from "./BeforeAfter";
import { EdgeToy } from "./EdgeToy";
import { HeroDemo } from "./HeroDemo";

const QUARANTINE_FIX =
  "xattr -dr com.apple.quarantine /Applications/Revera.app";

const STICKERS: Record<string, { color: string; tilt: string }> = {
  music: { color: "#FFD84D", tilt: "-0.6deg" },
  calendar: { color: "#8CCBFF", tilt: "0.8deg" },
  shelf: { color: "#7BE0A6", tilt: "-1deg" },
  timer: { color: "#FF9F43", tilt: "0.6deg" },
  battery: { color: "#FFFFFF", tilt: "-0.8deg" },
  mirror: { color: "#C7B2FF", tilt: "1deg" },
};

const HEADLINE = ["Stop", "ignoring", "your", "notch."];

const STEPS = [
  {
    title: "Download it",
    body: "Open Revera.dmg and drag Revera into Applications.",
  },
  {
    title: "Say yes once",
    body: "macOS is cautious with new apps. In System Settings, Privacy & Security, click Open Anyway.",
  },
  {
    title: "Poke the notch",
    body: "Hover it. That's the whole tutorial.",
  },
];

const CHAT = [
  [
    "Wait, is this actually free?",
    "Yep. Open source, GPL v3. No trial, no subscription, no catch.",
  ],
  [
    "Do you collect anything about me?",
    "Nothing. No account, no analytics, no servers. I live on your Mac and stay there.",
  ],
  [
    "My Mac doesn't have a notch.",
    "I'll draw one for you at the top of the screen. Pick which displays in settings.",
  ],
  [
    "Will you drain my battery?",
    "I nap when nothing's moving, so I cost basically nothing while you work.",
  ],
  [
    "macOS says you can't be opened.",
    "I'm not notarized with a paid Apple account yet. Approve me once in Privacy & Security and we're good.",
  ],
];

export function LandingHero() {
  return (
    <header className="pl-hero">
      <Image
        className="pl-logo"
        src="/logo.png"
        alt="Revera"
        width={72}
        height={72}
      />
      <h1 aria-label="Stop ignoring your notch.">
        {HEADLINE.map((word, index) => (
          <span
            key={word}
            aria-hidden="true"
            style={{ "--i": index } as CSSProperties}
          >
            {word}
          </span>
        ))}
      </h1>
      <p className="pl-lede">
        Revera turns the black bar on your MacBook into your music, your next
        meeting, your timer and your files. Free, and installed in a minute.
      </p>
      <div className="pl-actions">
        <a className="pl-btn" href={DOWNLOAD_URL} download>
          Download free for Mac
        </a>
        <a className="pl-btn alt" href="#demo">
          See it in action
        </a>
      </div>
      <p className="pl-fine">
        Free for macOS 15 and later, Apple silicon and Intel.
      </p>
      <HeroDemo />
    </header>
  );
}

export function Stickers() {
  return (
    <section
      className="pl-section"
      id="features"
      aria-labelledby="stickers-title"
    >
      <h2 id="stickers-title" className="pl-title">
        Six tricks, one little bar.
      </h2>
      <div className="pl-stickers">
        {STORY_FEATURES.filter((f) => f.id in STICKERS).map((feature) => {
          const { color, tilt } = STICKERS[feature.id];
          return (
            <article
              key={feature.id}
              className="pl-sticker"
              data-reveal
              data-feature={feature.id}
              style={{ "--bg": color, "--tilt": tilt } as CSSProperties}
            >
              <h3>{feature.title}</h3>
              <p>{feature.detail}</p>
              <FeaturePreview feature={feature} />
            </article>
          );
        })}
      </div>
    </section>
  );
}

export function EdgeSection() {
  return (
    <section className="pl-section pl-edge" aria-labelledby="edge-title">
      <div className="pl-edge-copy">
        <h2 id="edge-title" className="pl-title">
          Even closed, it&apos;s keeping score.
        </h2>
        <p>
          A thin line along the bottom of the notch fills up as your song plays,
          your timer runs or your battery charges. Try it.
        </p>
      </div>
      <EdgeToy />
    </section>
  );
}

export function Install() {
  return (
    <section
      className="pl-section"
      id="install"
      aria-labelledby="install-title"
    >
      <h2 id="install-title" className="pl-title">
        Up and running in a minute.
      </h2>
      <ol className="pl-steps">
        {STEPS.map(({ title, body }) => (
          <li key={title} data-reveal>
            <b>{title}</b>
            <span>{body}</span>
          </li>
        ))}
      </ol>
      <div className="pl-install-cta">
        <a className="pl-btn big" href={DOWNLOAD_URL} download>
          Download Revera.dmg
        </a>
        <details>
          <summary>macOS says it&apos;s damaged?</summary>
          <div className="pl-cmd">
            <code>{QUARANTINE_FIX}</code>
            <CopyButton text={QUARANTINE_FIX} />
          </div>
        </details>
      </div>
    </section>
  );
}

export function Chat() {
  return (
    <section className="pl-section" aria-labelledby="chat-title">
      <h2 id="chat-title" className="pl-title">
        You asked. The notch answered.
      </h2>
      <div className="pl-chat">
        {CHAT.map(([q, a]) => (
          <div key={q} className="pl-chat-pair" data-reveal>
            <p className="pl-bubble you">{q}</p>
            <p className="pl-bubble reply">{a}</p>
          </div>
        ))}
        <p className="pl-chat-more">
          Got another one?{" "}
          <a href={`${REPOSITORY_URL}/issues`}>Ask on GitHub</a>.
        </p>
      </div>
    </section>
  );
}

export function Compare() {
  return (
    <section className="pl-section" id="demo" aria-labelledby="compare-title">
      <h2 id="compare-title" className="pl-title">
        Same Mac. Way more useful.
      </h2>
      <BeforeAfter />
    </section>
  );
}

export function FinalCta() {
  return (
    <section className="pl-section" aria-labelledby="final-title">
      <div className="pl-final">
        <Image src="/logo.png" alt="" width={120} height={120} />
        <h2 id="final-title">Your notch is waiting.</h2>
        <p>Free forever. No account. Nothing leaves your Mac.</p>
        <a className="pl-btn big" href={DOWNLOAD_URL} download>
          Download Revera
        </a>
        <ul>
          <li>macOS 15 or later</li>
          <li>Apple silicon and Intel</li>
          <li>Open source, GPL v3</li>
        </ul>
      </div>
    </section>
  );
}
