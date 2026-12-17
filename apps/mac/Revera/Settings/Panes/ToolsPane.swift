import SwiftUI

struct ToolsPane: View {
    @Binding var shelf: AppSettings.Shelf
    @Binding var timer: AppSettings.Timer
    @State private var newPreset = 10

    private static let sounds = [
        "Basso", "Blow", "Bottle", "Frog", "Funk", "Glass", "Hero", "Morse", "Ping", "Pop", "Purr", "Sosumi", "Submarine", "Tink",
    ]

    var body: some View {
        Section("Shelf") {
            Toggle("Open when I drag files to the notch", isOn: $shelf.openWhenDraggingFiles)
            Toggle("Keep files after quitting Revera", isOn: $shelf.keepItemsAfterQuit)
        }
        Section("Timer") {
            Picker("Sound", selection: $timer.sound) {
                ForEach(Self.sounds, id: \.self) { Text($0) }
            }
            .onChange(of: timer.sound) { _, name in NSSound(named: name)?.play() }
            ForEach(timer.presetMinutes, id: \.self) { minutes in
                LabeledContent("\(minutes) min") {
                    Button("Remove") { timer.presetMinutes.removeAll { $0 == minutes } }.buttonStyle(.borderless)
                }
            }
            LabeledContent("New preset") {
                HStack {
                    Stepper("\(newPreset) min", value: $newPreset, in: AppSettings.Limits.timerMinutes)
                    Button("Add") { timer.presetMinutes = (timer.presetMinutes + [newPreset]).uniqued().sorted() }
                        .disabled(timer.presetMinutes.contains(newPreset))
                }
            }
        }
    }
}
