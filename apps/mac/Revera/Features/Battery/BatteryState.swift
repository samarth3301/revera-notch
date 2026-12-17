import Foundation

struct BatteryState: Equatable {
    var level: Int
    var isPluggedIn: Bool

    var symbol: String {
        if isPluggedIn { return "battery.100percent.bolt" }
        return switch level {
        case ..<13: "battery.0percent"
        case ..<38: "battery.25percent"
        case ..<63: "battery.50percent"
        case ..<88: "battery.75percent"
        default: "battery.100percent"
        }
    }

    /// What to announce when the battery goes from `previous` to this state.
    func event(after previous: BatteryState, lowLevel: Int) -> HUDEvent? {
        let fraction = Double(level) / 100
        if isPluggedIn != previous.isPluggedIn {
            return HUDEvent(symbol: symbol, level: fraction, tone: isPluggedIn ? .positive : .normal)
        }
        if !isPluggedIn, level <= lowLevel, previous.level > lowLevel {
            return HUDEvent(symbol: symbol, level: fraction, message: "Battery is low", tone: .critical)
        }
        return nil
    }
}
