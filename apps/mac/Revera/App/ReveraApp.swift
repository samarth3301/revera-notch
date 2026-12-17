import SwiftUI

@main
struct ReveraApp: App {
    @NSApplicationDelegateAdaptor private var delegate: AppDelegate
    @Bindable private var settings = AppContext.shared.settings

    var body: some Scene {
        MenuBarExtra("Revera", systemImage: "rectangle.topthird.inset.filled", isInserted: $settings.current.general.showMenuBarIcon) {
            Button("Open notch") { AppContext.shared.notch.open(nil) }
            Button("Settings…") { AppContext.shared.showSettings() }
                .keyboardShortcut(",")
            Divider()
            Button("Quit Revera") { NSApp.terminate(nil) }
                .keyboardShortcut("q")
        }
    }
}
