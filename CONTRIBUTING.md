# Contributing

Open `apps/mac/Revera.xcodeproj` and press Run. New files join the build by themselves, because the project's folders are synchronized.

Before you open a pull request:

```sh
make test        # if you changed the app
make web-check   # if you changed the website
```

[docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) explains how the parts fit together.

## Recipes

Paths are inside `apps/mac/Revera`.

### Add a setting

1. Add a property with a default to the right group in `Settings/Model/AppSettings.swift`.
2. If it is a number, add its range to `SettingsLimits.swift` and clamp it there.
3. Add a control to the matching file in `Settings/Panes`.
4. List it in `docs/CUSTOMIZING.md`.

Saving, loading and older files need nothing more.

### Add a tab

1. Add a case to `NotchTab` in `Settings/Model/SettingOptions.swift`, with a title and an SF Symbol.
2. Create a folder in `Features` with its view, and a service if it holds state.
3. Return the view from `page` in `Notch/Views/OpenNotchView.swift`.

The compiler points at anything you miss. It shows up in Settings, where people can turn it on.

### Add a home widget

The same steps, with `HomeWidget` and `content(of:)` in `OpenNotchView.swift`.

### Show a notice

```swift
hud.show(HUDEvent(symbol: "bell.fill", message: "Build finished"))
hud.show(HUDEvent(symbol: "arrow.down", level: 0.4))
```

Give it a `level` from 0 to 1 and the edge shows it.

### Add a service

Create it in `App/AppContext.swift`. If views need it, add it to `services(from:)` in the same file.

## Style

- Names carry the meaning. A comment explains why, and only when the reason isn't obvious.
- Logic that can be wrong gets a test. Pass the current time in rather than reading the clock, as `Countdown` does.
- Use what macOS provides before adding a dependency.

## Commits

One logical change per commit, with a [Conventional Commits](https://www.conventionalcommits.org) subject such as `feat(shelf): ...` and a body that says why.
