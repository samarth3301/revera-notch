import SwiftUI

struct AlertsPane: View {
    @Binding var hud: AppSettings.HUD
    @State private var isPermitted = MediaKeyTap.isPermitted

    var body: some View {
        Section("Show in the notch") {
            Toggle("Volume changes", isOn: $hud.volume)
            Toggle("Switching speakers or headphones", isOn: $hud.audioDevices)
            Toggle("Charging and low battery", isOn: $hud.battery)
            if hud.battery {
                Stepper("Low battery at \(hud.lowBatteryLevel)%", value: $hud.lowBatteryLevel, in: AppSettings.Limits.lowBatteryLevel, step: 5)
            }
            ValueSlider("Stay visible for", value: $hud.duration, in: AppSettings.Limits.hudDuration, step: 0.1, label: ValueSlider.seconds)
        }
        Section {
            Toggle("Replace the macOS volume and brightness display", isOn: $hud.replaceSystemHUD)
                .onChange(of: hud.replaceSystemHUD) { _, isOn in
                    if isOn, !isPermitted { MediaKeyTap.requestPermission() }
                }
            if hud.replaceSystemHUD, !isPermitted {
                LabeledContent("Revera needs Accessibility access to catch those keys.") {
                    Button("Open Privacy settings") { PrivacySettings.open(.accessibility) }
                }
            }
        } footer: {
            Text("Hold Option and Shift with a key to change the level in smaller steps.")
        }
        .task { await watchPermission() }
    }

    /// macOS sends no notification when Accessibility access is granted.
    private func watchPermission() async {
        AppContext.shared.systemHUD.applySettings()
        while !Task.isCancelled {
            let latest = MediaKeyTap.isPermitted
            if latest != isPermitted {
                isPermitted = latest
                AppContext.shared.systemHUD.applySettings()
            }
            try? await Task.sleep(for: .seconds(1))
        }
    }
}
