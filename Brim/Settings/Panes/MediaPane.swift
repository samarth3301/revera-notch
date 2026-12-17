import SwiftUI

struct MediaPane: View {
    @Binding var media: AppSettings.Media

    var body: some View {
        Section {
            Toggle("Show what's playing", isOn: $media.enabled)
        } footer: {
            Text("Works with any app that appears in Control Center's Now Playing.")
        }
        if media.enabled {
            Section("Closed notch") {
                Toggle("Show artwork beside the notch", isOn: $media.showWhenClosed)
                if media.showWhenClosed {
                    OptionPicker("On the other side", selection: $media.closedIndicator)
                    Toggle("Announce new tracks", isOn: $media.announceTrackChanges)
                    ValueSlider("Hide after pausing for", value: $media.hideWhenPausedAfter, in: AppSettings.Limits.hideWhenPausedAfter, step: 5, label: ValueSlider.seconds)
                }
            }
            Section("Buttons") {
                OrderedOptions(enabled: $media.controls)
            }
        }
    }
}
