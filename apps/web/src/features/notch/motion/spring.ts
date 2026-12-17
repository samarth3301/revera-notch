import type { Shape } from "./shape";

const OPENING = { stiffness: 260, damping: 25 };
const CLOSING = { stiffness: 340, damping: 34 };
const MAX_STEP = 0.004;
const SETTLED = 0.0005;

/** A damped spring that carries its speed over when the target changes midway. */
export class ShapeSpring {
  private current: Shape | null = null;
  private velocity: Shape = {
    width: 0,
    height: 0,
    radius: 0,
    flare: 0,
    openness: 0,
  };

  advance(target: Shape, elapsed: number, isOpening: boolean): Shape {
    if (!this.current) return this.jumpTo(target);
    const { stiffness, damping } = isOpening ? OPENING : CLOSING;
    const steps = Math.max(1, Math.ceil(elapsed / MAX_STEP));
    const step = elapsed / steps;
    const next = { ...this.current };
    for (let index = 0; index < steps; index++) {
      for (const key of Object.keys(next) as (keyof Shape)[]) {
        const pull = (target[key] - next[key]) * stiffness;
        this.velocity[key] += (pull - this.velocity[key] * damping) * step;
        next[key] += this.velocity[key] * step;
      }
    }
    const isSettled = (Object.keys(next) as (keyof Shape)[]).every(
      (key) =>
        Math.abs(target[key] - next[key]) < SETTLED &&
        Math.abs(this.velocity[key]) < SETTLED * 10,
    );
    if (isSettled) return this.jumpTo(target);
    this.current = next;
    return next;
  }

  jumpTo(target: Shape): Shape {
    this.current = target;
    for (const key of Object.keys(this.velocity) as (keyof Shape)[]) {
      this.velocity[key] = 0;
    }
    return target;
  }
}
