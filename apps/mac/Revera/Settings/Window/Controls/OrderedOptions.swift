import SwiftUI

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
