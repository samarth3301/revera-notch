import AppKit
import Observation

struct Countdown: Equatable {
    private(set) var duration: TimeInterval
    private var endsAt: Date?
    private var pausedRemaining: TimeInterval?

    init(duration: TimeInterval, startingAt now: Date) {
        self.duration = duration
        endsAt = now.addingTimeInterval(duration)
    }

    var isPaused: Bool { pausedRemaining != nil }

    func remaining(at now: Date) -> TimeInterval {
        pausedRemaining ?? max(0, endsAt?.timeIntervalSince(now) ?? 0)
    }

    func progress(at now: Date) -> Double {
        duration > 0 ? 1 - remaining(at: now) / duration : 1
    }

    mutating func togglePause(at now: Date) {
        if let pausedRemaining {
            endsAt = now.addingTimeInterval(pausedRemaining)
            self.pausedRemaining = nil
        } else {
            pausedRemaining = remaining(at: now)
        }
    }

    mutating func extend(by seconds: TimeInterval) {
        duration += seconds
        if let pausedRemaining {
            self.pausedRemaining = pausedRemaining + seconds
        } else {
            endsAt?.addTimeInterval(seconds)
        }
    }
}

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
