import { CopyButton } from "@/components/CopyButton";
import { SiteFooter } from "@/components/SiteFooter";
import { Hero } from "@/features/hero/Hero";
import { Faq, Highlights } from "@/features/landing/Sections";
import { Notch } from "@/features/notch/components/Notch";
import { NotchProvider } from "@/features/notch/state/NotchProvider";
import { FeatureShowcase } from "@/features/showcase/FeatureShowcase";
import { DOWNLOAD_URL, REPOSITORY_URL } from "@/lib/links";

const BUILD_COMMANDS = `git clone ${REPOSITORY_URL}.git
cd revera-notch
make install`;

const QUARANTINE_FIX =
  "xattr -dr com.apple.quarantine /Applications/Revera.app";

export default function Home() {
  return (
    <NotchProvider>
      <a className="skip" href="#install">
        Skip to download
      </a>
      <Notch />
      <main id="top">
        <Hero />
        <Highlights />
        <div className="section-head">
          <span className="section-eyebrow">Features</span>
          <h2>Everything, in one hover.</h2>
        </div>
        <FeatureShowcase />

        <section
          id="install"
          className="install"
          aria-labelledby="install-title"
        >
          <span className="section-eyebrow">Install</span>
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
              <b>Let macOS open it the first time.</b>
              <span>
                Revera isn&apos;t signed with a paid Apple account yet, so macOS
                blocks it once. Double-click Revera, and when it says it
                can&apos;t be opened, choose Done. Open System Settings, go to
                Privacy &amp; Security, scroll to the bottom, and click Open
                Anyway next to Revera, then Open. You only do this once.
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
            <summary>Still says it&apos;s damaged or won&apos;t open?</summary>
            <p>
              macOS flags apps downloaded from the web. Clear that flag, then
              open Revera normally:
            </p>
            <div className="code">
              <pre>
                <code>{QUARANTINE_FIX}</code>
              </pre>
              <CopyButton text={QUARANTINE_FIX} />
            </div>
          </details>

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
        <Faq />
      </main>
      <SiteFooter />
    </NotchProvider>
  );
}
