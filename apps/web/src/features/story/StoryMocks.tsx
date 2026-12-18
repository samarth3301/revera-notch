import type { CSSProperties } from "react";
import { Icon } from "@/components/Icon";
import type { StoryFeature } from "./story-features";

export function StoryMock({ id }: { id: StoryFeature["id"] }) {
  switch (id) {
    case "music":
      return <MusicMock />;
    case "calendar":
      return <CalendarMock />;
    case "shelf":
      return <ShelfMock />;
    case "timer":
      return <TimerMock />;
    case "hud":
      return <HudMock />;
    case "battery":
      return <BatteryMock />;
    case "mirror":
      return <MirrorMock />;
  }
}

function MusicMock() {
  return (
    <div className="mock music-mock">
      <div className="cover" />
      <div className="music-info">
        <strong>Slow Ridge</strong>
        <span>Paper Lanterns</span>
        <div className="music-controls">
          <Icon name="restart" />
          <Icon className="big" name="pause" />
          <Icon name="forward" />
        </div>
      </div>
      <div className="music-progress">
        <span>1:12</span>
        <i />
        <span>3:24</span>
      </div>
    </div>
  );
}

const EVENTS = [
  { title: "Standup", when: "In 2 min", color: "#7cc4ff", isNext: true },
  { title: "Design review", when: "11:30", color: "#c4a6ff" },
  { title: "Lunch with Asha", when: "12:30", color: "#ffb36b" },
];

function CalendarMock() {
  return (
    <div className="mock calendar-mock">
      <div className="day">
        <span>Fri</span>
        <b>18</b>
      </div>
      <ul>
        {EVENTS.map(({ title, when, color, isNext }) => (
          <li key={title} style={{ "--c": color } as CSSProperties}>
            <div>
              <b>{title}</b>
              <span>{when}</span>
            </div>
            {isNext && <span className="join">Join</span>}
          </li>
        ))}
      </ul>
    </div>
  );
}

const FILES = [
  { name: "Ridge line.png", kind: "image" },
  { name: "Invoice 204.pdf", kind: "pdf" },
  { name: "Field notes.txt", kind: "text" },
];

function ShelfMock() {
  return (
    <div className="mock shelf-mock">
      {FILES.map(({ name, kind }, index) => (
        <figure
          key={name}
          className={`file kind-${kind}`}
          style={{ "--i": index } as CSSProperties}
        >
          <span className="thumb" />
          <figcaption>{name}</figcaption>
        </figure>
      ))}
    </div>
  );
}

function TimerMock() {
  return (
    <div className="mock timer-mock">
      <svg viewBox="0 0 120 120" aria-hidden="true">
        <circle className="ring-track" cx="60" cy="60" r="52" />
        <circle className="ring-fill" cx="60" cy="60" r="52" />
      </svg>
      <div className="timer-face">
        <b>24:59</b>
        <span>Deep work</span>
      </div>
    </div>
  );
}

function HudMock() {
  return (
    <div className="mock hud-mock">
      <div className="hud-row">
        <Icon name="sound" />
        <i style={{ "--level": 0.62 } as CSSProperties} />
        <span>62%</span>
      </div>
      <div className="hud-row">
        <Icon name="sun" />
        <i style={{ "--level": 0.8 } as CSSProperties} />
        <span>80%</span>
      </div>
    </div>
  );
}

function BatteryMock() {
  return (
    <div className="mock battery-mock">
      <div className="cell">
        <i />
      </div>
      <div>
        <b>Charging</b>
        <span>80%, full in 35 min</span>
      </div>
    </div>
  );
}

function MirrorMock() {
  return (
    <div className="mock mirror-mock">
      <div className="lens">
        <span className="face" />
      </div>
    </div>
  );
}
