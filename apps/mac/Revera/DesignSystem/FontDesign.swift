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
