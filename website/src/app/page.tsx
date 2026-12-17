import { Footer } from "@/components/Footer";
import { MenuBar } from "@/components/MenuBar";
import { Notch } from "@/components/notch/Notch";
import { NotchProvider } from "@/components/notch/NotchProvider";
import { Page } from "@/components/Page";
import { CalendarScene } from "@/components/scenes/CalendarScene";
import { CustomizeScene } from "@/components/scenes/CustomizeScene";
import { HeroScene } from "@/components/scenes/HeroScene";
import { InstallScene } from "@/components/scenes/InstallScene";
import { MusicScene } from "@/components/scenes/MusicScene";
import { ShelfScene } from "@/components/scenes/ShelfScene";
import { TimerScene } from "@/components/scenes/TimerScene";
import { VolumeScene } from "@/components/scenes/VolumeScene";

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
