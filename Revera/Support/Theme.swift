import SwiftUI

nonisolated enum FontDesign: String, SettingOption {
    case standard, rounded, serif, monospaced

    var title: String { rawValue.capitalized }

    var value: Font.Design {
        switch self {
        case .standard: .default
        case .rounded: .rounded
        case .serif: .serif
        case .monospaced: .monospaced
        }
    }
}

nonisolated enum Motion: String, SettingOption {
    case bouncy, smooth, snappy, none

    var title: String { rawValue.capitalized }

    var animation: Animation? {
        switch self {
        case .bouncy: .spring(response: 0.42, dampingFraction: 0.74)
        case .smooth: .smooth(duration: 0.4)
        case .snappy: .snappy(duration: 0.24)
        case .none: nil
        }
    }
}

extension Color {
    static let notchPrimary = Color.white
    static let notchSecondary = Color.white.opacity(0.62)
    static let notchFill = Color.white.opacity(0.1)
    static let positive = Color(red: 0.45, green: 0.9, blue: 0.55)
    static let critical = Color(red: 1, green: 0.42, blue: 0.38)

    init?(hex: String) {
        let digits = hex.hasPrefix("#") ? String(hex.dropFirst()) : hex
        guard digits.count == 6, digits.allSatisfy(\.isHexDigit), let value = UInt32(digits, radix: 16) else { return nil }
        self.init(
            red: Double(value >> 16 & 0xFF) / 255,
            green: Double(value >> 8 & 0xFF) / 255,
            blue: Double(value & 0xFF) / 255)
    }

    var hex: String {
        guard let color = NSColor(self).usingColorSpace(.sRGB) else { return "#FFFFFF" }
        let channels = [color.redComponent, color.greenComponent, color.blueComponent]
        return "#" + channels.map { String(format: "%02X", Int(($0.clamped(to: 0...1) * 255).rounded())) }.joined()
    }
}

struct NotchButtonStyle: ButtonStyle {
    var size = 28.0
    var isSelected = false
    @State private var isHovering = false

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .frame(width: size, height: size)
            .background(Circle().fill(Color.white.opacity(isSelected ? 0.18 : isHovering ? 0.1 : 0)))
            .contentShape(Circle())
            .scaleEffect(configuration.isPressed ? 0.88 : 1)
            .animation(.snappy(duration: 0.15), value: configuration.isPressed)
            .onHover { isHovering = $0 }
    }
}

struct PillButtonStyle: ButtonStyle {
    var prominent = false

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 12, weight: .medium))
            .foregroundStyle(prominent ? Color.black : Color.notchPrimary)
            .padding(.horizontal, 12)
            .frame(height: 26)
            .background(Capsule().fill(prominent ? Color.white : Color.notchFill))
            .contentShape(Capsule())
            .opacity(configuration.isPressed ? 0.7 : 1)
    }
}

struct EmptyState<Action: View>: View {
    let symbol: String
    let message: String
    @ViewBuilder var action: Action

    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: symbol)
                .font(.system(size: 20))
                .accessibilityHidden(true)
            Text(message)
                .font(.system(size: 12))
                .multilineTextAlignment(.center)
            action
        }
        .foregroundStyle(Color.notchSecondary)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

extension EmptyState where Action == EmptyView {
    init(symbol: String, message: String) {
        self.init(symbol: symbol, message: message) { EmptyView() }
    }
}
