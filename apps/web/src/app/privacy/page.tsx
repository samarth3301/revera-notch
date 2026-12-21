import type { Metadata } from "next";
import { LegalPage, type LegalSection } from "@/components/LegalPage";
import { REPOSITORY_URL } from "@/lib/links";

export const metadata: Metadata = {
  title: "Privacy Policy — Revera",
  description:
    "Revera runs entirely on your Mac. It has no accounts, no analytics and sends nothing to us.",
};

const SECTIONS: LegalSection[] = [
  {
    id: "summary",
    title: "The short version",
    body: (
      <>
        <p>
          Revera runs entirely on your Mac. It has no accounts, no analytics, no
          tracking and no servers of its own. Nothing you do in Revera is sent
          to us.
        </p>
      </>
    ),
  },
  {
    id: "on-device",
    title: "What stays on your Mac",
    body: (
      <>
        <p>Revera keeps a small amount of data locally so it can work:</p>
        <ul>
          <li>
            Your settings, saved as <code>settings.json</code> in{" "}
            <code>~/Library/Application Support/Revera</code>.
          </li>
          <li>Files you drop onto the notch shelf, until you clear them.</li>
          <li>The state of a running timer.</li>
        </ul>
        <p>
          You can read, edit or delete all of it at any time. Removing the app
          and that folder removes everything Revera stored.
        </p>
      </>
    ),
  },
  {
    id: "permissions",
    title: "Permissions",
    body: (
      <>
        <p>
          Revera only asks for a permission when you turn on a feature that
          needs it, and you can revoke it in System Settings, Privacy &amp;
          Security.
        </p>
        <ul>
          <li>
            <b>Calendar</b> shows your upcoming events and meeting links in the
            notch. Events are read on your Mac and never leave it.
          </li>
          <li>
            <b>Camera</b> powers the mirror preview. Video is shown live and is
            never recorded or saved.
          </li>
          <li>
            <b>Accessibility</b> lets Revera show its own volume and brightness
            HUD in place of the system one.
          </li>
        </ul>
      </>
    ),
  },
  {
    id: "now-playing",
    title: "Music and media",
    body: (
      <p>
        To show what&apos;s playing, Revera reads the track title, artist and
        artwork that macOS already exposes. It doesn&apos;t keep a history of
        what you listen to.
      </p>
    ),
  },
  {
    id: "website",
    title: "This website",
    body: (
      <>
        <p>
          This site uses no cookies, no analytics and no third-party trackers.
          Like any web host, our hosting provider may keep standard server logs
          such as IP address, browser type and the pages requested, to keep the
          site running and secure.
        </p>
        <p>
          Downloading Revera.dmg doesn&apos;t require an account or any personal
          details.
        </p>
      </>
    ),
  },
  {
    id: "third-parties",
    title: "Links and third parties",
    body: (
      <p>
        Revera may open links you choose, such as a meeting link from your
        calendar, in your browser or the matching app. Those services have their
        own privacy policies. Source code is hosted on GitHub, which is covered
        by GitHub&apos;s privacy statement.
      </p>
    ),
  },
  {
    id: "children",
    title: "Children",
    body: (
      <p>
        Revera doesn&apos;t collect personal information from anyone, including
        children under 13.
      </p>
    ),
  },
  {
    id: "changes",
    title: "Changes to this policy",
    body: (
      <p>
        If this policy changes, the new version will be posted here with a new
        date, and noted in the changelog.
      </p>
    ),
  },
  {
    id: "contact",
    title: "Contact",
    body: (
      <p>
        Questions about privacy? Open an issue on{" "}
        <a href={`${REPOSITORY_URL}/issues`}>GitHub</a>.
      </p>
    ),
  },
];

export default function Privacy() {
  return (
    <LegalPage
      path="/privacy"
      eyebrow="Legal"
      title="Privacy Policy"
      updated="December 21, 2026"
      lede="Revera is built to stay on your Mac. Here's exactly what it touches, and what it never does."
      sections={SECTIONS}
    />
  );
}
