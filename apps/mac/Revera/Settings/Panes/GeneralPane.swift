import ServiceManagement
import SwiftUI

struct GeneralPane: View {
    @Binding var general: AppSettings.General
    @State private var opensAtLogin = SMAppService.mainApp.status == .enabled
    @State private var loginError: String?

    var body: some View {
        Section {
            Toggle("Open at login", isOn: $opensAtLogin)
                .onChange(of: opensAtLogin) { _, isOn in setOpensAtLogin(isOn) }
            if let loginError { Text(loginError).foregroundStyle(.red) }
            Toggle("Show in menu bar", isOn: $general.showMenuBarIcon)
            OptionPicker("Show on", selection: $general.displays)
            Toggle("Hide in fullscreen", isOn: $general.hideInFullscreen)
        } footer: {
            if !general.showMenuBarIcon { Text("Open Revera again from Applications to get back to these settings.") }
        }
        Section("Opening") {
            OptionPicker("Open by", selection: $general.openTrigger)
            if general.openTrigger == .hover {
                ValueSlider("Delay before opening", value: $general.openDelay, in: AppSettings.Limits.openDelay, step: 0.05, label: ValueSlider.seconds)
            }
            ValueSlider("Delay before closing", value: $general.closeDelay, in: AppSettings.Limits.closeDelay, step: 0.05, label: ValueSlider.seconds)
            LabeledContent("Shortcut") { ShortcutRecorder(shortcut: $general.toggleShortcut) }
            Toggle("Haptic feedback", isOn: $general.haptics)
        }
        Section {
            Toggle("Trackpad gestures", isOn: $general.gestures)
        } footer: {
            Text("With two fingers on the notch, swipe down to open, up to close, and sideways to change track.")
        }
    }

    private func setOpensAtLogin(_ isOn: Bool) {
        guard isOn != (SMAppService.mainApp.status == .enabled) else { return }
        do {
            isOn ? try SMAppService.mainApp.register() : try SMAppService.mainApp.unregister()
            loginError = nil
        } catch {
            loginError = "macOS refused the change: \(error.localizedDescription)"
            opensAtLogin = SMAppService.mainApp.status == .enabled
        }
    }
}
