"use client";

import Image from "next/image";
import { type CSSProperties, useEffect, useState } from "react";

const SCENES = [
  {
    id: "music",
    caption: "Your song, without switching apps",
    left: <span className="hd-art" />,
    right: (
      <span className="hd-bars">
        <i />
        <i />
        <i />
        <i />
      </span>
    ),
    open: (
      <div className="hd-row">
        <span className="hd-art big" />
        <div className="hd-col">
          <b>Slow Ridge</b>
          <span>Paper Lanterns</span>
          <span className="hd-line">
            <i style={{ width: "38%" }} />
          </span>
        </div>
      </div>
    ),
    edge: "#FFD66B",
  },
  {
    id: "meeting",
    caption: "Your next call, one click from joining",
    left: <span className="hd-dot" style={{ background: "#7cc4ff" }} />,
    right: <span className="hd-text">2m</span>,
    open: (
      <div className="hd-row">
        <div className="hd-date">
          <span>Fri</span>
          <b>18</b>
        </div>
        <div className="hd-col">
          <b>Design standup</b>
          <span>Starts in 2 minutes</span>
        </div>
        <span className="hd-join">Join</span>
      </div>
    ),
    edge: "#7CC4FF",
  },
  {
    id: "timer",
    caption: "Your focus timer, always in sight",
    left: <span className="hd-dot" style={{ background: "#ffab70" }} />,
    right: <span className="hd-text">24:59</span>,
    open: (
      <div className="hd-row center">
        <b className="hd-clock">24:59</b>
        <span>Deep work</span>
      </div>
    ),
    edge: "#FFAB70",
  },
  {
    id: "shelf",
    caption: "Your files, parked till you need them",
    left: <span className="hd-dot" style={{ background: "#8ee6b8" }} />,
    right: <span className="hd-text">3</span>,
    open: (
      <div className="hd-row">
        {["Invoice.pdf", "sunset.jpg", "notes.md"].map((name) => (
          <span key={name} className="hd-file">
            {name}
          </span>
        ))}
      </div>
    ),
    edge: "#8EE6B8",
  },
];

export function HeroDemo() {
  const [index, setIndex] = useState(0);
  const [open, setOpen] = useState(false);

  useEffect(() => {
    if (window.matchMedia("(prefers-reduced-motion: reduce)").matches) return;
    let step = 0;
    const tick = window.setInterval(() => {
      step += 1;
      if (step % 2 === 1) setOpen(true);
      else {
        setOpen(false);
        setIndex((value) => (value + 1) % SCENES.length);
      }
    }, 1900);
    return () => window.clearInterval(tick);
  }, []);

  const scene = SCENES[index];

  return (
    <figure className="hd">
      <div className="hd-mac">
        <div className="hd-screen">
          <div className="hd-menubar">
            <span>
              <Image src="/logo.png" alt="" width={14} height={14} /> Finder
              File Edit View
            </span>
            <span>Fri 9:41</span>
          </div>
          <div
            className="hd-notch"
            data-open={open}
            style={{ "--edge": scene.edge } as CSSProperties}
          >
            <div className="hd-closed" key={`c-${scene.id}`}>
              {scene.left}
              {scene.right}
            </div>
            <div className="hd-open" key={`o-${scene.id}`}>
              {scene.open}
            </div>
            <i className="hd-edge" />
          </div>
          <div className="hd-windows" aria-hidden="true">
            <span />
            <span />
          </div>
        </div>
        <div className="hd-base" />
      </div>
      <figcaption>
        <span key={scene.id}>{scene.caption}</span>
        <span className="hd-dots">
          {SCENES.map((item, i) => (
            <button
              key={item.id}
              type="button"
              aria-label={item.caption}
              data-active={i === index}
              onClick={() => {
                setIndex(i);
                setOpen(true);
              }}
            />
          ))}
        </span>
      </figcaption>
    </figure>
  );
}
