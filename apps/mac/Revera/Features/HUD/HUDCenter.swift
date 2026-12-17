import Foundation
import Observation

/// Short-lived notices shown in the closed notch. Call `show` from any feature.
@Observable
final class HUDCenter {
    private(set) var current: HUDEvent?
    @ObservationIgnored private var dismissal: Task<Void, Never>?
    @ObservationIgnored private let settings: SettingsStore

    init(settings: SettingsStore) {
        self.settings = settings
    }

    func show(_ event: HUDEvent) {
        current = event
        dismissal?.cancel()
        dismissal = Task { [weak self, duration = settings.current.hud.duration] in
            try? await Task.sleep(for: .seconds(duration))
            if !Task.isCancelled { self?.current = nil }
        }
    }
}
