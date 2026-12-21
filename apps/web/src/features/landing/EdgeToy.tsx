"use client";

import { type CSSProperties, useState } from "react";

const MODES = [
  { id: "music", label: "Song", color: "#FFD84D", note: "1:12 of 3:24" },
  { id: "timer", label: "Timer", color: "#FF9F43", note: "18 min left" },
  { id: "battery", label: "Battery", color: "#7BE0A6", note: "80%, charging" },
  { id: "volume", label: "Volume", color: "#C7B2FF", note: "Volume 62%" },
];

export function EdgeToy() {
  const [mode, setMode] = useState(MODES[0]);
  const [fill, setFill] = useState(36);

  return (
    <div
      className="toy"
      style={{ "--c": mode.color, "--fill": `${fill}%` } as CSSProperties}
    >
      <div className="toy-notch" key={mode.id}>
        <i />
      </div>
      <p className="toy-note">{mode.note}</p>
      <input
        className="toy-range"
        type="range"
        min={0}
        max={100}
        value={fill}
        onChange={(event) => setFill(Number(event.target.value))}
        aria-label={`${mode.label} level`}
      />
      <fieldset className="toy-modes" aria-label="Edge shows">
        {MODES.map((item) => (
          <button
            key={item.id}
            type="button"
            aria-pressed={item.id === mode.id}
            style={{ "--c": item.color } as CSSProperties}
            onClick={() => setMode(item)}
          >
            {item.label}
          </button>
        ))}
      </fieldset>
    </div>
  );
}
