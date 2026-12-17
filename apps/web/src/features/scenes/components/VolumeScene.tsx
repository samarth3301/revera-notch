"use client";

import { type CSSProperties, useState } from "react";
import { Icon } from "@/components/Icon";
import { useNotchActions } from "@/features/notch/state/NotchProvider";
import { Scene } from "./Scene";

export function VolumeScene() {
  const { dispatch } = useNotchActions();
  const [volume, setVolume] = useState(62);

  const changeVolume = (percent: number) => {
    setVolume(percent);
    dispatch({ type: "showVolume", percent });
  };

  return (
    <Scene scene="volume" className="right">
      <div className="copy">
        <h2>Volume, without the box in the middle of your screen.</h2>
        <p>
          Volume, brightness, charging and new headphones all show on the same
          edge. Revera can also stand in for the macOS display, if you let it.
        </p>
        <div className="volume">
          <Icon name={volume === 0 ? "mute" : "sound"} />
          <input
            type="range"
            min="0"
            max="100"
            value={volume}
            aria-label="Demo volume"
            style={{ "--v": `${volume}%` } as CSSProperties}
            onChange={(event) => changeVolume(Number(event.target.value))}
          />
        </div>
      </div>
    </Scene>
  );
}
