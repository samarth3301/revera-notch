"use client";

import {
  createContext,
  type Dispatch,
  type ReactNode,
  type RefObject,
  useContext,
  useEffect,
  useMemo,
  useReducer,
  useRef,
} from "react";
import {
  INITIAL_STATE,
  type NotchAction,
  type NotchState,
  notchReducer,
} from "@/features/notch/state/notch-state";
import { TRACK } from "@/features/scenes/demo-data";

/** Values that change on every frame, kept out of React state. */
export type NotchClocks = {
  trackPosition: number;
  timerDuration: number;
  timerRemaining: number;
};

type NotchContextValue = {
  state: NotchState;
  dispatch: Dispatch<NotchAction>;
  clocks: RefObject<NotchClocks>;
  notchRef: RefObject<HTMLElement | null>;
  startTimer: (minutes: number) => void;
};

const NotchContext = createContext<NotchContextValue | null>(null);

const VOLUME_VISIBLE_MS = 1800;

export function NotchProvider({ children }: { children: ReactNode }) {
  const [state, dispatch] = useReducer(notchReducer, INITIAL_STATE);
  const notchRef = useRef<HTMLElement>(null);
  const clocks = useRef<NotchClocks>({
    trackPosition: TRACK.duration * 0.3,
    timerDuration: 0,
    timerRemaining: 0,
  });

  useEffect(() => {
    if (state.volume === null) return;
    const timeout = setTimeout(
      () => dispatch({ type: "hideVolume" }),
      VOLUME_VISIBLE_MS,
    );
    return () => clearTimeout(timeout);
  }, [state.volume]);

  const value = useMemo(
    () => ({
      state,
      dispatch,
      clocks,
      notchRef,
      startTimer(minutes: number) {
        clocks.current.timerDuration = minutes * 60;
        clocks.current.timerRemaining = minutes * 60;
        dispatch({ type: "startTimer" });
      },
    }),
    [state],
  );

  return <NotchContext value={value}>{children}</NotchContext>;
}

export function useNotch() {
  const value = useContext(NotchContext);
  if (!value) throw new Error("useNotch needs a NotchProvider above it");
  return value;
}
