import Foundation
import IOKit.ps
import Observation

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

@Observable
final class BatteryMonitor {
    private(set) var state: BatteryState?
    @ObservationIgnored private let hud: HUDCenter
    @ObservationIgnored private let settings: SettingsStore

    init(hud: HUDCenter, settings: SettingsStore) {
        self.hud = hud
        self.settings = settings
    }

    func start() {
        state = Self.read()
        let context = Unmanaged.passUnretained(self).toOpaque()
        let source = IOPSNotificationCreateRunLoopSource({ context in
            guard let context else { return }
            let monitor = Unmanaged<BatteryMonitor>.fromOpaque(context).takeUnretainedValue()
            MainActor.assumeIsolated { monitor.refresh() }
        }, context)?.takeRetainedValue()
        if let source { CFRunLoopAddSource(CFRunLoopGetMain(), source, .defaultMode) }
    }

    private func refresh() {
        let previous = state
        state = Self.read()
        guard settings.current.hud.battery, let state, let previous,
              let event = state.event(after: previous, lowLevel: settings.current.hud.lowBatteryLevel) else { return }
        hud.show(event)
    }

    private static func read() -> BatteryState? {
        guard let info = IOPSCopyPowerSourcesInfo()?.takeRetainedValue(),
              let sources = IOPSCopyPowerSourcesList(info)?.takeRetainedValue() as? [CFTypeRef] else { return nil }
        for source in sources {
            guard let details = IOPSGetPowerSourceDescription(info, source)?.takeUnretainedValue() as? [String: Any],
                  details[kIOPSTypeKey] as? String == kIOPSInternalBatteryType,
                  let level = details[kIOPSCurrentCapacityKey] as? Int else { continue }
            return BatteryState(level: level, isPluggedIn: details[kIOPSPowerSourceStateKey] as? String == kIOPSACPowerValue)
        }
        return nil
    }
}

