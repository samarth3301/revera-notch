"use client";

import { type CSSProperties, useState } from "react";

export function BeforeAfter() {
  const [split, setSplit] = useState(50);

  return (
    <div className="ba" style={{ "--split": `${split}%` } as CSSProperties}>
      <div className="ba-pane before">
        <div className="ba-notch" />
        <p>Without Revera: 200 pixels of nothing.</p>
      </div>
      <div className="ba-pane after">
        <div className="ba-notch on">
          <span className="hd-art" />
          <b>Slow Ridge</b>
          <span className="hd-bars">
            <i />
            <i />
            <i />
            <i />
          </span>
          <i className="ba-edge" />
        </div>
        <p>With Revera: the most useful spot on your screen.</p>
      </div>
      <span className="ba-handle" aria-hidden="true" />
      <input
        type="range"
        min={0}
        max={100}
        value={split}
        onChange={(event) => setSplit(Number(event.target.value))}
        aria-label="Compare without and with Revera"
      />
    </div>
  );
}
