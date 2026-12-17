"use client";

import {
  type CSSProperties,
  type KeyboardEvent,
  type PointerEvent,
  useEffect,
  useRef,
} from "react";
import { Icon } from "@/components/Icon";
import { useNotchMotion } from "@/features/notch/motion/useNotchMotion";
import type { Appearance } from "@/features/notch/state/appearance";
import { useNotch } from "@/features/notch/state/NotchProvider";
import { activityOf, type NotchTab } from "@/features/notch/state/notch-state";
import { TRACK } from "@/features/scenes/demo-data";
import { Artwork } from "./Artwork";
import { HomePanel } from "./HomePanel";
import { ShelfPanel } from "./ShelfPanel";
import { TimerPanel } from "./TimerPanel";

const TABS: { id: NotchTab; label: string }[] = [
  { id: "home", label: "Home" },
  { id: "shelf", label: "Shelf" },
  { id: "timer", label: "Timer" },
];

const OPEN_DELAY_MS = 40;
const CLOSE_DELAY_MS = 260;

const FONTS: Record<Appearance["fontDesign"], string> = {
  standard: "inherit",
  rounded: "ui-rounded, 'SF Pro Rounded', sans-serif",
  serif: "ui-serif, 'New York', Georgia, serif",
  monospaced: "ui-monospace, 'SF Mono', Menlo, monospace",
};

const BACKDROPS: Record<Appearance["backdrop"], string> = {
  black: "none",
  tinted:
    "linear-gradient(transparent, color-mix(in srgb, var(--tint) 24%, transparent))",
  artwork:
    "linear-gradient(#000, transparent), linear-gradient(100deg, #5b4fa0, #d97b74 45%, #3c2a63)",
};

export function Notch() {
  const { state, dispatch, clocks, notchRef } = useNotch();
  const { appearance, countdown, isOpen, tab, volume } = state;
  const activity = activityOf(state);
  const toggleRef = useRef<HTMLButtonElement>(null);
  const hoverTimeout = useRef<ReturnType<typeof setTimeout>>(undefined);
  useNotchMotion();

  useEffect(() => {
    const closeOnTouchOutside = (event: globalThis.PointerEvent) => {
      const isInside =
        event.target instanceof Node &&
        notchRef.current?.contains(event.target);
      if (event.pointerType === "touch" && !isInside) {
        dispatch({ type: "close" });
      }
    };
    document.addEventListener("pointerdown", closeOnTouchOutside);
    return () => {
      document.removeEventListener("pointerdown", closeOnTouchOutside);
      clearTimeout(hoverTimeout.current);
    };
  }, [dispatch, notchRef]);

  const onHoverChange = (event: PointerEvent, isInside: boolean) => {
    if (event.pointerType === "touch") return;
    clearTimeout(hoverTimeout.current);
    hoverTimeout.current = setTimeout(
      () => dispatch({ type: isInside ? "hover" : "leave" }),
      isInside ? OPEN_DELAY_MS : CLOSE_DELAY_MS,
    );
  };

  const onKeyDown = (event: KeyboardEvent) => {
    if (event.key !== "Escape") return;
    dispatch({ type: "close" });
    toggleRef.current?.focus();
  };

  const onTabKeyDown = (event: KeyboardEvent, index: number) => {
    const step = { ArrowRight: 1, ArrowLeft: -1 }[event.key];
    if (!step) return;
    const next = TABS[(index + step + TABS.length) % TABS.length];
    dispatch({ type: "selectTab", tab: next.id });
    document.getElementById(`tab-${next.id}`)?.focus();
  };

  const style = {
    "--tint": appearance.accentHex,
    "--edge-tint": volume === null ? "var(--tint)" : "#fff",
    "--edge-w": appearance.edgeThickness,
    "--notch-font": FONTS[appearance.fontDesign],
    "--backdrop": BACKDROPS[appearance.backdrop],
  } as CSSProperties;

  return (
    <section
      ref={notchRef}
      className={`notch ${state.isDraggingFile ? "dragging" : ""}`}
      aria-label="Interactive notch demo"
      data-activity={activity}
      data-playing={state.isPlaying}
      data-scene={state.scene}
      data-seek={isOpen && tab === "home" ? "" : undefined}
      style={style}
      onPointerEnter={(event) => onHoverChange(event, true)}
      onPointerLeave={(event) => onHoverChange(event, false)}
      onKeyDown={onKeyDown}
    >
      {/* biome-ignore lint/a11y/useKeyWithClickEvents: the button at the end does the same from the keyboard. */}
      {/* biome-ignore lint/a11y/noStaticElementInteractions: see above. */}
      <div
        className="notch-body"
        onClick={() => {
          if (!isOpen) dispatch({ type: "open" });
        }}
      >
        <div className="closed" aria-hidden="true">
          <span className="wing">
            <i className="art-slot" data-slot="closed" />
            <Icon
              className="wing-icon"
              name={volume === null ? "timer" : volume === 0 ? "mute" : "sound"}
            />
          </span>
          <span className="wing">
            <i className="bars">
              <b />
              <b />
              <b />
              <b />
            </i>
            {volume !== null ? (
              <span key="volume" className="wing-text">
                {volume}%
              </span>
            ) : (
              <span key="timer" className="wing-text countdown" />
            )}
          </span>
        </div>

        <div className="open" inert={!isOpen}>
          <div className="open-bar">
            <div className="tabs" role="tablist" aria-label="Notch tabs">
              {TABS.map(({ id, label }, index) => (
                <button
                  key={id}
                  id={`tab-${id}`}
                  type="button"
                  role="tab"
                  aria-label={label}
                  aria-selected={tab === id}
                  aria-controls={`panel-${id}`}
                  tabIndex={tab === id ? 0 : -1}
                  onClick={() => dispatch({ type: "selectTab", tab: id })}
                  onKeyDown={(event) => onTabKeyDown(event, index)}
                >
                  <Icon name={id} />
                </button>
              ))}
            </div>
            <span className="battery">
              80% <Icon name="battery" />
            </span>
          </div>
          <HomePanel isActive={tab === "home"} />
          <ShelfPanel isActive={tab === "shelf"} />
          <TimerPanel isActive={tab === "timer"} countdown={countdown} />
        </div>
        <Artwork />
      </div>

      <svg className="edge" aria-hidden="true">
        <defs>
          <clipPath id="edge-level">
            <rect className="edge-level" y="-20" width="0" height="600" />
          </clipPath>
        </defs>
        <path className="edge-track" />
        <path className="edge-fill" clipPath="url(#edge-level)" />
      </svg>
      <input
        className="seek"
        type="range"
        min="0"
        max="1000"
        defaultValue="300"
        aria-label="Playback position"
        onInput={(event) => {
          clocks.current.trackPosition =
            (Number(event.currentTarget.value) / 1000) * TRACK.duration;
        }}
      />
      <button
        ref={toggleRef}
        type="button"
        className="notch-toggle"
        aria-expanded={isOpen}
        onClick={() => dispatch({ type: isOpen ? "close" : "open" })}
      >
        {isOpen ? "Close the notch" : "Open the notch"}
      </button>
      <p className="announcer" aria-live="polite">
        {state.announcement}
      </p>
    </section>
  );
}
