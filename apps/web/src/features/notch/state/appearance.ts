const BACKDROPS = ["black", "tinted", "artwork"] as const;
const FONT_DESIGNS = ["standard", "rounded", "serif", "monospaced"] as const;

export type Appearance = {
  accentHex: string;
  backdrop: (typeof BACKDROPS)[number];
  edgeThickness: number;
  openWidth: number;
  openHeight: number;
  openCornerRadius: number;
  fontDesign: (typeof FONT_DESIGNS)[number];
};

export const DEFAULT_APPEARANCE: Appearance = {
  accentHex: "#FFC861",
  backdrop: "tinted",
  edgeThickness: 2.5,
  openWidth: 600,
  openHeight: 190,
  openCornerRadius: 26,
  fontDesign: "standard",
};
