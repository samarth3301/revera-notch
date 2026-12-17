import AppKit
import Observation

@Observable
final class CountdownTimer {
    private(set) var countdown: Countdown?
    @ObservationIgnored private let hud: HUDCenter
    @ObservationIgnored private let settings: SettingsStore
    @ObservationIgnored private var completion: Task<Void, Never>?

    init(hud: HUDCenter, settings: SettingsStore) {
        self.hud = hud
        self.settings = settings
    }

    func start(minutes: Int) {
        countdown = Countdown(duration: Double(minutes) * 60, startingAt: .now)
        scheduleCompletion()
    }

    func togglePause() {
        countdown?.togglePause(at: .now)
        scheduleCompletion()
    }

    func extend(byMinutes minutes: Int) {
        countdown?.extend(by: Double(minutes) * 60)
        scheduleCompletion()
    }

    func stop() {
        countdown = nil
        completion?.cancel()
    }

    private func scheduleCompletion() {
        completion?.cancel()
        guard let countdown, !countdown.isPaused else { return }
        completion = Task { [weak self] in
            try? await Task.sleep(for: .seconds(countdown.remaining(at: .now)), clock: .continuous)
            if !Task.isCancelled { self?.finish() }
        }
    }

    private func finish() {
        countdown = nil
        NSSound(named: settings.current.timer.sound)?.play()
        hud.show(HUDEvent(symbol: "timer", level: 1, message: "Time's up", tone: .positive))
    }
}
