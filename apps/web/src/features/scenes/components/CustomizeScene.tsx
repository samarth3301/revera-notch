"use client";

import { type CSSProperties, useState } from "react";
import {
  DEFAULT_APPEARANCE,
  parseAppearance,
  serializeAppearance,
} from "@/features/notch/state/appearance";
import { useNotch } from "@/features/notch/state/NotchProvider";
import { Scene } from "./Scene";

const SWATCHES = [
  { name: "Amber", hex: "#FFC861" },
  { name: "Rose", hex: "#FF8FB1" },
  { name: "Sky", hex: "#9AD1FF" },
  { name: "Mint", hex: "#8FE3B0" },
  { name: "Violet", hex: "#C4A6FF" },
];

export function CustomizeScene() {
  const { state, dispatch } = useNotch();
  const [text, setText] = useState(() =>
    serializeAppearance(DEFAULT_APPEARANCE),
  );
  const result = parseAppearance(text);

  const edit = (next: string) => {
    setText(next);
    const parsed = parseAppearance(next);
    if (parsed.ok) {
      dispatch({ type: "setAppearance", appearance: parsed.appearance });
    }
  };

  return (
    <Scene scene="customize" id="customize" className="customize">
      <div className="copy">
        <h2>Change anything. Keep it in one file.</h2>
        <p>
          Every setting has a control in the app and a line in{" "}
          <code>settings.json</code>. Edit this one and look up.
        </p>
        <fieldset className="swatches" aria-label="Accent color">
          {SWATCHES.map(({ name, hex }) => (
            <button
              key={hex}
              type="button"
              aria-label={name}
              aria-pressed={state.appearance.accentHex === hex}
              style={{ "--c": hex } as CSSProperties}
              onClick={() =>
                edit(
                  serializeAppearance({ ...state.appearance, accentHex: hex }),
                )
              }
            />
          ))}
        </fieldset>
      </div>
      <div className="editor">
        <div className="editor-title">
          <span>settings.json</span>
          <output className={`editor-status ${result.ok ? "" : "bad"}`}>
            {result.ok ? "Saved" : result.message}
          </output>
        </div>
        <textarea
          aria-label="Edit settings.json"
          spellCheck={false}
          autoCapitalize="off"
          autoComplete="off"
          value={text}
          onChange={(event) => edit(event.target.value)}
        />
      </div>
    </Scene>
  );
}
