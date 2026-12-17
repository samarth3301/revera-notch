import SwiftUI

struct AdvancedPane: View {
    @Environment(SettingsStore.self) private var settings
    @State private var isConfirmingReset = false

    var body: some View {
        Section {
            LabeledContent("Settings file") {
                Button("Show in Finder") { NSWorkspace.shared.activateFileViewerSelecting([settings.fileURL]) }
            }
        } footer: {
            Text("Every setting lives in settings.json. Edit it in any editor and Revera updates as you save.")
        }
        Section {
            Button("Reset all settings", role: .destructive) { isConfirmingReset = true }
                .confirmationDialog("Reset all settings?", isPresented: $isConfirmingReset) {
                    Button("Reset all settings", role: .destructive, action: settings.resetToDefaults)
                } message: {
                    Text("Files on the shelf stay where they are.")
                }
        }
        Section {
            LabeledContent("Version", value: Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "Unknown")
        }
    }
}
