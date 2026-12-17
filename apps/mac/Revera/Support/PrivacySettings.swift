import AppKit

enum PrivacySettings: String {
    case calendars = "Privacy_Calendars"
    case reminders = "Privacy_Reminders"
    case camera = "Privacy_Camera"
    case accessibility = "Privacy_Accessibility"

    static func open(_ pane: PrivacySettings) {
        guard let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?\(pane.rawValue)") else { return }
        NSWorkspace.shared.open(url)
    }
}
