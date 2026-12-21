"use client";

import { useEffect, useRef } from "react";

const GAP = 12;
const RADIUS = 2.6;
const REACH = 140;
const PUSH = 26;

type Dot = {
  x: number;
  y: number;
  ox: number;
  oy: number;
  vx: number;
  vy: number;
};

export function FooterMark() {
  const wrapRef = useRef<HTMLDivElement>(null);
  const textRef = useRef<HTMLParagraphElement>(null);
  const canvasRef = useRef<HTMLCanvasElement>(null);

  useEffect(() => {
    const wrap = wrapRef.current;
    const text = textRef.current;
    const canvas = canvasRef.current;
    const ctx = canvas?.getContext("2d");
    if (!wrap || !text || !canvas || !ctx) return;

    const still = window.matchMedia("(prefers-reduced-motion: reduce)").matches;
    const pointer = { x: -1e4, y: -1e4 };
    let dots: Dot[] = [];
    let frame = 0;

    const build = () => {
      const dpr = window.devicePixelRatio || 1;
      const box = wrap.getBoundingClientRect();
      canvas.width = box.width * dpr;
      canvas.height = box.height * dpr;
      canvas.style.width = `${box.width}px`;
      canvas.style.height = `${box.height}px`;

      const style = getComputedStyle(text);
      const range = document.createRange();
      range.selectNodeContents(text);
      const ink = range.getBoundingClientRect();

      const mask = document.createElement("canvas");
      mask.width = Math.ceil(box.width);
      mask.height = Math.ceil(box.height);
      const m = mask.getContext("2d", { willReadFrequently: true });
      if (!m) return;
      const label = text.textContent ?? "";
      let size = Number.parseFloat(style.fontSize);
      const setFont = () => {
        m.font = `${style.fontWeight} ${size}px ${style.fontFamily}`;
        m.fontStretch = "expanded";
        m.letterSpacing = `${size * -0.06}px`;
      };
      setFont();
      const width = m.measureText(label).width;
      if (width > ink.width) {
        size *= ink.width / width;
        setFont();
      }
      const metrics = m.measureText(label);
      const inkHeight =
        metrics.actualBoundingBoxAscent + metrics.actualBoundingBoxDescent;
      m.textAlign = "center";
      m.fillText(
        label,
        ink.left - box.left + ink.width / 2,
        ink.top -
          box.top +
          (ink.height - inkHeight) / 2 +
          metrics.actualBoundingBoxAscent,
      );
      const pixels = m.getImageData(0, 0, mask.width, mask.height).data;

      dots = [];
      for (let y = GAP / 2; y < mask.height; y += GAP) {
        for (let x = GAP / 2; x < mask.width; x += GAP) {
          if (
            pixels[(Math.floor(y) * mask.width + Math.floor(x)) * 4 + 3] > 128
          ) {
            dots.push({ x, y, ox: x, oy: y, vx: 0, vy: 0 });
          }
        }
      }
      ctx.setTransform(dpr, 0, 0, dpr, 0, 0);
    };

    const draw = () => {
      ctx.clearRect(0, 0, canvas.width, canvas.height);
      for (const d of dots) {
        const dx = d.ox - pointer.x;
        const dy = d.oy - pointer.y;
        const dist = Math.hypot(dx, dy);
        const near = Math.max(0, 1 - dist / REACH);
        const tx = d.ox + (dist ? (dx / dist) * PUSH * near : 0);
        const ty = d.oy + (dist ? (dy / dist) * PUSH * near : 0);
        d.vx = (d.vx + (tx - d.x) * 0.12) * 0.78;
        d.vy = (d.vy + (ty - d.y) * 0.12) * 0.78;
        d.x += d.vx;
        d.y += d.vy;
        ctx.fillStyle = `rgba(255,255,255,${0.16 + near * 0.84})`;
        ctx.beginPath();
        ctx.arc(d.x, d.y, RADIUS * (1 + near * 0.6), 0, Math.PI * 2);
        ctx.fill();
      }
      if (!still) frame = requestAnimationFrame(draw);
    };

    const move = (event: PointerEvent) => {
      const box = wrap.getBoundingClientRect();
      pointer.x = event.clientX - box.left;
      pointer.y = event.clientY - box.top;
      if (still) draw();
    };
    const leave = () => {
      pointer.x = pointer.y = -1e4;
      if (still) draw();
    };

    const resize = new ResizeObserver(() => {
      build();
      if (still) draw();
    });
    document.fonts.ready.then(() => {
      resize.observe(wrap);
      if (!still) frame = requestAnimationFrame(draw);
    });
    wrap.addEventListener("pointermove", move);
    wrap.addEventListener("pointerleave", leave);

    return () => {
      cancelAnimationFrame(frame);
      resize.disconnect();
      wrap.removeEventListener("pointermove", move);
      wrap.removeEventListener("pointerleave", leave);
    };
  }, []);

  return (
    <div ref={wrapRef} className="footer-mark-wrap" aria-hidden="true">
      <p ref={textRef} className="footer-mark">
        Revera
      </p>
      <canvas ref={canvasRef} className="footer-mark-dots" />
    </div>
  );
}
