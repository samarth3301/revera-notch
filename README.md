# Revera

Revera turns the MacBook notch into something useful. Music, calendar, files, a timer and a mirror sit one hover away, and the notch's bottom edge is a live gauge: it fills with the track position, volume, brightness, battery level or timer.

![Revera open, showing the current track and calendar](docs/open.png)

Native Swift and SwiftUI, no dependencies. Works on displays without a notch too, where Revera draws one.

## What it does

| | |
|---|---|
| Now playing | Artwork, controls and seeking for any app macOS lists under Now Playing. Drag the bottom edge to seek. |
| Calendar | Upcoming events and reminders, with a Join button for Zoom, Meet, Teams, Webex, Whereby and FaceTime links. |
| Shelf | Drag files to the notch to park them, then drag them out or send them with AirDrop. |
| Timer | Presets, pause and extend. The countdown stays visible beside the closed notch. |
| Mirror | A quick camera check before a call. |
| Alerts | Volume, brightness, charging, low battery, and switching headphones or speakers. Can replace the macOS volume and brightness display. |

Open it by hovering, clicking, swiping down with two fingers, or pressing ⌃⌥N.

## Install

You need macOS 15 or later and Xcode 26 or later.

```sh
git clone https://github.com/samarth3301/revera-notch.git
cd revera-notch
make install
```

To work on it, open `Revera.xcodeproj` and press Run. `make test` runs the tests.

The app is signed for local use only. macOS ties permissions to the signature, so after a rebuild it can ask for calendar, camera or Accessibility access again. Choosing your own team under Signing & Capabilities avoids that.

## Customize

Everything is in Settings, behind the gear in the open notch. The same values live in one file:

```
~/Library/Application Support/Revera/settings.json
```

Edit it in any editor and Revera updates when you save. Keys you leave out use their defaults:

```json
{
  "appearance": {
    "accentHex": "#FF8FB1",
    "tint": "accent",
    "backdrop": "black",
    "fontDesign": "rounded",
    "openWidth": 680
  },
  "layout": {
    "tabs": ["home", "shelf"],
    "homeWidgets": ["nowPlaying", "timer"]
  },
  "media": {
    "controls": ["shuffle", "previous", "playPause", "next", "repeat"]
  }
}
```

[`AppSettings.swift`](Revera/Settings/AppSettings.swift) lists every key, its default and its options.

## Control it from scripts

Revera answers `revera://` links, so Shortcuts, Raycast or a shell can drive it:

| Link | Effect |
|---|---|
| `revera://open`, `revera://open/shelf` | Open the notch, optionally on `home`, `shelf` or `timer` |
| `revera://close`, `revera://toggle` | Close or toggle it |
| `revera://timer/25`, `revera://timer/stop` | Start a 25 minute timer if none is running, or stop it |
| `revera://settings` | Open Settings |

## How the code is laid out

```
Revera/
  App/        Entry point. AppContext creates every service and connects them.
  Notch/      The window, its shape, when it opens and closes, and the gauge.
  Features/   One folder per feature: a service that holds state, and its views.
  Settings/   AppSettings (the data), SettingsStore (the file) and the panes.
  Support/    Small shared pieces: theme, shortcuts, URL commands.
NowPlayingHelper/   Reads Now Playing from macOS. See below.
ReveraTests/
website/    The Next.js site.
```

Data flows one way. Services are `@Observable` and read by SwiftUI views through the environment. `NotchModel` decides what the closed notch shows, `NotchLayout` turns that into a size, and both the view and the mouse handling use that same size.

### Common changes

- **Add a setting:** add a property with a default to `AppSettings`, then a control in the matching file under `Settings/Panes`. Saving, loading and older files need no extra work.
- **Add a tab:** add a case to `NotchTab` with its title and symbol, then return its view in `OpenNotchView.page`. The compiler points at anything you missed.
- **Add a home widget:** the same, with `HomeWidget` and `HomeView.content`.
- **Show an alert in the notch:** call `hud.show(HUDEvent(symbol: "bell.fill", message: "Build finished"))`.

### Private macOS interfaces

Two features have no public API, so a macOS update could break them. Each is kept in one place:

- **Now playing.** Since macOS 15.4 the MediaRemote framework only answers Apple-signed processes. Revera starts `/usr/bin/perl`, which loads the small library in `NowPlayingHelper/`. The helper prints a line of JSON on every change and reads commands from standard input. It exits when Revera does.
- **Brightness keys.** `DisplayBrightness.swift` calls DisplayServices.

Because of these, Revera runs without the App Sandbox and can't ship on the Mac App Store.

## Website

The site in `website/` is a Next.js and TypeScript app. Its notch is a working copy of the real one.

```sh
cd website
pnpm install
pnpm dev
```

## Privacy

Revera makes no network requests. Calendar, camera and Accessibility access are each requested only when you turn on the feature that needs them.

## License

[MIT](LICENSE)
