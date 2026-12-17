import SwiftUI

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
