import SwiftUI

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
