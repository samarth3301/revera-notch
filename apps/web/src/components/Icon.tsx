import type { ReactNode } from "react";

const stroke = {
  fill: "none",
  stroke: "currentColor",
  strokeWidth: 1.7,
  strokeLinecap: "round",
} as const;

const speaker = (
  <path d="M9.2 4.3v11.4c0 .6-.7.9-1.1.5L5 13.2H2.9c-.5 0-.9-.4-.9-.9V7.7c0-.5.4-.9.9-.9H5l3.1-3c.4-.4 1.1-.1 1.1.5Z" />
);

const ICONS = {
  home: (
    <path d="M10 2.6 2.4 9.2c-.6.5-.2 1.4.5 1.4H4v5.2c0 .7.5 1.2 1.2 1.2h3v-4.2h3.6V17h3c.7 0 1.2-.5 1.2-1.2v-5.2h1.1c.7 0 1.1-.9.5-1.4Z" />
  ),
  shelf: (
    <path d="M5 4h10c.6 0 1.1.4 1.3 1l1.7 5.6v4c0 .8-.6 1.4-1.4 1.4H3.4c-.8 0-1.4-.6-1.4-1.4v-4L3.7 5C3.9 4.4 4.4 4 5 4Zm.5 1.6-1.5 5h3c.4 0 .7.3.8.7a2.3 2.3 0 0 0 4.4 0c.1-.4.4-.7.8-.7h3l-1.5-5Z" />
  ),
  timer: (
    <path {...stroke} d="M10 3a7 7 0 1 1-5.6 2.8M7.2 7.2l3.1 3M10 3v2.6" />
  ),
  battery: (
    <path d="M5 5h14a3 3 0 0 1 3 3v4a3 3 0 0 1-3 3H5a3 3 0 0 1-3-3V8a3 3 0 0 1 3-3Zm18.5 3.2h.5a1 1 0 0 1 1 1v1.6a1 1 0 0 1-1 1h-.5Z" />
  ),
  restart: (
    <path d="M10 5.2v9.6c0 .5-.5.8-.9.5l-6.7-4.8a.6.6 0 0 1 0-1l6.7-4.8c.4-.3.9 0 .9.5Zm8 0v9.6c0 .5-.5.8-.9.5l-6.7-4.8a.6.6 0 0 1 0-1l6.7-4.8c.4-.3.9 0 .9.5Z" />
  ),
  forward: (
    <path d="M10 5.2v9.6c0 .5.5.8.9.5l6.7-4.8a.6.6 0 0 0 0-1l-6.7-4.8c-.4-.3-.9 0-.9.5Zm-8 0v9.6c0 .5.5.8.9.5l6.7-4.8a.6.6 0 0 0 0-1L2.9 4.7c-.4-.3-.9 0-.9.5Z" />
  ),
  pause: (
    <path d="M6 3.5h1.6a1 1 0 0 1 1 1v11a1 1 0 0 1-1 1H6a1 1 0 0 1-1-1v-11a1 1 0 0 1 1-1Zm6.4 0H14a1 1 0 0 1 1 1v11a1 1 0 0 1-1 1h-1.6a1 1 0 0 1-1-1v-11a1 1 0 0 1 1-1Z" />
  ),
  play: (
    <path d="M6 4.2v11.6c0 .7.7 1.1 1.3.7l9-5.8a.8.8 0 0 0 0-1.4l-9-5.8c-.6-.4-1.3 0-1.3.7Z" />
  ),
  sound: (
    <>
      {speaker}
      <path
        {...stroke}
        d="M12 7.4a3.7 3.7 0 0 1 0 5.2M14.3 5.2a6.8 6.8 0 0 1 0 9.6"
      />
    </>
  ),
  mute: (
    <>
      {speaker}
      <path {...stroke} d="m12.5 8 4 4m0-4-4 4" />
    </>
  ),
} satisfies Record<string, ReactNode>;

export type IconName = keyof typeof ICONS;

export function Icon({
  name,
  className = "",
}: {
  name: IconName;
  className?: string;
}) {
  return (
    <svg
      className={`icon ${className}`}
      viewBox={name === "battery" ? "0 0 26 20" : "0 0 20 20"}
      aria-hidden="true"
    >
      {ICONS[name]}
    </svg>
  );
}
