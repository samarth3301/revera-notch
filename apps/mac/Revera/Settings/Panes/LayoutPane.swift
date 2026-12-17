import SwiftUI

struct LayoutPane: View {
    @Binding var layout: AppSettings.Layout

    var body: some View {
        Section {
            OrderedOptions(enabled: $layout.tabs, minimumCount: 1)
        } header: {
            Text("Tabs")
        } footer: {
            Text("The first tab is the one you see when Revera starts.")
        }
        Section {
            OrderedOptions(enabled: $layout.homeWidgets)
        } header: {
            Text("Home")
        } footer: {
            Text("Widgets share the width equally. Two fit well at the default size.")
        }
        Section {
            Toggle("Show battery", isOn: $layout.showBattery)
        }
    }
}
