import type { NotchTab } from "@/features/notch/state/notch-state";

export type Sky =
  | "dawn"
  | "morning"
  | "noon"
  | "afternoon"
  | "sunset"
  | "night"
  | "late";

export type SceneId =
  | "hero"
  | "calendar"
  | "shelf"
  | "timer"
  | "volume"
  | "music"
  | "customize"
  | "install";

type Scene = {
  sky: Sky;
  time: string;
  /** The tab the notch opens by itself, or null to stay closed. */
  opens: NotchTab | null;
};

export const SCENES: Record<SceneId, Scene> = {
  hero: { sky: "dawn", time: "6:40", opens: null },
  calendar: { sky: "morning", time: "9:58", opens: "home" },
  shelf: { sky: "noon", time: "11:20", opens: "shelf" },
  timer: { sky: "afternoon", time: "14:00", opens: null },
  volume: { sky: "sunset", time: "17:40", opens: null },
  music: { sky: "night", time: "21:15", opens: "home" },
  customize: { sky: "late", time: "22:30", opens: "home" },
  install: { sky: "late", time: "23:05", opens: null },
};

export const isEvening = (sky: Sky) => sky === "night" || sky === "late";
