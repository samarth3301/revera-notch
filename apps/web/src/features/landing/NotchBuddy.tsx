"use client";

import { type CSSProperties, useEffect, useRef, useState } from "react";

export function NotchBuddy() {
  const ref = useRef<HTMLDivElement>(null);
  const [blink, setBlink] = useState(false);

  useEffect(() => {
    const el = ref.current;
    if (!el) return;
    const look = (event: PointerEvent) => {
      const box = el.getBoundingClientRect();
      const dx = event.clientX - (box.left + box.width / 2);
      const dy = event.clientY - (box.top + box.height / 2);
      const len = Math.hypot(dx, dy) || 1;
      const reach = Math.min(1, len / 400);
      el.style.setProperty("--ex", `${(dx / len) * reach * 9}px`);
      el.style.setProperty("--ey", `${(dy / len) * reach * 7}px`);
    };
    window.addEventListener("pointermove", look);
    let timer = 0;
    const schedule = () => {
      timer = window.setTimeout(
        () => {
          setBlink(true);
          window.setTimeout(() => setBlink(false), 140);
          schedule();
        },
        2200 + Math.random() * 2800,
      );
    };
    schedule();
    return () => {
      window.removeEventListener("pointermove", look);
      window.clearTimeout(timer);
    };
  }, []);

  return (
    <div className="buddy" aria-hidden="true">
      <div className="buddy-screen">
        <div
          ref={ref}
          className="buddy-notch"
          data-blink={blink}
          style={{ "--ex": "0px", "--ey": "0px" } as CSSProperties}
        >
          <i />
          <i />
          <b />
        </div>
        <span className="buddy-sticker s1">Slow Ridge</span>
        <span className="buddy-sticker s2">Standup in 2 min</span>
        <span className="buddy-sticker s3">24:59</span>
        <span className="buddy-sticker s4">Invoice 204.pdf</span>
      </div>
    </div>
  );
}
