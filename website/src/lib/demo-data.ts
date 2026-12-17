export type DemoFile = { name: string; kind: "image" | "pdf" | "text" };

export const DEMO_FILES: DemoFile[] = [
  { name: "Ridge line.png", kind: "image" },
  { name: "Invoice 204.pdf", kind: "pdf" },
  { name: "Field notes.txt", kind: "text" },
];

export const TRACK = {
  title: "Slow Ridge",
  artist: "Paper Lanterns",
  duration: 204,
};

export type AgendaEntry = {
  title: string;
  when: string;
  color: string;
  isMeeting?: boolean;
};

export const DAY_AGENDA: AgendaEntry[] = [
  { title: "Standup", when: "In 2 min", color: "#7cc4ff", isMeeting: true },
  { title: "Lunch with Asha", when: "12:30", color: "#ffb36b" },
];

export const EVENING_AGENDA: AgendaEntry[] = [
  { title: "Trail run", when: "Saturday, 07:00", color: "#8fe3b0" },
  { title: "Call home", when: "Saturday, 11:00", color: "#c4a6ff" },
];
