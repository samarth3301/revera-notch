import Foundation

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

    /// Just after a moment the whole seconds left change, so a once-a-second clock from here is never late.
    var clockAnchor: Date {
        (endsAt ?? .distantPast).addingTimeInterval(0.001 - duration)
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
