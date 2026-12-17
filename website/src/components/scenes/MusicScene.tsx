import { Scene } from "./Scene";

export function MusicScene() {
  return (
    <Scene scene="music">
      <div className="copy">
        <h2>The edge is the scrubber.</h2>
        <p>
          Drag along the bottom of the notch to move through the song. It works
          with Spotify, Apple Music, a browser tab, or anything else macOS lists
          under Now Playing, and takes its color from the cover.
        </p>
      </div>
    </Scene>
  );
}
