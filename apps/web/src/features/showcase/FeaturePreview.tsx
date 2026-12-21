import { Icon } from "@/components/Icon";
import { AGENDA, TRACK } from "@/features/notch/demo-data";
import type { StoryFeature } from "@/features/story/story-features";

function Bar({ value }: { value: number }) {
  return (
    <span className="pv-bar">
      <span className="pv-bar-fill" style={{ width: `${value * 100}%` }} />
    </span>
  );
}

const SHELF_FILES = ["Invoice 204.pdf", "sunset.jpg", "notes.md"];

export function FeaturePreview({ feature }: { feature: StoryFeature }) {
  return (
    <div className="pv" data-feature={feature.id}>
      {feature.id === "music" && (
        <div className="pv-music">
          <span className="pv-art" />
          <div className="pv-music-main">
            <div className="pv-track">
              <b>{TRACK.title}</b>
              <span>{TRACK.artist}</span>
            </div>
            <div className="pv-controls">
              <Icon name="restart" />
              <Icon name="pause" />
              <Icon name="forward" />
            </div>
            <div className="pv-progress">
              <span>1:12</span>
              <Bar value={0.35} />
              <span>3:24</span>
            </div>
          </div>
        </div>
      )}

      {feature.id === "calendar" && (
        <div className="pv-calendar">
          <div className="pv-date">
            <span>Fri</span>
            <b>18</b>
          </div>
          <ul className="pv-agenda">
            {AGENDA.map((item) => (
              <li key={item.title}>
                <i style={{ background: item.color }} />
                <span>
                  <b>{item.title}</b>
                  {item.when}
                </span>
                {item.isMeeting && (
                  <button type="button" className="pv-join">
                    Join
                  </button>
                )}
              </li>
            ))}
          </ul>
        </div>
      )}

      {feature.id === "shelf" && (
        <div className="pv-shelf">
          {SHELF_FILES.map((name) => (
            <span key={name} className="pv-file">
              <Icon name="shelf" />
              {name}
            </span>
          ))}
        </div>
      )}

      {feature.id === "timer" && (
        <div className="pv-timer">
          <b>24:59</b>
          <Bar value={0.58} />
          <span>Focus</span>
        </div>
      )}

      {feature.id === "hud" && (
        <div className="pv-hud">
          <div className="pv-hud-row">
            <Icon name="sound" />
            <Bar value={0.62} />
            <span>62%</span>
          </div>
          <div className="pv-hud-row">
            <Icon name="sun" />
            <Bar value={0.8} />
            <span>80%</span>
          </div>
        </div>
      )}

      {feature.id === "battery" && (
        <div className="pv-battery">
          <Icon name="battery" />
          <b>80%</b>
          <span className="pv-charging">Charging</span>
        </div>
      )}

      {feature.id === "mirror" && (
        <div className="pv-mirror">
          <span className="pv-cam">
            <Icon name="camera" />
          </span>
          <span>Camera preview</span>
        </div>
      )}
    </div>
  );
}
