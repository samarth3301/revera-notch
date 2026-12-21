<div align="center">

<img src="docs/images/icon.png" alt="Revera app icon" width="128">

# Revera

<img src="docs/images/hero.png" alt="Revera open under the menu bar, showing the current song, playback controls and calendar" width="100%">

<br><br>

**Music, meetings, files and timers in your MacBook's notch.**<br>
The bottom edge is a gauge you can read at a glance, and drag to seek.

![macOS 15 or later](https://img.shields.io/badge/macOS-15%2B-383180?logo=apple&logoColor=white)
![Swift 6](https://img.shields.io/badge/Swift-6-cf6a78?logo=swift&logoColor=white)
![No dependencies](https://img.shields.io/badge/dependencies-none-743b70)
![GPL-3.0 license](https://img.shields.io/badge/license-GPL--3.0-4c2b5e)

[Install](#install) &nbsp;&nbsp; [Customize](#customize) &nbsp;&nbsp; [Script it](#script-it) &nbsp;&nbsp; [How it works](#how-it-works) &nbsp;&nbsp; [Contribute](CONTRIBUTING.md)

</div>

## One edge, every level

Most notch apps add a bar for each thing they show. Revera has one. The notch's own bottom edge fills from left to right with whatever matters now: the song, a timer, the volume, the brightness or the battery.

<img src="docs/images/states.png" alt="The closed notch showing track position, a timer and the volume, each on the same bottom edge" width="100%">

## What's inside

| | |
|:--|:--|
| **Now playing** | Artwork, controls and seeking for any app macOS lists under Now Playing. The color comes from the cover. |
| **Calendar** | Upcoming events and reminders, with a Join button for Zoom, Meet, Teams, Webex, Whereby and FaceTime. |
| **Shelf** | Drag files to the notch to park them. Drag them out later, or send them all with AirDrop. |
| **Timer** | Start from a preset, pause it, add five minutes. The countdown stays beside the closed notch. |
| **Mirror** | A quick look at yourself before a call. |
| **Alerts** | Volume, brightness, charging, low battery and new headphones. Can stand in for the macOS volume and brightness display. |

Open it by pointing at it, clicking it, swiping down with two fingers, or pressing <kbd>⌃</kbd> <kbd>⌥</kbd> <kbd>N</kbd>. It works on displays without a notch too: Revera draws one.

<img src="docs/images/timer.png" alt="The timer tab with a running countdown and buttons to pause, extend and stop" width="100%">

## Install

### Download

1. Download **[Revera.dmg](https://revera.run/Revera.dmg)** (macOS 15 or later, Apple silicon and Intel).
2. Open it and drag Revera into Applications.
3. Open Revera from Applications. It isn't from the App Store, so macOS stops it the first time: choose **Done**, open **System Settings → Privacy & Security**, and click **Open Anyway**.
4. Point at your notch. Settings are in the menu bar icon.

### Build from source

You need Xcode 26 or later.

```sh
git clone https://github.com/samarth3301/revera-notch.git
cd revera-notch
make install
```

That builds the app, puts it in Applications and opens it. `make dmg` builds a universal Revera.dmg instead.

> [!NOTE]
> The build is signed for your Mac only. macOS ties permissions to the signature, so it can ask for calendar, camera or Accessibility access again after a rebuild. Choosing your own team in Xcode, under Signing & Capabilities, avoids that.

## Customize

<img src="docs/images/settings.png" alt="The Appearance settings, with controls for tint, accent color, background and the edge gauge" width="100%">

Every setting has a control in the app and a line in one file:

```
~/Library/Application Support/Revera/settings.json
```

Edit it in any editor and the notch changes as you save. Leave a key out and it uses its default.

```json
{
  "appearance": {
    "tint": "accent",
    "accentHex": "#FF8FB1",
    "backdrop": "black",
    "openWidth": 680
  },
  "layout": {
    "tabs": ["home", "shelf"],
    "homeWidgets": ["nowPlaying", "timer"]
  }
}
```

[Every setting, its default and its options](docs/CUSTOMIZING.md)

## Script it

Revera answers links, so Shortcuts, Raycast or a shell script can drive it.

```sh
open revera://timer/25      # start a 25 minute timer, if none is running
open revera://timer/stop
open revera://open/shelf    # home, shelf or timer
open revera://toggle
open revera://settings
```

## How it works

```mermaid
flowchart LR
    macOS([macOS]) --> Services
    Services["<b>Services</b><br>music, calendar, battery,<br>audio, shelf, timer"] --> Model["<b>NotchModel</b><br>what to show"]
    Settings["<b>AppSettings</b><br>settings.json"] --> Services
    Settings --> Model
    Model --> Layout["<b>NotchLayout</b><br>how big it is"]
    Layout --> Views["<b>Views</b><br>draw it"]
    Layout --> Window["<b>Window</b><br>hover, click, swipe"]
    Window --> Model
```

Each feature is one folder with a service that holds state and the views that read it. The same size is used to draw the notch and to decide whether the pointer is over it, so the two can't disagree.

Putting your own message in the notch takes one line:

```swift
hud.show(HUDEvent(symbol: "bell.fill", message: "Build finished"))
```

[Architecture](docs/ARCHITECTURE.md) covers the rest, including how Revera reads Now Playing on current versions of macOS.

## What's in this repository

```
apps/
  mac/     The app, in Swift and SwiftUI
  web/     The website, in Next.js and TypeScript
docs/      Architecture and settings
```

| Command | What it does |
|:--|:--|
| `make install` | Build the app and put it in Applications |
| `make test` | Run the app's tests |
| `make web` | Run the website at localhost:3000 |
| `make web-check` | Lint, build and type-check the website |

To work on the app, open `apps/mac/Revera.xcodeproj` and press Run. [CONTRIBUTING.md](CONTRIBUTING.md) has step-by-step recipes for adding a setting, a tab or a widget.

## Privacy

Revera makes no network requests. It asks for calendar, camera or Accessibility access only when you turn on the feature that needs it. Files on the shelf are references, so removing one never touches the file.

## License

Copyright © 2026 [samarth3301](https://github.com/samarth3301).

Revera is free software under the [GNU General Public License v3.0](LICENSE). You can use, study, change and share it. If you distribute Revera or a modified version, you must make its source available under the same license.
