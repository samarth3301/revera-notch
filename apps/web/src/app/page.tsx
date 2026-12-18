import { CopyButton } from "@/components/CopyButton";
import { Hero } from "@/features/hero/Hero";
import { Notch } from "@/features/notch/components/Notch";
import { NotchProvider } from "@/features/notch/state/NotchProvider";
import { NotchStory } from "@/features/story/NotchStory";
import { DOWNLOAD_URL, REPOSITORY_URL } from "@/lib/links";

const BUILD_COMMANDS = `git clone ${REPOSITORY_URL}.git
cd revera-notch
make install`;

const SETTINGS_EXAMPLE = `{
  "appearance": {
    "accentHex": "#FFC861",
    "openWidth": 640,
    "motion": "smooth"
  }
}`;

export default function Home() {
  return (
    <NotchProvider>
      <a className="skip" href="#install">
        Skip to download
      </a>
      <Notch />
      <main>
        <Hero />
        <NotchStory />

        <section className="customize" aria-labelledby="customize">
          <div className="customize-copy">
            <h2 id="customize">Make it look like yours.</h2>
            <p>
              Colors, size, motion, which tabs appear and what they show. Change
              it in Settings, or edit one JSON file and watch the notch update
              as you save.
            </p>
          </div>
          <pre className="code">
            <code>{SETTINGS_EXAMPLE}</code>
          </pre>
        </section>

        <section
          id="install"
          className="install"
          aria-labelledby="install-title"
        >
          <h2 id="install-title">Get Revera</h2>
          <p className="install-lede">
            Free and open source. Works on macOS 15 or later, on Apple silicon
            and Intel Macs.
          </p>
          <a className="button big" href={DOWNLOAD_URL} download>
            Download Revera.dmg
          </a>

          <ol className="steps">
            <li>
              <b>Open the download.</b>
              <span>Double-click Revera.dmg in your Downloads folder.</span>
            </li>
            <li>
              <b>Drag Revera into Applications.</b>
              <span>
                Drop the Revera icon onto the Applications folder next to it.
              </span>
            </li>
            <li>
              <b>Open it the first time.</b>
              <span>
                Revera isn&apos;t from the App Store, so macOS asks first. Open
                Revera from Applications, choose Done, then go to System
                Settings, Privacy &amp; Security, and click Open Anyway.
              </span>
            </li>
            <li>
              <b>Point at your notch.</b>
              <span>
                That&apos;s it. Settings live in the menu bar icon. Calendar,
                camera and Accessibility access are only asked for when you turn
                on something that needs them.
              </span>
            </li>
          </ol>

          <details className="source">
            <summary>Build it from source instead</summary>
            <p>You need Xcode 26 or later.</p>
            <div className="code">
              <pre>
                <code>{BUILD_COMMANDS}</code>
              </pre>
              <CopyButton text={BUILD_COMMANDS} />
            </div>
          </details>
        </section>
      </main>
      <footer className="footer">
        <span>Revera is free and open source under the MIT license.</span>
        <a href={REPOSITORY_URL}>Source on GitHub</a>
      </footer>
    </NotchProvider>
  );
}
