"use client";

import { type PointerEvent, useRef, useState } from "react";
import {
  useNotchActions,
  useNotchState,
} from "@/features/notch/state/NotchProvider";
import { DEMO_FILES, type DemoFile } from "@/features/scenes/demo-data";
import { Scene } from "./Scene";

const DRAG_THRESHOLD = 5;
const DROP_MARGIN = 40;

export function ShelfScene() {
  const { shelf } = useNotchState();
  return (
    <Scene scene="shelf" className="right">
      <div className="copy">
        <h2>Park files while you find where they go.</h2>
        <p>
          Drag one of these to the notch. It stays on the shelf until you drag
          it out, open it, or send everything with AirDrop. Revera keeps a
          reference, so your file never moves.
        </p>
        <ul className="desktop-files">
          {DEMO_FILES.map((file) => (
            <li key={file.name}>
              <DraggableFile
                file={file}
                isShelved={shelf.some(({ name }) => name === file.name)}
              />
            </li>
          ))}
        </ul>
      </div>
    </Scene>
  );
}

type DraggableFileProps = { file: DemoFile; isShelved: boolean };

function DraggableFile({ file, isShelved }: DraggableFileProps) {
  const { dispatch, notchRef } = useNotchActions();
  const [offset, setOffset] = useState<{ x: number; y: number } | null>(null);
  const start = useRef<{ x: number; y: number } | null>(null);
  const wasDragged = useRef(false);

  const isOverNotch = ({ clientX, clientY }: PointerEvent) => {
    const area = notchRef.current?.getBoundingClientRect();
    return (
      area !== undefined &&
      clientX > area.left - DROP_MARGIN &&
      clientX < area.right + DROP_MARGIN &&
      clientY < area.bottom + DROP_MARGIN
    );
  };

  const endDrag = () => {
    start.current = null;
    setOffset(null);
    dispatch({ type: "dragFile", isDragging: false });
  };

  const onPointerDown = (event: PointerEvent<HTMLButtonElement>) => {
    if (event.button !== 0) return;
    wasDragged.current = false;
    start.current = { x: event.clientX, y: event.clientY };
    event.currentTarget.setPointerCapture(event.pointerId);
  };

  const onPointerMove = (event: PointerEvent) => {
    if (!start.current) return;
    const x = event.clientX - start.current.x;
    const y = event.clientY - start.current.y;
    if (!wasDragged.current) {
      if (Math.hypot(x, y) < DRAG_THRESHOLD) return;
      wasDragged.current = true;
      dispatch({ type: "dragFile", isDragging: true });
    }
    setOffset({ x, y });
    if (isOverNotch(event)) dispatch({ type: "open", tab: "shelf" });
  };

  const onPointerUp = (event: PointerEvent) => {
    if (!start.current) return;
    endDrag();
    if (wasDragged.current && isOverNotch(event)) {
      dispatch({ type: "shelve", file });
    }
  };

  return (
    <button
      type="button"
      className={`file kind-${file.kind} ${offset ? "lifted" : ""}`}
      aria-label={`Put ${file.name} on the shelf`}
      style={{
        transform: offset
          ? `translate(${offset.x}px, ${offset.y}px) rotate(-3deg)`
          : undefined,
        visibility: isShelved ? "hidden" : undefined,
      }}
      onPointerDown={onPointerDown}
      onPointerMove={onPointerMove}
      onPointerUp={onPointerUp}
      onPointerCancel={endDrag}
      onClick={() => {
        if (!wasDragged.current) dispatch({ type: "shelve", file });
        wasDragged.current = false;
      }}
    >
      <span className="thumb" />
      {file.name}
    </button>
  );
}
