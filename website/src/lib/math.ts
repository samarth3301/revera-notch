export const clamp = (value: number, low: number, high: number) =>
  Math.min(Math.max(value, low), high);

export const mix = (from: number, to: number, amount: number) =>
  from + (to - from) * amount;

export function formatClock(seconds: number) {
  const total = Math.ceil(seconds);
  return `${Math.floor(total / 60)}:${String(total % 60).padStart(2, "0")}`;
}
