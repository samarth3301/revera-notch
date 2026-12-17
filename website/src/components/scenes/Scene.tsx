"use client";

import { type ReactNode, useEffect, useRef } from "react";
import { useNotch } from "@/components/notch/NotchProvider";
import type { SceneId } from "@/lib/scenes";

type SceneProps = {
  scene: SceneId;
  id?: string;
  className?: string;
  children: ReactNode;
};

/** A full-height section that sets the time of day while it crosses the middle of the screen. */
export function Scene({ scene, id, className = "", children }: SceneProps) {
  const ref = useRef<HTMLElement>(null);
  const { dispatch } = useNotch();

  useEffect(() => {
    if (!ref.current) return;
    const observer = new IntersectionObserver(
      ([entry]) => {
        if (entry.isIntersecting) dispatch({ type: "enterScene", scene });
      },
      { rootMargin: "-55% 0px -45% 0px" },
    );
    observer.observe(ref.current);
    return () => observer.disconnect();
  }, [dispatch, scene]);

  return (
    <section ref={ref} id={id} className={`scene ${className}`}>
      {children}
    </section>
  );
}
