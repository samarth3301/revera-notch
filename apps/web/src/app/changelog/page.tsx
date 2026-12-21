import type { Metadata } from "next";
import { SiteFooter } from "@/components/SiteFooter";
import { DOWNLOAD_URL } from "@/lib/links";
import { type Release, Timeline } from "./Timeline";
import "@/styles/changelog.css";

export const metadata: Metadata = {
  title: "Changelog — Revera",
  description:
    "What's new, improved and fixed in Revera, the notch app for macOS.",
};

const RELEASES: Release[] = [
  {
    version: "v0.3.0",
    date: "December 21, 2026",
    title: "Pinned to the notch, a glass icon, a real installer",
    summary:
      "The notch now stays exactly where the hardware notch is, a fresh Liquid-Glass icon, and a proper drag-to-Applications installer.",
    changes: [
      {
        kind: "fixed",
        items: [
          "The notch no longer slides into view during a three-finger Space swipe, Mission Control or App Exposé. It is parked in its own Space and stays welded under the physical notch.",
        ],
      },
      {
        kind: "new",
        items: [
          "A Liquid-Glass app icon built around the notch itself.",
          "The download is now a styled Revera.dmg with a branded background and a drag-to-Applications layout.",
        ],
      },
    ],
  },
  {
    version: "v0.2.0",
    date: "December 18, 2026",
    title: "The website",
    summary:
      "A scroll-driven page where the notch takes over the screen, a live settings editor, and a one-click download.",
    changes: [
      {
        kind: "new",
        items: [
          "A scroll tour that walks a Mac desktop from dawn to night.",
          "A live settings.json editor that updates the demo notch as you type.",
          "A universal Revera.dmg that runs on Apple silicon and Intel Macs.",
        ],
      },
      {
        kind: "improved",
        items: [
          "The notch's frame loop sleeps when nothing is moving.",
          "The font is subsetted and the favicon shrunk for a faster first load.",
        ],
      },
    ],
  },
  {
    version: "v0.1.0",
    date: "December 2026",
    title: "First notch",
    summary:
      "Music, meetings, files and timers in your MacBook's notch, with a bottom edge you can read at a glance.",
    changes: [
      {
        kind: "new",
        items: [
          "Now Playing with artwork tint and a scrubbable edge gauge.",
          "A countdown timer that lives in the closed notch.",
          "A drop shelf for files you drag onto the notch.",
          "A HUD for volume and brightness, and a calendar peek.",
          "One JSON file of settings, applied the moment you save it.",
        ],
      },
    ],
  },
];

export default function Changelog() {
  return (
    <>
      <header className="changelog-nav">
        <a className="wordmark" href="/">
          <i />
          Revera
        </a>
        <a className="button" href={DOWNLOAD_URL} download>
          Download
        </a>
      </header>

      <main className="changelog">
        <section className="changelog-hero">
          <span className="eyebrow">Updates</span>
          <h1>Changelog</h1>
          <p className="lede">
            See what&apos;s new, improved and fixed in Revera.
          </p>
        </section>

        <Timeline releases={RELEASES} />
      </main>

      <SiteFooter />
    </>
  );
}
