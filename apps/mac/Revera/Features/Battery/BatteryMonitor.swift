import Foundation
import IOKit.ps
import Observation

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
