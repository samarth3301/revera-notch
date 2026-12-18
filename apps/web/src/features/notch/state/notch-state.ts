import {
  type Appearance,
  DEFAULT_APPEARANCE,
} from "@/features/notch/state/appearance";

export type NotchTab = "home" | "shelf" | "timer";
export type Activity = "media" | "timer" | "idle";

export type NotchState = {
  isOpen: boolean;
  tab: NotchTab;
  isPlaying: boolean;
  countdown: { isPaused: boolean } | null;
  hasJoinedMeeting: boolean;
  appearance: Appearance;
  announcement: string;
};

export const INITIAL_STATE: NotchState = {
  isOpen: false,
  tab: "home",
  isPlaying: true,
  countdown: null,
  hasJoinedMeeting: false,
  appearance: DEFAULT_APPEARANCE,
  announcement: "",
};

export type NotchAction =
  | { type: "open"; tab?: NotchTab }
  | { type: "close" }
  | { type: "selectTab"; tab: NotchTab }
  | { type: "togglePlaying" }
  | { type: "startTimer" }
  | { type: "toggleTimer" }
  | { type: "stopTimer" }
  | { type: "finishTimer" }
  | { type: "joinMeeting" };

export function activityOf(state: NotchState): Activity {
  if (state.countdown) return "timer";
  return state.isPlaying ? "media" : "idle";
}

export function notchReducer(
  state: NotchState,
  action: NotchAction,
): NotchState {
  switch (action.type) {
    case "open":
      if (state.isOpen && (action.tab ?? state.tab) === state.tab) return state;
      return { ...state, isOpen: true, tab: action.tab ?? state.tab };
    case "close":
      return state.isOpen ? { ...state, isOpen: false } : state;
    case "selectTab":
      return { ...state, tab: action.tab };
    case "togglePlaying":
      return { ...state, isPlaying: !state.isPlaying };
    case "startTimer":
      return { ...state, countdown: { isPaused: false } };
    case "toggleTimer":
      return {
        ...state,
        countdown: state.countdown && { isPaused: !state.countdown.isPaused },
      };
    case "stopTimer":
      return { ...state, countdown: null };
    case "finishTimer":
      return { ...state, countdown: null, announcement: "Time's up" };
    case "joinMeeting":
      return { ...state, hasJoinedMeeting: true };
  }
}
