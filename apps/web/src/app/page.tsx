import { SiteFooter } from "@/components/SiteFooter";
import {
  Chat,
  EdgeSection,
  Install,
  LandingHero,
  Stickers,
} from "@/features/landing/Landing";
import { NotchGreeter } from "@/features/landing/NotchGreeter";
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
      <main id="top" className="pl">
        <LandingHero />
        <Stickers />
        <EdgeSection />
        <Install />
        <Chat />
      </main>
      <SiteFooter />
    </NotchProvider>
  );
}
