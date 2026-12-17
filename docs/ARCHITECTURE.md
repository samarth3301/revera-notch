# Architecture

Revera is a menu bar app with one transparent window per display. This page explains how the pieces fit and why a few of them look the way they do.

## Folders

```
apps/mac/
  Revera/
    App/            Entry point, and AppContext, which creates and connects everything
    Notch/
      State/        What the notch shows and how big it is. No drawing, no windows.
      Views/        The shape, the open and closed content, the edge gauge
      Window/       The window, pointer, trackpad, displays and fullscreen
    Features/       One folder per feature: Battery, Calendar, HUD, Media, Mirror, Shelf, Timer
    Settings/
      Model/        The settings, their limits, and reading and writing the file
      Window/       The settings window and its reusable controls
      Panes/        One file per pane
    DesignSystem/   Colors, fonts, motion, button styles
    Support/        Small helpers with no knowledge of the notch
  NowPlayingHelper/ The library that reads Now Playing
  ReveraTests/      Mirrors the folders above

apps/web/src/
  app/              The page and its layout
  features/
    notch/          The working notch: components, motion, state
    scenes/         The sections of the page and the time of day each one sets
  components/       Pieces shared across the page
  styles/           One stylesheet per concern
  lib/              Helpers
```

Two rules keep it easy to follow:

- **Features don't import each other.** They meet in `AppContext` and in the views that arrange them. The exception is `HUDCenter`, which any feature may use to post a notice.
- **`Notch/State` decides, `Views` and `Window` follow.** Neither computes a size of its own.

## From a key press to the screen

What happens when you press volume up with "Replace the macOS display" turned on:

```mermaid
sequenceDiagram
    participant Key as MediaKeyTap
    participant HUD as SystemHUD
    participant Audio as AudioOutput
    participant Center as HUDCenter
    participant Model as NotchModel
    participant View as NotchView
    Key->>HUD: volume up
    HUD->>Audio: change(by: 1/16)
    Audio-->>HUD: new volume
    HUD->>Center: show(HUDEvent)
    HUD-->>Key: handled, so macOS never sees the key
    Center->>Model: current event
    Model->>View: activity is .hud, new size
    Note over Center: cleared after hud.duration
```

If Revera can't change the level or has no notch to show it on, it reports the key as not handled and macOS behaves as usual.

## What the closed notch shows

`NotchModel.activity` picks one thing, in this order:

```mermaid
flowchart LR
    A{Notice?} -- yes --> B[Show it]
    A -- no --> C{Fullscreen?}
    C -- yes --> D[Nothing]
    C -- no --> E{Timer?}
    E -- yes --> F[Countdown]
    E -- no --> G{Music?}
    G -- yes --> H[Artwork and bars]
    G -- no --> I[Nothing]
```

## The window

`NotchPanel` is larger than the notch, to leave room for the shadow. It never becomes the active window, and it ignores the mouse unless the pointer is over the visible shape, so the menu bar beside it stays clickable.

`NotchWindowController` decides when to open and close. macOS stops sending mouse-moved events over an inactive app's own window, so the controller checks the pointer position about 12 times a second while the notch is open or the pointer is on it, and not at all otherwise.

## Settings

`AppSettings` is one `Codable` struct and the only list of settings.

1. `SettingsStore` loads `settings.json` and watches it for changes.
2. `SettingsCodec` lays the file over the defaults before decoding. That is why a partial file works, and why a new setting needs no migration.
3. `SettingsLimits` clamps numbers, because people edit the file by hand.
4. A file that can't be parsed is kept as `settings.invalid.json` before anything overwrites it.

## Now playing

Since macOS 15.4 the MediaRemote framework only answers processes signed by Apple. `/usr/bin/perl` is one, so Revera asks it to load a small library:

```mermaid
flowchart LR
    App["Revera"] -- "starts" --> Perl["/usr/bin/perl<br>now-playing.pl"]
    Perl -- "loads" --> Lib["libNowPlayingHelper"]
    Lib <--> MR["MediaRemote"]
    Lib -- "one line of JSON per change" --> App
    App -- "command 2, seek 42.5" --> Lib
```

The helper reports changes as they happen, so nothing polls the player. Between reports Revera works out the position from the last one. The helper exits when its input closes, so it can't outlive the app. If it fails, Revera restarts it with a growing delay.

## Private macOS interfaces

These have no public equivalent, and a macOS update could break them. Each lives in one file.

| Interface | Used for | File |
|:--|:--|:--|
| MediaRemote | Now playing | `NowPlayingHelper/NowPlayingHelper.m` |
| DisplayServices | Brightness keys | `Features/HUD/DisplayBrightness.swift` |

Because of them Revera runs without the App Sandbox and can't be sold on the Mac App Store.

## Concurrency

The project builds in Swift 6 mode with the main actor as the default, so ordinary code needs no annotations. C callbacks from Core Audio, IOKit and Carbon arrive on the main queue and say so with `MainActor.assumeIsolated`. Only the camera session runs on a queue of its own, because starting it blocks.

## The website

The site's notch is a working copy, not a video. `notch-state.ts` is a reducer that scenes, hovering and controls all dispatch to. `useNotchMotion` runs on animation frames and feeds outline, content, artwork and gauge from one spring in `spring.ts`, without re-rendering React.
