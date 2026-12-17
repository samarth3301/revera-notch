import { Scene } from "./Scene";

export function HeroScene() {
  return (
    <Scene scene="hero" id="top" className="hero">
      <div className="copy">
        <h1>Your notch has an edge.</h1>
        <p>
          Revera puts music, meetings, files and timers in the MacBook notch,
          and turns its bottom edge into a gauge you can read at a glance.
        </p>
        <div className="actions">
          <a className="button" href="#install">
            Install Revera
          </a>
          <a className="quiet" href="#day">
            See a day with it
          </a>
        </div>
      </div>
      <p className="hint">
        The notch at the top of this page works. Point at it, or just scroll and
        watch its edge.
      </p>
    </Scene>
  );
}
