import { useEffect, useLayoutEffect, useRef } from "react";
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

function findElements(root: HTMLElement) {
  const find = <T extends Element>(selector: string) => {
    const element = root.querySelector<T>(selector);
    if (!element) throw new Error(`The notch is missing ${selector}`);
    return element;
  };
  return {
    body: find<HTMLElement>(".notch-body"),
    art: find<HTMLElement>(".art"),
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
  const wake = useRef(() => {});

  useLayoutEffect(() => {
    latest.current = state;
    wake.current();
  }, [state]);

  useEffect(() => {
    const root = notchRef.current;
    if (!root) return;
    const elements = findElements(root);
    const reducedMotion = matchMedia("(prefers-reduced-motion: reduce)");
    const spring = new ShapeSpring();
    let openWidth = latest.current.appearance.openWidth;
    let shownLevel = 0;
    let scrollRange = 0;
    let openSlot = { x: 0, y: 0, size: 0 };
    let isAwake = true;
    let drawn = "";
    let drawnState: NotchState | null = null;
    let lastTime = performance.now();
    let frame = requestAnimationFrame(onFrame);
    let scrollTop = window.scrollY;
    const start = () => {
      frame ||= requestAnimationFrame(onFrame);
    };
    const onScroll = () => {
      scrollTop = window.scrollY;
      start();
    };
    wake.current = start;
    window.addEventListener("scroll", onScroll, { passive: true });
    const pageSize = new ResizeObserver(measurePage);
    pageSize.observe(document.documentElement);
    window.addEventListener("resize", measurePage);

    function measurePage() {
      scrollRange = document.documentElement.scrollHeight - window.innerHeight;
      drawnState = null;
      start();
    }

    function measureOpenSlot() {
      const slot = elements.openSlot;
      let x = 0;
      let y = 0;
      let node: HTMLElement | null = slot;
      while (node && !node.classList.contains("open")) {
        x += node.offsetLeft;
        y += node.offsetTop;
        node = node.offsetParent as HTMLElement | null;
      }
      openSlot = { x, y, size: slot.offsetWidth };
    }

    function onFrame(time: number) {
      const sinceLast = Math.max(0, (time - lastTime) / 1000);
      const elapsed = Math.min(sinceLast, isAwake ? 0.1 : 1 / 60);
      lastTime = time;
      const current = latest.current;
      const target = targetShape(current);
      advanceClocks(current, sinceLast);
      const shape = reducedMotion.matches
        ? spring.jumpTo(target)
        : spring.advance(target, elapsed, current.isOpen);
      if (current.isOpen) openWidth = target.width;
      const key = `${shape.width} ${shape.height} ${shape.radius} ${shape.flare} ${shape.openness} ${openWidth}`;
      if (key !== drawn || current !== drawnState) {
        const stateChanged = current !== drawnState;
        drawn = key;
        drawnState = current;
        draw(current, shape, stateChanged);
      }
      const isLevelSettled = drawLevel(current, shape);
      drawCountdown(current);
      isAwake =
        shape !== target ||
        !isLevelSettled ||
        current.countdown !== null ||
        (current.isOpen && current.tab === "home");
      frame = isAwake ? requestAnimationFrame(onFrame) : 0;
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

    function draw(current: NotchState, shape: Shape, stateChanged: boolean) {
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
      root.toggleAttribute("data-closed-hidden", closedOpacity === 0);
      elements.body.style.clipPath = `path("${outlinePath(shape)}")`;
      const path = edgePath(shape, current.appearance.edgeThickness);
      elements.track.setAttribute("d", path);
      elements.fill.setAttribute("d", path);
      if (stateChanged) measureOpenSlot();
      drawArtwork(current, width, shape, openness, closedOpacity, openOpacity);
    }

    let drawnLevel = "";
    let drawnTrack = "";
    function drawLevel(current: NotchState, shape: Shape) {
      const { seek } = elements;
      const isSeekable = current.isOpen && current.tab === "home";
      const isSeeking = isSeekable && seek.matches(":active");
      const progress =
        scrollRange > 0 ? clamp(scrollTop / scrollRange, 0, 1) : 0;
      const level = gaugeLevel(current, clocks.current, progress);
      shownLevel =
        isSeeking || reducedMotion.matches
          ? level
          : mix(shownLevel, level, 0.22);
      const levelWidth = (shape.flare + shape.width * shownLevel).toFixed(2);
      if (levelWidth !== drawnLevel) {
        drawnLevel = levelWidth;
        elements.level.setAttribute("width", levelWidth);
      }
      const isSettled = Math.abs(shownLevel - level) < 0.0002;
      if (!isSeekable) return isSettled;
      const { trackPosition } = clocks.current;
      const label = formatClock(trackPosition);
      if (!isSeeking) {
        const value = String(
          Math.round((trackPosition / TRACK.duration) * 1000),
        );
        if (seek.value !== value) seek.value = value;
      }
      if (label !== drawnTrack) {
        drawnTrack = label;
        seek.setAttribute(
          "aria-valuetext",
          `${label} of ${formatClock(TRACK.duration)}`,
        );
      }
      return isSettled;
    }

    function drawArtwork(
      current: NotchState,
      width: number,
      shape: Shape,
      openness: number,
      closedOpacity: number,
      openOpacity: number,
    ) {
      const isInClosed = activityOf(current) === "media";
      const scale = 0.9 + 0.1 * openness;
      const closed = {
        x: shape.flare + (wingWidth(current) - 20) / 2,
        y: 7,
        size: 20,
      };
      const open =
        current.tab === "home" && openSlot.size
          ? {
              x: width / 2 + (openSlot.x - openWidth / 2) * scale,
              y: openSlot.y * scale,
              size: openSlot.size * scale,
            }
          : null;
      const from = isInClosed || !open ? closed : open;
      const to = open ?? closed;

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

    return () => {
      wake.current = () => {};
      cancelAnimationFrame(frame);
      pageSize.disconnect();
      window.removeEventListener("resize", measurePage);
      window.removeEventListener("scroll", onScroll);
    };
  }, [clocks, dispatch, notchRef]);
}
