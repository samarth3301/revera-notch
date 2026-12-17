import { clamp } from "@/lib/math";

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

/** Same limits as SettingsCodec.swift. */
const LIMITS = {
  edgeThickness: [1, 5],
  openWidth: [480, 900],
  openHeight: [170, 320],
  openCornerRadius: [8, 48],
} as const;

export const serializeAppearance = (appearance: Appearance) =>
  JSON.stringify({ appearance }, null, 2);

export type ParseResult =
  | { ok: true; appearance: Appearance }
  | { ok: false; message: string };

export function parseAppearance(text: string): ParseResult {
  let parsed: unknown;
  try {
    parsed = JSON.parse(text);
  } catch {
    return { ok: false, message: "Not valid JSON yet" };
  }
  const overrides = isRecord(parsed) ? parsed.appearance : undefined;
  const appearance = { ...DEFAULT_APPEARANCE };
  if (!isRecord(overrides)) return { ok: true, appearance };

  if ("accentHex" in overrides) {
    const { accentHex } = overrides;
    if (typeof accentHex !== "string" || !/^#[0-9a-f]{6}$/i.test(accentHex)) {
      return { ok: false, message: "accentHex needs a color such as #FF8FB1" };
    }
    appearance.accentHex = accentHex;
  }
  if ("backdrop" in overrides) {
    const backdrop = BACKDROPS.find((name) => name === overrides.backdrop);
    if (!backdrop) {
      return {
        ok: false,
        message: `backdrop can be ${BACKDROPS.join(", ")}`,
      };
    }
    appearance.backdrop = backdrop;
  }
  if ("fontDesign" in overrides) {
    const font = FONT_DESIGNS.find((name) => name === overrides.fontDesign);
    if (!font) {
      return {
        ok: false,
        message: `fontDesign can be ${FONT_DESIGNS.join(", ")}`,
      };
    }
    appearance.fontDesign = font;
  }
  for (const key of Object.keys(LIMITS) as (keyof typeof LIMITS)[]) {
    if (!(key in overrides)) continue;
    const value = overrides[key];
    if (typeof value !== "number") {
      return { ok: false, message: `${key} needs a number` };
    }
    const [low, high] = LIMITS[key];
    appearance[key] = clamp(value, low, high);
  }
  return { ok: true, appearance };
}

function isRecord(value: unknown): value is Record<string, unknown> {
  return typeof value === "object" && value !== null && !Array.isArray(value);
}
