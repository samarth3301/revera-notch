import SwiftUI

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
