"use client";

import { type CSSProperties, useRef } from "react";
import { clamp, mix } from "@/lib/math";
import { useScrollFrame } from "@/lib/useScrollFrame";
import { StoryMock } from "./StoryMocks";
import { STORY_FEATURES } from "./story-features";

const EXPAND_SCREENS = 0.9;
const COLLAPSE_SCREENS = 0.9;
const COUNT = STORY_FEATURES.length;
const TOTAL_SCREENS = EXPAND_SCREENS + COUNT + COLLAPSE_SCREENS;
const FADE = 0.2;

const ease = (t: number) => t * t * (3 - 2 * t);

export function NotchStory() {
  const sectionRef = useRef<HTMLElement>(null);
  const layerRef = useRef<HTMLDivElement>(null);
  const stepRefs = useRef<(HTMLElement | null)[]>([]);
  const tabRefs = useRef<(HTMLElement | null)[]>([]);
  const active = useRef(-1);

  useScrollFrame(() => {
    const section = sectionRef.current;
    const layer = layerRef.current;
    if (!section || !layer) return;

    const width = document.documentElement.clientWidth;
    const height = innerHeight;
    const screens = clamp(
      -section.getBoundingClientRect().top / height,
      0,
      TOTAL_SCREENS,
    );
    const expand = ease(clamp(screens / EXPAND_SCREENS, 0, 1));
    const collapse = ease(
      clamp((screens - EXPAND_SCREENS - COUNT) / COLLAPSE_SCREENS, 0, 1),
    );
    const open = expand * (1 - collapse);
    const feature = clamp(screens - EXPAND_SCREENS, 0, COUNT);

    const closedWidth = (width < 500 ? 110 : 190) + 84;
    const notchWidth = mix(closedWidth, width, open);
    const notchHeight = mix(38, height, open);
    const radius = mix(11, 36, Math.min(open * 3, 1)) * (1 - open ** 6);
    const side = (width - notchWidth) / 2;
    layer.style.clipPath = `inset(0 ${side}px ${height - notchHeight}px round 0 0 ${radius}px ${radius}px)`;
    layer.style.visibility = screens > 0 && open > 0.001 ? "visible" : "hidden";

    const contentOpacity = clamp((open - 0.7) / 0.3, 0, 1);
    layer.style.setProperty("--content", String(contentOpacity));
    layer.style.setProperty("--progress", String(feature / COUNT));

    const current = Math.min(COUNT - 1, Math.floor(feature));
    if (current !== active.current) {
      active.current = current;
      layer.style.setProperty("--accent", STORY_FEATURES[current].accent);
      tabRefs.current.forEach((tab, index) => {
        tab?.toggleAttribute("data-active", index === current);
      });
    }

    stepRefs.current.forEach((step, index) => {
      if (!step) return;
      let distance = feature - index - 0.5;
      if (index === 0) distance = Math.max(distance, 0);
      if (index === COUNT - 1) distance = Math.min(distance, 0);
      const visibility = clamp((0.5 - Math.abs(distance)) / FADE, 0, 1);
      step.style.opacity = String(visibility);
      step.style.setProperty("--shift", String(distance));
    });
  });

  return (
    <section
      ref={sectionRef}
      id="features"
      className="story"
      aria-label="What Revera shows"
      style={{ height: `${(TOTAL_SCREENS + 1) * 100}vh` }}
    >
      <div className="story-stage">
        <div ref={layerRef} className="story-layer">
          <div className="story-tabs" aria-hidden="true">
            {STORY_FEATURES.map(({ id, accent }, index) => (
              <i
                key={id}
                ref={(element) => {
                  tabRefs.current[index] = element;
                }}
                style={{ "--c": accent } as CSSProperties}
              />
            ))}
          </div>
          {STORY_FEATURES.map((feature, index) => (
            <article
              key={feature.id}
              ref={(element) => {
                stepRefs.current[index] = element;
              }}
              className="story-step"
              style={{ "--c": feature.accent } as CSSProperties}
            >
              <div className="story-copy">
                <p className="story-name">{feature.name}</p>
                <h2>{feature.title}</h2>
                <p className="story-detail">{feature.detail}</p>
              </div>
              <div className="story-visual">
                <StoryMock id={feature.id} />
              </div>
            </article>
          ))}
          <div className="story-edge" />
        </div>
      </div>
    </section>
  );
}
