import AppKit
import SwiftUI

struct OptionPicker<Option: SettingOption>: View where Option.AllCases: RandomAccessCollection {
    let title: String
    @Binding var selection: Option

    init(_ title: String, selection: Binding<Option>) {
        self.title = title
        _selection = selection
    }

    var body: some View {
        Picker(title, selection: $selection) {
            ForEach(Option.allCases) { Text($0.title).tag($0) }
        }
    }
}

struct ValueSlider: View {
    let title: String
    @Binding var value: Double
    let range: ClosedRange<Double>
    let step: Double
    let label: (Double) -> String

    init(
        _ title: String, value: Binding<Double>, in range: ClosedRange<Double>, step: Double,
        label: @escaping (Double) -> String
    ) {
        self.title = title
        _value = value
        self.range = range
        self.step = step
        self.label = label
    }

    var body: some View {
        LabeledContent(title) {
            HStack {
                Slider(value: Binding(get: { value }, set: { value = ($0 / step).rounded() * step }), in: range)
                    .labelsHidden()
                    .accessibilityLabel(title)
                Text(label(value)).monospacedDigit().foregroundStyle(.secondary).frame(width: 56, alignment: .trailing)
            }
            .frame(width: 260)
        }
    }

    static func points(_ value: Double) -> String { "\(value.formatted(.number.precision(.fractionLength(0...1)))) pt" }
    static func seconds(_ value: Double) -> String { "\(value.formatted(.number.precision(.fractionLength(0...2)))) s" }
}

/// Switches options on and off and reorders the enabled ones.
struct OrderedOptions<Option: SettingOption>: View where Option.AllCases: RandomAccessCollection {
    @Binding var enabled: [Option]
    var minimumCount = 0

    private var disabled: [Option] { Option.allCases.filter { !enabled.contains($0) } }

    var body: some View {
        ForEach(enabled + disabled) { option in
            let index = enabled.firstIndex(of: option)
            HStack {
                Toggle(option.title, isOn: isEnabled(option))
                    .toggleStyle(.checkbox)
                    .disabled(index != nil && enabled.count <= minimumCount)
                Spacer()
                if let index {
                    Button { enabled.swapAt(index, index - 1) } label: { Image(systemName: "chevron.up") }
                        .disabled(index == 0)
                        .accessibilityLabel("Move \(option.title) up")
                    Button { enabled.swapAt(index, index + 1) } label: { Image(systemName: "chevron.down") }
                        .disabled(index == enabled.count - 1)
                        .accessibilityLabel("Move \(option.title) down")
                }
            }
            .buttonStyle(.borderless)
        }
    }

    private func isEnabled(_ option: Option) -> Binding<Bool> {
        Binding {
            enabled.contains(option)
        } set: { isOn in
            if isOn { enabled.append(option) } else { enabled.removeAll { $0 == option } }
        }
    }
}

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
