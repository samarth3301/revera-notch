import type { Metadata } from "next";
import { LegalPage, type LegalSection } from "@/components/LegalPage";
import { REPOSITORY_URL } from "@/lib/links";

export const metadata: Metadata = {
  title: "Terms of Service — Revera",
  description: "The terms for using Revera and this website.",
};

const LICENSE_URL = `${REPOSITORY_URL}/blob/main/LICENSE`;

const SECTIONS: LegalSection[] = [
  {
    id: "agreement",
    title: "Agreement",
    body: (
      <p>
        By downloading, installing or using Revera, or by using this website,
        you agree to these terms. If you don&apos;t agree, please don&apos;t use
        them.
      </p>
    ),
  },
  {
    id: "license",
    title: "License",
    body: (
      <>
        <p>
          Revera is free and open source software, released under the{" "}
          <a href={LICENSE_URL}>GNU General Public License v3.0</a>. You may
          use, study, share and modify it under that license. Where these terms
          and the GPL differ about the software, the GPL wins.
        </p>
        <p>
          The Revera name and icon identify this project. Please don&apos;t use
          them in a way that suggests your fork or product is the official
          Revera.
        </p>
      </>
    ),
  },
  {
    id: "use",
    title: "Using Revera",
    body: (
      <>
        <p>You agree not to:</p>
        <ul>
          <li>Use Revera or this site for anything unlawful.</li>
          <li>
            Distribute modified builds that pretend to be official releases.
          </li>
          <li>Interfere with or try to break the security of this website.</li>
        </ul>
      </>
    ),
  },
  {
    id: "unsigned",
    title: "Unsigned builds",
    body: (
      <p>
        Revera isn&apos;t yet notarized by Apple, so macOS asks you to approve
        it the first time. Only download Revera from this website or the
        official GitHub repository, and build it yourself if you prefer.
      </p>
    ),
  },
  {
    id: "privacy",
    title: "Privacy",
    body: (
      <p>
        How Revera handles your data is described in the{" "}
        <a href="/privacy">Privacy Policy</a>. In short, it stays on your Mac.
      </p>
    ),
  },
  {
    id: "warranty",
    title: "No warranty",
    body: (
      <p>
        Revera is provided &quot;as is&quot;, without warranty of any kind,
        express or implied, including fitness for a particular purpose. You use
        it at your own risk.
      </p>
    ),
  },
  {
    id: "liability",
    title: "Limitation of liability",
    body: (
      <p>
        To the fullest extent allowed by law, the authors and contributors are
        not liable for any damages arising from your use of, or inability to
        use, Revera or this website, including lost data or files left on the
        notch shelf.
      </p>
    ),
  },
  {
    id: "changes",
    title: "Changes",
    body: (
      <p>
        These terms may be updated from time to time. The latest version always
        lives on this page. Continuing to use Revera after a change means you
        accept the new terms.
      </p>
    ),
  },
  {
    id: "contact",
    title: "Contact",
    body: (
      <p>
        Questions about these terms? Open an issue on{" "}
        <a href={`${REPOSITORY_URL}/issues`}>GitHub</a>.
      </p>
    ),
  },
];

export default function Terms() {
  return (
    <LegalPage
      path="/terms"
      eyebrow="Legal"
      title="Terms of Service"
      updated="December 21, 2026"
      lede="Plain-language terms for a free, open source app. Revera is yours to use, change and share."
      sections={SECTIONS}
    />
  );
}
