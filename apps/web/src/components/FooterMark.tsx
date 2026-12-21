"use client";

import type { PointerEvent } from "react";
import { useRef } from "react";

export function FooterMark() {
  const ref = useRef<HTMLParagraphElement>(null);

  const follow = (event: PointerEvent<HTMLParagraphElement>) => {
    const el = ref.current;
    if (!el) return;
    const rect = el.getBoundingClientRect();
    el.style.setProperty("--mx", `${event.clientX - rect.left}px`);
    el.style.setProperty("--my", `${event.clientY - rect.top}px`);
  };

  const reset = () => {
    const el = ref.current;
    if (!el) return;
    el.style.removeProperty("--mx");
    el.style.removeProperty("--my");
  };

  return (
    <p
      ref={ref}
      className="footer-mark"
      aria-hidden="true"
      onPointerMove={follow}
      onPointerLeave={reset}
    >
      Revera
    </p>
  );
}
