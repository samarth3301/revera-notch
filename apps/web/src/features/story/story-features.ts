export type StoryFeature = {
  id: "music" | "calendar" | "shelf" | "timer" | "hud" | "battery" | "mirror";
  name: string;
  title: string;
  detail: string;
  accent: string;
};

export const STORY_FEATURES: StoryFeature[] = [
  {
    id: "music",
    name: "Now playing",
    title: "Your music, one hover away.",
    detail:
      "Artwork, controls and a progress line along the notch's edge that you drag to seek. Works with Music, Spotify and anything that plays.",
    accent: "#FFC861",
  },
  {
    id: "calendar",
    name: "Calendar",
    title: "Never late to standup again.",
    detail:
      "Today's events and reminders, with a Join button the moment a video call is about to start.",
    accent: "#7CC4FF",
  },
  {
    id: "shelf",
    name: "Shelf",
    title: "A pocket for your files.",
    detail:
      "Drop files on the notch while you move between apps, then drag them out wherever they need to go.",
    accent: "#8FE3B0",
  },
  {
    id: "timer",
    name: "Timer",
    title: "Focus, with the clock in sight.",
    detail:
      "Start a countdown and it keeps ticking beside the closed notch, filling its edge as time runs out.",
    accent: "#FFB36B",
  },
  {
    id: "hud",
    name: "Volume and brightness",
    title: "The overlay that stays out of the way.",
    detail:
      "A slim indicator in the notch replaces the big square in the middle of your screen.",
    accent: "#FFFFFF",
  },
  {
    id: "battery",
    name: "Battery",
    title: "Know when to plug in.",
    detail:
      "Charging, full and low battery, shown right where you are already looking.",
    accent: "#6BE38A",
  },
  {
    id: "mirror",
    name: "Mirror",
    title: "Check your hair before the call.",
    detail:
      "A quick camera preview that opens with a hover and turns the camera off when you leave.",
    accent: "#C4A6FF",
  },
];
