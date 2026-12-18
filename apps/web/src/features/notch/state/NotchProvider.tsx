"use client";

import {
  createContext,
  type Dispatch,
  type ReactNode,
  type RefObject,
  useContext,
  useMemo,
  useReducer,
  useRef,
} from "react";
import { TRACK } from "@/features/notch/demo-data";
import {
  INITIAL_STATE,
  type NotchAction,
  type NotchState,
  notchReducer,
} from "@/features/notch/state/notch-state";

/** Values that change on every frame, kept out of React state. */
export type NotchClocks = {
  trackPosition: number;
  timerDuration: number;
  timerRemaining: number;
};

type NotchActions = {
  dispatch: Dispatch<NotchAction>;
  clocks: RefObject<NotchClocks>;
  notchRef: RefObject<HTMLElement | null>;
  startTimer: (minutes: number) => void;
};

const NotchStateContext = createContext<NotchState | null>(null);
const NotchActionsContext = createContext<NotchActions | null>(null);

export function NotchProvider({ children }: { children: ReactNode }) {
  const [state, dispatch] = useReducer(notchReducer, INITIAL_STATE);
  const notchRef = useRef<HTMLElement>(null);
  const clocks = useRef<NotchClocks>({
    trackPosition: TRACK.duration * 0.3,
    timerDuration: 0,
    timerRemaining: 0,
  });

  const actions = useMemo(
    () => ({
      dispatch,
      clocks,
      notchRef,
      startTimer(minutes: number) {
        clocks.current.timerDuration = minutes * 60;
        clocks.current.timerRemaining = minutes * 60;
        dispatch({ type: "startTimer" });
      },
    }),
    [],
  );

  return (
    <NotchActionsContext value={actions}>
      <NotchStateContext value={state}>{children}</NotchStateContext>
    </NotchActionsContext>
  );
}

export function useNotchActions() {
  const value = useContext(NotchActionsContext);
  if (!value) throw new Error("useNotchActions needs a NotchProvider above it");
  return value;
}

export function useNotchState() {
  const value = useContext(NotchStateContext);
  if (!value) throw new Error("useNotchState needs a NotchProvider above it");
  return value;
}

export function useNotch() {
  return { ...useNotchActions(), state: useNotchState() };
}
