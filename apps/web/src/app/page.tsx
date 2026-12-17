import { Footer } from "@/components/Footer";
import { MenuBar } from "@/components/MenuBar";
import { Page } from "@/components/Page";
import { Notch } from "@/features/notch/components/Notch";
import { NotchProvider } from "@/features/notch/state/NotchProvider";
import { CalendarScene } from "@/features/scenes/components/CalendarScene";
import { CustomizeScene } from "@/features/scenes/components/CustomizeScene";
import { HeroScene } from "@/features/scenes/components/HeroScene";
import { InstallScene } from "@/features/scenes/components/InstallScene";
import { MusicScene } from "@/features/scenes/components/MusicScene";
import { ShelfScene } from "@/features/scenes/components/ShelfScene";
import { TimerScene } from "@/features/scenes/components/TimerScene";
import { VolumeScene } from "@/features/scenes/components/VolumeScene";

export default function Home() {
  return (
    <NotchProvider>
      <Page>
        <MenuBar />
        <Notch />
        <main id="main">
          <HeroScene />
          <div id="day">
            <CalendarScene />
            <ShelfScene />
            <TimerScene />
            <VolumeScene />
            <MusicScene />
          </div>
          <CustomizeScene />
          <InstallScene />
        </main>
        <Footer />
      </Page>
    </NotchProvider>
  );
}
