"use client";

import { type ReactNode, useEffect, useRef } from "react";
import { useNotchActions } from "@/features/notch/state/NotchProvider";
import type { SceneId } from "@/features/scenes/scenes";

type SceneProps = {
  scene: SceneId;
  id?: string;
  className?: string;
  children: ReactNode;
};

/** A full-height section that sets the time of day while it crosses the middle of the screen. */
export function Scene({ scene, id, className = "", children }: SceneProps) {
  const ref = useRef<HTMLElement>(null);
  const { dispatch } = useNotchActions();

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
