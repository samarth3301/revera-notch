"use client";

import { type CSSProperties, useState } from "react";
import { useNotch } from "@/features/notch/state/NotchProvider";
import type { NotchTab } from "@/features/notch/state/notch-state";
import { STORY_FEATURES } from "@/features/story/story-features";

const TAB_FOR: Record<string, NotchTab | undefined> = {
  music: "home",
  calendar: "home",
  shelf: "shelf",
  timer: "timer",
};

export function FeatureShowcase() {
  const [active, setActive] = useState(0);
  const { dispatch, startTimer } = useNotch();
  const feature = STORY_FEATURES[active];

  const pick = (index: number) => {
    setActive(index);
    const picked = STORY_FEATURES[index];
    const tab = TAB_FOR[picked.id];
    if (!tab) {
      dispatch({ type: "close" });
      return;
    }
    dispatch({ type: "open", tab });
    if (picked.id === "timer") startTimer(25);
  };

  return (
    <section
      className="features"
      id="features"
      aria-labelledby="features-title"
      style={{ "--accent": feature.accent } as CSSProperties}
    >
      <div className="features-copy">
        <span className="features-eyebrow">{feature.name}</span>
        <h2 id="features-title">{feature.title}</h2>
        <p>{feature.detail}</p>
        <p className="features-hint">Pick one to open it in the notch above.</p>
      </div>
      <div
        className="features-list"
        role="tablist"
        aria-label="Revera features"
      >
        {STORY_FEATURES.map((item, index) => (
          <button
            key={item.id}
            type="button"
            role="tab"
            aria-selected={index === active}
            className="feature-chip"
            data-active={index === active}
            style={{ "--accent": item.accent } as CSSProperties}
            onClick={() => pick(index)}
          >
            {item.name}
          </button>
        ))}
      </div>
    </section>
  );
}
