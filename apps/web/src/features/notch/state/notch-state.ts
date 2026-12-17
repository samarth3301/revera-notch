import {
  type Appearance,
  DEFAULT_APPEARANCE,
} from "@/features/notch/state/appearance";
import type { DemoFile } from "@/features/scenes/demo-data";
import { SCENES, type SceneId } from "@/features/scenes/scenes";

export type NotchTab = "home" | "shelf" | "timer";
export type Activity = "media" | "timer" | "volume";

export type NotchState = {
  scene: SceneId;
  isOpen: boolean;
  isHovered: boolean;
  tab: NotchTab;
  isPlaying: boolean;
  countdown: { isPaused: boolean } | null;
  /** Shown briefly after a change, then cleared. */
  volume: number | null;
  shelf: DemoFile[];
  isDraggingFile: boolean;
  hasJoinedMeeting: boolean;
  appearance: Appearance;
  announcement: string;
};

export const INITIAL_STATE: NotchState = {
  scene: "hero",
  isOpen: false,
  isHovered: false,
  tab: "home",
  isPlaying: true,
  countdown: null,
  volume: null,
  shelf: [],
  isDraggingFile: false,
  hasJoinedMeeting: false,
  appearance: DEFAULT_APPEARANCE,
  announcement: "",
};

export type NotchAction =
  | { type: "enterScene"; scene: SceneId }
  | { type: "hover" }
  | { type: "leave" }
  | { type: "open"; tab?: NotchTab }
  | { type: "close" }
  | { type: "selectTab"; tab: NotchTab }
  | { type: "togglePlaying" }
  | { type: "startTimer" }
  | { type: "toggleTimer" }
  | { type: "stopTimer" }
  | { type: "finishTimer" }
  | { type: "showVolume"; percent: number }
  | { type: "hideVolume" }
  | { type: "dragFile"; isDragging: boolean }
  | { type: "shelve"; file: DemoFile }
  | { type: "unshelve"; file: DemoFile }
  | { type: "joinMeeting" }
  | { type: "setAppearance"; appearance: Appearance };

export function activityOf(state: NotchState): Activity {
  if (state.volume !== null) return "volume";
  return state.countdown ? "timer" : "media";
}

/** Returns the notch to whatever the visible scene asks for. */
function followScene(state: NotchState): NotchState {
  const tab = SCENES[state.scene].opens;
  return { ...state, isOpen: tab !== null, tab: tab ?? state.tab };
}

export function notchReducer(
  state: NotchState,
  action: NotchAction,
): NotchState {
  switch (action.type) {
    case "enterScene": {
      const next = { ...state, scene: action.scene };
      return state.isHovered ? next : followScene(next);
    }
    case "hover":
      return { ...state, isHovered: true, isOpen: true };
    case "leave":
      return followScene({ ...state, isHovered: false });
    case "open":
      if (state.isOpen && (action.tab ?? state.tab) === state.tab) return state;
      return { ...state, isOpen: true, tab: action.tab ?? state.tab };
    case "close":
      return { ...state, isOpen: false };
    case "selectTab":
      return { ...state, tab: action.tab };
    case "togglePlaying":
      return { ...state, isPlaying: !state.isPlaying };
    case "startTimer":
      return { ...state, countdown: { isPaused: false }, volume: null };
    case "toggleTimer":
      return {
        ...state,
        countdown: state.countdown && { isPaused: !state.countdown.isPaused },
      };
    case "stopTimer":
      return { ...state, countdown: null };
    case "finishTimer":
      return { ...state, countdown: null, announcement: "Time's up" };
    case "showVolume":
      if (state.volume === action.percent) return state;
      return { ...state, volume: action.percent };
    case "hideVolume":
      return { ...state, volume: null };
    case "dragFile":
      if (state.isDraggingFile === action.isDragging) return state;
      return { ...state, isDraggingFile: action.isDragging };
    case "shelve":
      return {
        ...state,
        isOpen: true,
        tab: "shelf",
        shelf: [...state.shelf, action.file],
        announcement: `${action.file.name} is on the shelf`,
      };
    case "unshelve":
      return {
        ...state,
        shelf: state.shelf.filter(({ name }) => name !== action.file.name),
      };
    case "joinMeeting":
      return { ...state, hasJoinedMeeting: true };
    case "setAppearance":
      return { ...state, appearance: action.appearance };
  }
}
