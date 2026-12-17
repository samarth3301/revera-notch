import AppKit
import SwiftUI

struct ShortcutRecorder: View {
    @Binding var shortcut: Shortcut?
    @State private var monitor: Any?

    var body: some View {
        HStack {
            Button(monitor != nil ? "Press a shortcut" : shortcut?.label ?? "Record shortcut") {
                monitor == nil ? startRecording() : stopRecording()
            }
            if shortcut != nil, monitor == nil {
                Button { shortcut = nil } label: { Image(systemName: "xmark.circle.fill") }
                    .buttonStyle(.borderless)
                    .accessibilityLabel("Remove shortcut")
            }
        }
        .onDisappear(perform: stopRecording)
    }

    private func startRecording() {
        monitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { event in
            let escapeKey: UInt16 = 53
            if let recorded = Shortcut(event: event) {
                shortcut = recorded
                stopRecording()
            } else if event.keyCode == escapeKey {
                stopRecording()
            }
            return nil
        }
    }

    private func stopRecording() {
        if let monitor { NSEvent.removeMonitor(monitor) }
        monitor = nil
    }
}
