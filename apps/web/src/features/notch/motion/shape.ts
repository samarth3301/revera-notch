import {
  activityOf,
  type NotchState,
} from "@/features/notch/state/notch-state";

/** Everything about the notch that the spring animates. */
export type Shape = {
  width: number;
  height: number;
  radius: number;
  flare: number;
  openness: number;
};

const WING_WIDTHS = { media: 42, timer: 52, idle: 0 };

export const wingWidth = (state: NotchState) => WING_WIDTHS[activityOf(state)];

export function targetShape(state: NotchState): Shape {
  const available = document.documentElement.clientWidth;
  const { openWidth, openHeight, openCornerRadius } = state.appearance;
  if (state.isOpen) {
    return {
      width: Math.min(openWidth, available - 36),
      height: openHeight,
      radius: openCornerRadius,
      flare: 12,
      openness: 1,
    };
  }
  const hardwareWidth = available < 500 ? 110 : 190;
  return {
    width: hardwareWidth + wingWidth(state) * 2,
    height: 38,
    radius: 11,
    flare: 6,
    openness: 0,
  };
}

/** The black outline: flared at the top of the screen, rounded at the bottom. */
export function outlinePath({ width, height, radius, flare }: Shape) {
  const outer = width + flare * 2;
  const right = outer - flare;
  const corner = Math.min(radius, height - flare);
  return `M0 0Q${flare} 0 ${flare} ${flare}V${height - corner}Q${flare} ${height} ${flare + corner} ${height}H${right - corner}Q${right} ${height} ${right} ${height - corner}V${flare}Q${right} 0 ${outer} 0Z`;
}

/** The bottom edge of the outline, from corner to corner. */
export function edgePath(shape: Shape, thickness: number) {
  const { width, height, radius, flare } = shape;
  const right = width + flare;
  const corner = Math.min(radius, height - flare);
  const inset = thickness / 2;
  const bottom = height - inset;
  return `M${flare + inset} ${height - corner}Q${flare + inset} ${bottom} ${flare + corner} ${bottom}H${right - corner}Q${right - inset} ${bottom} ${right - inset} ${height - corner}`;
}
