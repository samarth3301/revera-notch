import { CopyButton } from "@/components/CopyButton";
import { Notch } from "@/features/notch/components/Notch";
import { NotchProvider } from "@/features/notch/state/NotchProvider";
import { REPOSITORY_URL } from "@/lib/links";

const FEATURES = [
  ["Music", "Artwork, controls and a progress line you can drag to seek."],
  ["Calendar", "Your next events, with a Join button for video calls."],
  ["Shelf", "Drop files on the notch and pick them up later."],
  ["Timer", "A countdown that stays visible while the notch is closed."],
  ["Volume and brightness", "A slim indicator in place of the system one."],
  ["Battery", "Charging and low battery, shown where you already look."],
  ["Mirror", "A quick camera check before a call."],
];

const SETTINGS_EXAMPLE = `{
  "appearance": {
    "accentHex": "#FFC861",
    "openWidth": 640,
    "motion": "smooth"
  }
}`;

const INSTALL_COMMANDS = `git clone ${REPOSITORY_URL}.git
cd revera-notch
make install`;

export default function Home() {
  return (
    <NotchProvider>
      <a className="skip" href="#main">
        Skip to content
      </a>
      <Notch />
      <main id="main" className="site">
        <header className="intro">
          <h1>Revera</h1>
          <p className="lede">
            Your MacBook&apos;s notch, put to work. Music, meetings, files and
            timers, one hover away.
          </p>
          <p className="hint">
            Hover or tap the notch at the top of this page.
          </p>
        </header>

        <section aria-labelledby="features">
          <h2 id="features">What it shows</h2>
          <dl className="rows">
            {FEATURES.map(([name, detail]) => (
              <div key={name}>
                <dt>{name}</dt>
                <dd>{detail}</dd>
              </div>
            ))}
          </dl>
        </section>

        <section aria-labelledby="settings">
          <h2 id="settings">Make it yours</h2>
          <p>
            Every option is in the Settings window and in one JSON file. Save
            the file and the notch updates right away.
          </p>
          <pre className="code">
            <code>{SETTINGS_EXAMPLE}</code>
          </pre>
        </section>

        <section aria-labelledby="install">
          <h2 id="install">Install</h2>
          <p>
            Native Swift, no dependencies, no network requests. Needs macOS 15
            and Xcode 26.
          </p>
          <div className="code">
            <pre>
              <code>{INSTALL_COMMANDS}</code>
            </pre>
            <CopyButton text={INSTALL_COMMANDS} />
          </div>
        </section>
      </main>
      <footer className="footer">
        <span>MIT licensed.</span>
        <a href={REPOSITORY_URL}>Source on GitHub</a>
      </footer>
    </NotchProvider>
  );
}
