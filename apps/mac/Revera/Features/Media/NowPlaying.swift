import Foundation

struct NowPlaying: Equatable {
    var title: String
    var artist: String
    var album: String
    var duration: TimeInterval
    var isPlaying: Bool
    var bundleID: String?

    /// Playback position when the source last reported it.
    var reportedElapsed: TimeInterval
    var reportedAt: Date
    var rate: Double

    func elapsed(at date: Date) -> TimeInterval {
        let moved = isPlaying ? date.timeIntervalSince(reportedAt) * rate : 0
        let position = max(0, reportedElapsed + moved)
        return duration > 0 ? min(position, duration) : position
    }

    func progress(at date: Date) -> Double {
        duration > 0 ? elapsed(at: date) / duration : 0
    }

    /// Nil while the position is not moving towards the end.
    func secondsUntilEnd(at date: Date) -> TimeInterval? {
        guard isPlaying, duration > 0, rate > 0 else { return nil }
        let remaining = (duration - elapsed(at: date)) / rate
        return remaining > 0 ? remaining : nil
    }

    func isSameTrack(as other: NowPlaying?) -> Bool {
        title == other?.title && artist == other?.artist && album == other?.album
    }
}
