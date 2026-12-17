"use client";

import { useNotchActions } from "@/features/notch/state/NotchProvider";
import { Scene } from "./Scene";

export function TimerScene() {
  const { startTimer } = useNotchActions();
  return (
    <Scene scene="timer" className="right">
      <div className="copy">
        <h2>Start a timer. Then forget it's there.</h2>
        <p>
          The countdown sits beside the closed notch, and the edge fills as it
          runs. You can tell how far along you are without reading a number.
        </p>
        <div className="choices">
          <button
            type="button"
            className="button"
            onClick={() => startTimer(25)}
          >
            Start 25 minutes
          </button>
          <button
            type="button"
            className="button ghost"
            onClick={() => startTimer(0.1)}
          >
            Start 6 seconds
          </button>
        </div>
      </div>
    </Scene>
  );
}
