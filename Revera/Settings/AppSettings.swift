import Foundation

/// Every user preference. Stored as JSON, so adding a property here is all a new setting needs.
struct AppSettings: Codable, Equatable {
    var general = General()
    var appearance = Appearance()
    var layout = Layout()
    var media = Media()
    var hud = HUD()
    var calendar = Calendar()
    var shelf = Shelf()
    var timer = Timer()

    struct General: Codable, Equatable {
        var showMenuBarIcon = true
        var displays = DisplayChoice.all
        var openTrigger = OpenTrigger.hover
        var openDelay = 0.15
        var closeDelay = 0.25
        var haptics = true
        var gestures = true
        var hideInFullscreen = true
        @ExplicitNull var toggleShortcut: Shortcut? = Shortcut(keyCode: 45, modifiers: [.control, .option])
    }

    struct Appearance: Codable, Equatable {
        var tint = TintSource.artwork
        var accentHex = "#9AD1FF"
        var backdrop = Backdrop.tinted
        var edgeEnabled = true
        var edgeThickness = 2.5
        var edgeGlow = true
        var openWidth = 600.0
        var openHeight = 190.0
        var openCornerRadius = 26.0
        var closedCornerRadius = 10.0
        var simulatedNotchWidth = 190.0
        var fontDesign = FontDesign.standard
        var motion = Motion.bouncy
    }

    struct Layout: Codable, Equatable {
        var tabs: [NotchTab] = [.home, .shelf, .timer, .mirror]
        var homeWidgets: [HomeWidget] = [.nowPlaying, .calendar]
        var showBattery = true
    }

    struct Media: Codable, Equatable {
        var enabled = true
        var showWhenClosed = true
        var closedIndicator = ClosedIndicator.bars
        var controls: [MediaControl] = [.previous, .playPause, .next]
        var announceTrackChanges = true
        var hideWhenPausedAfter = 10.0
    }

    struct HUD: Codable, Equatable {
        var volume = true
        var battery = true
        var audioDevices = true
        var replaceSystemHUD = false
        var duration = 1.6
        var lowBatteryLevel = 20
    }

    struct Calendar: Codable, Equatable {
        var daysAhead = 2
        var showAllDayEvents = true
        var showReminders = false
    }

    struct Shelf: Codable, Equatable {
        var openWhenDraggingFiles = true
        var keepItemsAfterQuit = true
    }

    struct Timer: Codable, Equatable {
        var presetMinutes = [5, 15, 25, 50]
        var sound = "Glass"
    }
}

nonisolated protocol SettingOption: Sendable, Codable, CaseIterable, Hashable, Identifiable {
    var title: String { get }
}

nonisolated extension SettingOption {
    var id: Self { self }
}

nonisolated enum DisplayChoice: String, SettingOption {
    case all, builtIn, main

    var title: String {
        switch self {
        case .all: "All displays"
        case .builtIn: "Displays with a notch"
        case .main: "Main display"
        }
    }
}

nonisolated enum OpenTrigger: String, SettingOption {
    case hover, click

    var title: String {
        switch self {
        case .hover: "Pointing at it"
        case .click: "Clicking it"
        }
    }
}

nonisolated enum TintSource: String, SettingOption {
    case artwork, accent

    var title: String {
        switch self {
        case .artwork: "Album artwork"
        case .accent: "Accent color"
        }
    }
}

nonisolated enum Backdrop: String, SettingOption {
    case black, tinted, artwork

    var title: String {
        switch self {
        case .black: "Black"
        case .tinted: "Tinted"
        case .artwork: "Blurred artwork"
        }
    }
}

nonisolated enum ClosedIndicator: String, SettingOption {
    case bars, remainingTime, none

    var title: String {
        switch self {
        case .bars: "Moving bars"
        case .remainingTime: "Time remaining"
        case .none: "Nothing"
        }
    }
}

nonisolated enum NotchTab: String, SettingOption {
    case home, shelf, timer, mirror

    var title: String {
        switch self {
        case .home: "Home"
        case .shelf: "Shelf"
        case .timer: "Timer"
        case .mirror: "Mirror"
        }
    }

    var symbol: String {
        switch self {
        case .home: "house.fill"
        case .shelf: "tray.fill"
        case .timer: "timer"
        case .mirror: "web.camera.fill"
        }
    }
}

nonisolated enum HomeWidget: String, SettingOption {
    case nowPlaying, calendar, timer, shelf

    var title: String {
        switch self {
        case .nowPlaying: "Now playing"
        case .calendar: "Calendar"
        case .timer: "Timer"
        case .shelf: "Shelf"
        }
    }
}

nonisolated enum MediaControl: String, SettingOption {
    case shuffle, back15, previous, playPause, next, forward15, `repeat`

    var title: String {
        switch self {
        case .shuffle: "Shuffle"
        case .back15: "Back 15 seconds"
        case .previous: "Previous"
        case .playPause: "Play or pause"
        case .next: "Next"
        case .forward15: "Forward 15 seconds"
        case .repeat: "Repeat"
        }
    }
}
