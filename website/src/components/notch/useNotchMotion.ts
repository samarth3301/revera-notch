import { useEffect, useRef } from "react";
import { TRACK } from "@/lib/demo-data";
import { clamp, formatClock, mix } from "@/lib/math";
import { activityOf, type NotchState } from "@/lib/notch-state";
import { type NotchClocks, useNotch } from "./NotchProvider";

type Shape = {
  width: number;
  height: number;
  radius: number;
  flare: number;
  openness: number;
};

const SHAPE_KEYS = ["width", "height", "radius", "flare", "openness"] as const;
const OPENING = { stiffness: 260, damping: 25 };
const CLOSING = { stiffness: 340, damping: 34 };
const SPRING_STEP = 0.004;

function targetShape(state: NotchState, wing: number): Shape {
  const available = document.documentElement.clientWidth;
  const { openWidth, openHeight, openCornerRadius } = state.appearance;
  if (state.isOpen) {
    return {
      width: Math.min(openWidth, available - 36),
      height: openHeight,
      radius: openCornerRadius,
      flare: 12,
      openness: 1,
    };
  }
  const hardwareWidth = available < 500 ? 110 : 190;
  return {
    width: hardwareWidth + wing * 2,
    height: 38,
    radius: 11,
    flare: 6,
    openness: 0,
  };
}

function gaugeLevel(
  state: NotchState,
  clocks: NotchClocks,
  pageProgress: number,
) {
  if (state.volume !== null) return state.volume / 100;
  if (state.isOpen && state.tab === "home") {
    return clocks.trackPosition / TRACK.duration;
  }
  if (state.countdown) {
    return 1 - clocks.timerRemaining / clocks.timerDuration;
  }
  return pageProgress;
}

function readPageProgress() {
  const range = document.documentElement.scrollHeight - window.innerHeight;
  return range > 0 ? clamp(window.scrollY / range, 0, 1) : 0;
}

function findElements(root: HTMLElement) {
  const find = <T extends Element>(selector: string) => {
    const element = root.querySelector<T>(selector);
    if (!element) throw new Error(`The notch is missing ${selector}`);
    return element;
  };
  return {
    body: find<HTMLElement>(".notch-body"),
    art: find<HTMLElement>(".art"),
    closedSlot: find<HTMLElement>('[data-slot="closed"]'),
    openSlot: find<HTMLElement>('[data-slot="open"]'),
    track: find<SVGPathElement>(".edge-track"),
    fill: find<SVGPathElement>(".edge-fill"),
    level: find<SVGRectElement>(".edge-level"),
    seek: find<HTMLInputElement>(".seek"),
  };
}

/**
 * Runs the notch's spring and clocks on animation frames and writes straight to the DOM.
 * Shape, content, artwork and gauge all read the same spring, so they move as one piece.
 */
export function useNotchMotion() {
  const { state, dispatch, clocks, notchRef } = useNotch();
  const latest = useRef(state);

  useEffect(() => {
    latest.current = state;
  }, [state]);

  useEffect(() => {
    const root = notchRef.current;
    if (!root) return;
    const elements = findElements(root);
    const reducedMotion = matchMedia("(prefers-reduced-motion: reduce)");
    let shape: Shape | null = null;
    const velocity: Shape = {
      width: 0,
      height: 0,
      radius: 0,
      flare: 0,
      openness: 0,
    };
    let openWidth = latest.current.appearance.openWidth;
    let shownLevel = 0;
    let lastTime = performance.now();
    let frame = requestAnimationFrame(onFrame);

    function onFrame(time: number) {
      const elapsed = Math.min((time - lastTime) / 1000, 0.1);
      lastTime = time;
      const current = latest.current;
      const wing = activityOf(current) === "media" ? 42 : 52;
      const target = targetShape(current, wing);
      advanceClocks(current, elapsed);
      shape = nextShape(shape, target, current.isOpen, elapsed);
      if (current.isOpen) openWidth = target.width;
      draw(current, shape, wing);
      frame = requestAnimationFrame(onFrame);
    }

    function advanceClocks(current: NotchState, elapsed: number) {
      const values = clocks.current;
      if (current.isPlaying) {
        values.trackPosition =
          (values.trackPosition + elapsed) % TRACK.duration;
      }
      if (!current.countdown || current.countdown.isPaused) return;
      if (values.timerRemaining <= 0) return;
      values.timerRemaining -= elapsed;
      if (values.timerRemaining <= 0) dispatch({ type: "finishTimer" });
    }

    function nextShape(
      from: Shape | null,
      target: Shape,
      isOpening: boolean,
      elapsed: number,
    ): Shape {
      if (!from || reducedMotion.matches) return target;
      const next = { ...from };
      const { stiffness, damping } = isOpening ? OPENING : CLOSING;
      const steps = Math.max(1, Math.ceil(elapsed / SPRING_STEP));
      const step = elapsed / steps;
      for (let index = 0; index < steps; index++) {
        for (const key of SHAPE_KEYS) {
          const force =
            (target[key] - next[key]) * stiffness - velocity[key] * damping;
          velocity[key] += force * step;
          next[key] += velocity[key] * step;
        }
      }
      return next;
    }

    function draw(current: NotchState, now: Shape, wing: number) {
      if (!root) return;
      const { flare, height } = now;
      const width = now.width + flare * 2;
      const openness = clamp(now.openness, 0, 1);
      const closedOpacity = 1 - clamp(openness * 4, 0, 1);
      const openOpacity = clamp((openness - 0.2) / 0.6, 0, 1);
      const left = flare;
      const right = width - flare;
      const radius = Math.min(now.radius, height - flare);

      root.style.width = `${width}px`;
      root.style.height = `${height}px`;
      const properties = {
        "--flare": `${flare}px`,
        "--wing": `${wing}px`,
        "--openness": openness,
        "--closed-opacity": closedOpacity,
        "--open-opacity": openOpacity,
        "--open-w": `${openWidth}px`,
        "--open-h": `${current.appearance.openHeight}px`,
      };
      for (const [name, value] of Object.entries(properties)) {
        root.style.setProperty(name, String(value));
      }
      root.toggleAttribute("data-mounted", openness > 0.01);
      elements.body.style.clipPath = `path("M0 0Q${left} 0 ${left} ${flare}V${height - radius}Q${left} ${height} ${left + radius} ${height}H${right - radius}Q${right} ${height} ${right} ${height - radius}V${flare}Q${right} 0 ${width} 0Z")`;

      drawEdge(current, left, right, height, radius);
      drawArtwork(current, openness, closedOpacity, openOpacity);
      drawCountdown(current);
    }

    function drawEdge(
      current: NotchState,
      left: number,
      right: number,
      height: number,
      radius: number,
    ) {
      const inset = current.appearance.edgeThickness / 2;
      const bottom = height - inset;
      const path = `M${left + inset} ${height - radius}Q${left + inset} ${bottom} ${left + radius} ${bottom}H${right - radius}Q${right - inset} ${bottom} ${right - inset} ${height - radius}`;
      elements.track.setAttribute("d", path);
      elements.fill.setAttribute("d", path);

      const { seek } = elements;
      const isSeeking = seek.matches(":active");
      const level = gaugeLevel(current, clocks.current, readPageProgress());
      shownLevel =
        isSeeking || reducedMotion.matches
          ? level
          : mix(shownLevel, level, 0.22);
      elements.level.setAttribute(
        "width",
        String(left + (right - left) * shownLevel),
      );
      const { trackPosition } = clocks.current;
      if (!isSeeking) {
        seek.value = String((trackPosition / TRACK.duration) * 1000);
      }
      seek.setAttribute(
        "aria-valuetext",
        `${formatClock(trackPosition)} of ${formatClock(TRACK.duration)}`,
      );
    }

    function drawArtwork(
      current: NotchState,
      openness: number,
      closedOpacity: number,
      openOpacity: number,
    ) {
      if (!root) return;
      const bounds = root.getBoundingClientRect();
      const place = (slot: HTMLElement) => {
        const rect = slot.getBoundingClientRect();
        if (!rect.width) return null;
        return {
          x: rect.left - bounds.left,
          y: rect.top - bounds.top,
          size: rect.width,
        };
      };
      const isInClosed = activityOf(current) === "media";
      const closed = place(elements.closedSlot);
      const open = current.tab === "home" ? place(elements.openSlot) : null;
      const from = isInClosed || !open ? closed : open;
      const to = open ?? closed;
      if (!from || !to) return;

      const size = mix(from.size, to.size, openness);
      const { style } = elements.art;
      style.transform = `translate(${mix(from.x, to.x, openness)}px, ${mix(from.y, to.y, openness)}px) scale(${size / 100})`;
      style.borderRadius = `${mix(6, 12, openness) * (100 / size)}px`;
      const opacity = isInClosed && open ? 1 : open ? openOpacity : 0;
      style.opacity = String(isInClosed && !open ? closedOpacity : opacity);
    }

    function drawCountdown(current: NotchState) {
      if (!current.countdown) return;
      const label = formatClock(Math.max(0, clocks.current.timerRemaining));
      for (const output of root?.querySelectorAll(".countdown") ?? []) {
        if (output.textContent !== label) output.textContent = label;
      }
    }

    return () => cancelAnimationFrame(frame);
  }, [clocks, dispatch, notchRef]);
}
