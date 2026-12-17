import AppKit
import SwiftUI

final class SettingsWindow: NSObject, NSWindowDelegate {
    private let app: AppContext
    private var window: NSWindow?

    init(app: AppContext) {
        self.app = app
    }

    func show() {
        let window = window ?? makeWindow()
        self.window = window
        NSApp.activate()
        window.makeKeyAndOrderFront(nil)
    }

    private func makeWindow() -> NSWindow {
        let window = NSWindow(contentViewController: NSHostingController(rootView: SettingsView(app: app).services(from: app)))
        window.title = "Revera Settings"
        window.styleMask = [.titled, .closable, .miniaturizable, .resizable, .fullSizeContentView]
        window.setContentSize(CGSize(width: 720, height: 520))
        window.isReleasedWhenClosed = false
        window.delegate = self
        window.center()
        return window
    }

    /// Closing a window doesn't stop its SwiftUI views, so drop them to end their tasks and event monitors.
    func windowWillClose(_ notification: Notification) {
        app.notch.setPinned(false)
        window?.contentViewController = nil
        window = nil
    }
}
