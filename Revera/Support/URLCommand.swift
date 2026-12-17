import Foundation

/// `revera://` links, for Shortcuts, Raycast or scripts. Any web page can trigger one, so keep them harmless.
enum URLCommand: Equatable {
    case open(NotchTab?)
    case close
    case toggle
    case settings
    case startTimer(minutes: Int)
    case stopTimer

    init?(_ url: URL) {
        guard url.scheme == "revera" else { return nil }
        let argument = url.pathComponents.dropFirst().first
        switch (url.host(), argument) {
        case ("open", nil): self = .open(nil)
        case ("open", let name?):
            // Opening the mirror turns the camera on, which a link must not do.
            guard let tab = NotchTab(rawValue: name), tab != .mirror else { return nil }
            self = .open(tab)
        case ("close", nil): self = .close
        case ("toggle", nil): self = .toggle
        case ("settings", nil): self = .settings
        case ("timer", "stop"): self = .stopTimer
        case ("timer", let value?):
            guard let minutes = Int(value), AppSettings.Limits.timerMinutes.contains(minutes) else { return nil }
            self = .startTimer(minutes: minutes)
        default: return nil
        }
    }
}
