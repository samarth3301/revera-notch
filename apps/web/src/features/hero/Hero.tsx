"use client";

import { useRef } from "react";
import { Icon, type IconName } from "@/components/Icon";
import { DOWNLOAD_URL } from "@/lib/links";
import { clamp } from "@/lib/math";
import { useScrollFrame } from "@/lib/useScrollFrame";

const CHIPS: { icon: IconName; label: string }[] = [
  { icon: "play", label: "Slow Ridge" },
  { icon: "calendar", label: "Standup in 2 min" },
  { icon: "timer", label: "24:59" },
  { icon: "shelf", label: "Invoice 204.pdf" },
  { icon: "sound", label: "62%" },
  { icon: "battery", label: "Charging" },
];

export function Hero() {
  const heroRef = useRef<HTMLElement>(null);

  useScrollFrame(() => {
    const hero = heroRef.current;
    if (!hero) return;
    const pull = clamp(scrollY / (hero.offsetHeight * 0.75), 0, 1);
    hero.style.setProperty("--pull", String(pull * pull));
    const centerX = document.documentElement.clientWidth / 2;
    const chips = [...hero.querySelectorAll<HTMLElement>(".chip")];
    const centers = chips.map((chip) => [
      chip.offsetLeft + chip.offsetWidth / 2,
      chip.offsetTop + chip.offsetHeight / 2,
    ]);
    chips.forEach((chip, index) => {
      const [x, y] = centers[index];
      chip.style.setProperty("--dx", `${centerX - x}px`);
      chip.style.setProperty("--dy", `${scrollY + 18 - y}px`);
    });
  });

  return (
    <header ref={heroRef} className="hero">
      {CHIPS.map(({ icon, label }) => (
        <span key={label} className="chip" aria-hidden="true">
          <Icon name={icon} />
          {label}
        </span>
      ))}
      <div className="hero-copy">
        <a className="hero-badge" href="/changelog">
          <b>New</b>
          v0.3.0 pins the notch in every Space
          <span aria-hidden="true">→</span>
        </a>
        <h1>Revera</h1>
        <p className="lede">
          The notch on your MacBook is dead space. Revera turns it into the most
          useful part of your screen.
        </p>
        <div className="hero-actions">
          <a className="button" href={DOWNLOAD_URL} download>
            Download for Mac
          </a>
          <a className="button ghost" href="#install">
            How to install
          </a>
        </div>
        <ul className="hero-meta">
          <li>Free and open source</li>
          <li>macOS 15 or later</li>
          <li>Apple silicon and Intel</li>
        </ul>
        <p className="hint">
          <span className="hint-dot" aria-hidden="true" />
          Hover or tap the notch above to open it.
        </p>
      </div>
    </header>
  );
}
