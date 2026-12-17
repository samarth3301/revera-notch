# Settings

Everything here is also in the Settings window. The file is at `~/Library/Application Support/Revera/settings.json`.

Revera applies it when you save. Keys you leave out use the default, and numbers outside the range move to the nearest allowed value. If the file can't be read, Settings shows why and Revera keeps the last good values.

## general

| Key | Default | Options |
|:--|:--|:--|
| `showMenuBarIcon` | `true` | When off, open Revera again from Applications to reach Settings |
| `displays` | `"all"` | `"all"`, `"builtIn"` for displays with a notch, `"main"` |
| `openTrigger` | `"hover"` | `"hover"`, `"click"` |
| `openDelay` | `0.15` | 0 to 2 seconds |
| `closeDelay` | `0.25` | 0 to 3 seconds |
| `haptics` | `true` | |
| `gestures` | `true` | Two-finger swipes: down opens, up closes, sideways changes track |
| `hideInFullscreen` | `true` | Volume and brightness still show |
| `toggleShortcut` | ⌃⌥N | `null` for none. Easiest to record in Settings. |

## appearance

| Key | Default | Options |
|:--|:--|:--|
| `tint` | `"artwork"` | `"artwork"`, `"accent"` |
| `accentHex` | `"#9AD1FF"` | Any `#RRGGBB` color |
| `backdrop` | `"tinted"` | `"black"`, `"tinted"`, `"artwork"` |
| `edgeEnabled` | `true` | |
| `edgeThickness` | `2.5` | 1 to 5 |
| `edgeGlow` | `true` | |
| `openWidth` | `600` | 480 to 900 |
| `openHeight` | `190` | 170 to 320 |
| `openCornerRadius` | `26` | 8 to 48 |
| `closedCornerRadius` | `10` | 4 to 18 |
| `simulatedNotchWidth` | `190` | 120 to 300, for displays without a notch |
| `fontDesign` | `"standard"` | `"standard"`, `"rounded"`, `"serif"`, `"monospaced"` |
| `motion` | `"bouncy"` | `"bouncy"`, `"smooth"`, `"snappy"`, `"none"` |

## layout

| Key | Default | Options |
|:--|:--|:--|
| `tabs` | `["home", "shelf", "timer", "mirror"]` | Any of these, in any order |
| `homeWidgets` | `["nowPlaying", "calendar"]` | `"nowPlaying"`, `"calendar"`, `"timer"`, `"shelf"` |
| `showBattery` | `true` | |

## media

| Key | Default | Options |
|:--|:--|:--|
| `enabled` | `true` | |
| `showWhenClosed` | `true` | |
| `closedIndicator` | `"bars"` | `"bars"`, `"remainingTime"`, `"none"` |
| `controls` | `["previous", "playPause", "next"]` | `"shuffle"`, `"back15"`, `"previous"`, `"playPause"`, `"next"`, `"forward15"`, `"repeat"` |
| `announceTrackChanges` | `true` | |
| `hideWhenPausedAfter` | `10` | 0 to 600 seconds |

## hud

| Key | Default | Options |
|:--|:--|:--|
| `volume` | `true` | |
| `battery` | `true` | |
| `audioDevices` | `true` | |
| `replaceSystemHUD` | `false` | Needs Accessibility access |
| `duration` | `1.6` | 0.5 to 6 seconds |
| `lowBatteryLevel` | `20` | 5 to 50 percent |

## calendar

| Key | Default | Options |
|:--|:--|:--|
| `daysAhead` | `2` | 1 to 14 |
| `showAllDayEvents` | `true` | |
| `showReminders` | `false` | Needs Reminders access |

## shelf

| Key | Default | Options |
|:--|:--|:--|
| `openWhenDraggingFiles` | `true` | |
| `keepItemsAfterQuit` | `true` | |

## timer

| Key | Default | Options |
|:--|:--|:--|
| `presetMinutes` | `[5, 15, 25, 50]` | 1 to 600 each |
| `sound` | `"Glass"` | Any macOS alert sound, such as `"Ping"` or `"Submarine"` |
