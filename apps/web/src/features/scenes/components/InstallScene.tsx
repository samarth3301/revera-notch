import { CopyButton } from "@/components/CopyButton";
import { REPOSITORY_URL } from "@/lib/links";
import { Scene } from "./Scene";

const INSTALL_COMMANDS = `git clone ${REPOSITORY_URL}.git
cd revera-notch
make install`;

export function InstallScene() {
  return (
    <Scene scene="install" id="install" className="install">
      <div className="copy">
        <h2>Build it yourself in about a minute.</h2>
        <p>
          Revera is native Swift with no dependencies and no network requests.
          You need macOS 15 or later and Xcode 26 or later.
        </p>
        <div className="terminal">
          <pre>
            <code>{INSTALL_COMMANDS}</code>
          </pre>
          <CopyButton text={INSTALL_COMMANDS} />
        </div>
        <p className="after">
          Then point at your notch. Calendar, camera and Accessibility access
          are only requested when you turn on the feature that needs them.
        </p>
      </div>
      <div className="developer">
        <h3>Made to be changed</h3>
        <p>
          Each feature is one folder: a service that holds state and the views
          that read it. Putting your own notice in the notch takes one line.
        </p>
        <pre>
          <code>{`hud.show(HUDEvent(symbol: "bell.fill", message: "Build finished"))`}</code>
        </pre>
        <p>From a script, use a link:</p>
        <pre>
          <code>open revera://timer/25</code>
        </pre>
      </div>
    </Scene>
  );
}
