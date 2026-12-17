import type { CSSProperties } from "react";
import { Icon } from "@/components/Icon";
import { useNotch } from "@/features/notch/state/NotchProvider";
import { DAY_AGENDA, EVENING_AGENDA, TRACK } from "@/features/scenes/demo-data";
import { isEvening, SCENES } from "@/features/scenes/scenes";
import { Panel } from "./Panel";

export function HomePanel({ isActive }: { isActive: boolean }) {
  return (
    <Panel tab="home" isActive={isActive}>
      <Player />
      <Agenda />
    </Panel>
  );
}

function Player() {
  const { state, dispatch, clocks } = useNotch();
  const moveTo = (position: number) => {
    clocks.current.trackPosition = position % TRACK.duration;
  };
  return (
    <div className="player">
      <i className="art-slot" data-slot="open" />
      <div className="track">
        <strong>{TRACK.title}</strong>
        <span>{TRACK.artist}</span>
        <div className="controls">
          <button
            type="button"
            aria-label="Restart track"
            onClick={() => moveTo(0)}
          >
            <Icon name="restart" />
          </button>
          <button
            type="button"
            aria-label={state.isPlaying ? "Pause" : "Play"}
            onClick={() => dispatch({ type: "togglePlaying" })}
          >
            <Icon className="big" name={state.isPlaying ? "pause" : "play"} />
          </button>
          <button
            type="button"
            aria-label="Skip 15 seconds"
            onClick={() => moveTo(clocks.current.trackPosition + 15)}
          >
            <Icon name="forward" />
          </button>
        </div>
      </div>
    </div>
  );
}

function Agenda() {
  const { state, dispatch } = useNotch();
  const entries = isEvening(SCENES[state.scene].sky)
    ? EVENING_AGENDA
    : DAY_AGENDA;
  const hasJoined = state.hasJoinedMeeting;
  return (
    <div className="agenda">
      <div className="date">
        <span>Fri</span>
        <b>18</b>
      </div>
      <ul>
        {entries.map(({ title, when, color, isMeeting }) => (
          <li key={title} style={{ "--c": color } as CSSProperties}>
            <div>
              <b>{title}</b>
              <span>{isMeeting && hasJoined ? "Until 10:15" : when}</span>
            </div>
            {isMeeting && (
              <button
                type="button"
                className="pill light"
                onClick={() => dispatch({ type: "joinMeeting" })}
              >
                {hasJoined ? "Joined" : "Join"}
              </button>
            )}
          </li>
        ))}
      </ul>
    </div>
  );
}
