"use client";

import { useNotch } from "@/features/notch/state/NotchProvider";
import { SCENES } from "@/features/scenes/scenes";

export function MenuBar() {
  const { state } = useNotch();
  return (
    <header className="menubar">
      <nav aria-label="Page">
        <a className="brand" href="#top">
          Revera
        </a>
        <a href="#day">A day with it</a>
        <a href="#customize">Customize</a>
        <a href="#install">Install</a>
      </nav>
      <span className="clock">Fri {SCENES[state.scene].time}</span>
    </header>
  );
}
