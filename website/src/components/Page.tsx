"use client";

import type { ReactNode } from "react";
import { SCENES } from "@/lib/scenes";
import { useNotch } from "./notch/NotchProvider";
import { Wallpaper } from "./Wallpaper";

export function Page({ children }: { children: ReactNode }) {
  const { state } = useNotch();
  return (
    <div className="page" data-sky={SCENES[state.scene].sky}>
      <a className="skip" href="#main">
        Skip to content
      </a>
      <Wallpaper />
      {children}
    </div>
  );
}
