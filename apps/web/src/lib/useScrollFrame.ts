import { useEffect, useRef } from "react";

/** Runs `draw` at most once per frame while the page scrolls or resizes. */
export function useScrollFrame(draw: () => void) {
  const latest = useRef(draw);
  latest.current = draw;

  useEffect(() => {
    let frame = 0;
    const schedule = () => {
      if (frame) return;
      frame = requestAnimationFrame(() => {
        frame = 0;
        latest.current();
      });
    };
    schedule();
    addEventListener("scroll", schedule, { passive: true });
    addEventListener("resize", schedule);
    return () => {
      cancelAnimationFrame(frame);
      removeEventListener("scroll", schedule);
      removeEventListener("resize", schedule);
    };
  }, []);
}
