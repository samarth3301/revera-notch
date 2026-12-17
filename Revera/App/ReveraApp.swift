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

final class AppDelegate: NSObject, NSApplicationDelegate {
    /// macOS delivers the link that launched Revera before the services are running.
    private var pendingCommands: [URLCommand]? = []

    func applicationDidFinishLaunching(_ notification: Notification) {
        guard !AppFolder.isRunningTests else { return }
        AppContext.shared.start()
        pendingCommands?.forEach(AppContext.shared.perform)
        pendingCommands = nil
    }

    func application(_ application: NSApplication, open urls: [URL]) {
        let commands = urls.compactMap(URLCommand.init)
        if pendingCommands != nil {
            pendingCommands? += commands
        } else {
            commands.forEach(AppContext.shared.perform)
        }
    }

    /// Opening the app again is the way back in when the menu bar icon is hidden.
    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows: Bool) -> Bool {
        AppContext.shared.showSettings()
        return false
    }

    func applicationWillTerminate(_ notification: Notification) {
        guard !AppFolder.isRunningTests else { return }
        AppContext.shared.stop()
    }
}
