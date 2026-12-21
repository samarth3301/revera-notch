import { SiteFooter } from "@/components/SiteFooter";
import {
  Chat,
  Compare,
  EdgeSection,
  FinalCta,
  Install,
  LandingHero,
  Stickers,
} from "@/features/landing/Landing";
import { NotchGreeter } from "@/features/landing/NotchGreeter";
import { StickyDownload } from "@/features/landing/StickyDownload";
import { Notch } from "@/features/notch/components/Notch";
import { NotchProvider } from "@/features/notch/state/NotchProvider";

export default function Home() {
  return (
    <NotchProvider>
      <a className="skip" href="#install">
        Skip to download
      </a>
      <Notch />
      <NotchGreeter />
      <StickyDownload />
      <main id="top" className="pl">
        <LandingHero />
        <Compare />
        <Stickers />
        <EdgeSection />
        <Install />
        <Chat />
        <FinalCta />
      </main>
      <SiteFooter />
    </NotchProvider>
  );
}
