import { useNotchActions } from "@/features/notch/state/NotchProvider";
import type { NotchState } from "@/features/notch/state/notch-state";
import { Panel } from "./Panel";

const PRESETS = [5, 15, 25, 50];
const EXTENSION_SECONDS = 5 * 60;

type TimerPanelProps = {
  isActive: boolean;
  countdown: NotchState["countdown"];
};

export function TimerPanel({ isActive, countdown }: TimerPanelProps) {
  const { dispatch, clocks, startTimer } = useNotchActions();

  const extend = () => {
    clocks.current.timerDuration += EXTENSION_SECONDS;
    clocks.current.timerRemaining += EXTENSION_SECONDS;
  };

  return (
    <Panel tab="timer" isActive={isActive}>
      {countdown ? (
        <div className="running">
          <output className="count countdown" aria-live="off" />
          <div>
            <button
              type="button"
              className="pill"
              onClick={() => dispatch({ type: "toggleTimer" })}
            >
              {countdown.isPaused ? "Resume" : "Pause"}
            </button>
            <button type="button" className="pill" onClick={extend}>
              Add 5 min
            </button>
            <button
              type="button"
              className="pill"
              onClick={() => dispatch({ type: "stopTimer" })}
            >
              Stop
            </button>
          </div>
        </div>
      ) : (
        <div className="presets">
          <span>Start a timer</span>
          <div>
            {PRESETS.map((minutes) => (
              <button
                key={minutes}
                type="button"
                onClick={() => startTimer(minutes)}
              >
                <b>{minutes}</b>min
              </button>
            ))}
          </div>
        </div>
      )}
    </Panel>
  );
}
