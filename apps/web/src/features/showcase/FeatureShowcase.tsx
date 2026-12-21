"use client";

import { type CSSProperties, useState } from "react";
import { STORY_FEATURES } from "@/features/story/story-features";
import { FeaturePreview } from "./FeaturePreview";

export function FeatureShowcase() {
  const [active, setActive] = useState(0);
  const feature = STORY_FEATURES[active];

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
      </div>

      <FeaturePreview feature={feature} />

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
            onClick={() => setActive(index)}
          >
            {item.name}
          </button>
        ))}
      </div>
    </section>
  );
}
