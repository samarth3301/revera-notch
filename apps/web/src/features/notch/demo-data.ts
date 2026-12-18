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

export const AGENDA: AgendaEntry[] = [
  { title: "Standup", when: "In 2 min", color: "#7cc4ff", isMeeting: true },
  { title: "Lunch with Asha", when: "12:30", color: "#ffb36b" },
];
