import { useEffect, useRef } from "react";
import {
  type NotchClocks,
  useNotch,
} from "@/features/notch/state/NotchProvider";
import {
  activityOf,
  type NotchState,
} from "@/features/notch/state/notch-state";
import { TRACK } from "@/features/scenes/demo-data";
import { clamp, formatClock, mix } from "@/lib/math";
import {
  edgePath,
  outlinePath,
  type Shape,
  targetShape,
  wingWidth,
} from "./shape";
import { ShapeSpring } from "./spring";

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
    const spring = new ShapeSpring();
    let openWidth = latest.current.appearance.openWidth;
    let shownLevel = 0;
    let lastTime = performance.now();
    let frame = requestAnimationFrame(onFrame);

    function onFrame(time: number) {
      const elapsed = Math.min((time - lastTime) / 1000, 0.1);
      lastTime = time;
      const current = latest.current;
      const target = targetShape(current);
      advanceClocks(current, elapsed);
      const shape = reducedMotion.matches
        ? spring.jumpTo(target)
        : spring.advance(target, elapsed, current.isOpen);
      if (current.isOpen) openWidth = target.width;
      draw(current, shape);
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

    function draw(current: NotchState, shape: Shape) {
      if (!root) return;
      const { flare, height } = shape;
      const width = shape.width + flare * 2;
      const openness = clamp(shape.openness, 0, 1);
      const closedOpacity = 1 - clamp(openness * 4, 0, 1);
      const openOpacity = clamp((openness - 0.2) / 0.6, 0, 1);

      root.style.width = `${width}px`;
      root.style.height = `${height}px`;
      const properties = {
        "--flare": `${flare}px`,
        "--wing": `${wingWidth(current)}px`,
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
      elements.body.style.clipPath = `path("${outlinePath(shape)}")`;

      drawEdge(current, shape);
      drawArtwork(current, openness, closedOpacity, openOpacity);
      drawCountdown(current);
    }

    function drawEdge(current: NotchState, shape: Shape) {
      const path = edgePath(shape, current.appearance.edgeThickness);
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
        String(shape.flare + shape.width * shownLevel),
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
