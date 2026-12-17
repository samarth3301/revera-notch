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

    func isSameTrack(as other: NowPlaying?) -> Bool {
        title == other?.title && artist == other?.artist && album == other?.album
    }
}

/// One line of JSON from the helper. See NowPlayingHelper.m.
struct NowPlayingMessage: Decodable {
    var title: String?
    var artist: String?
    var album: String?
    var duration: Double?
    var elapsed: Double?
    var rate: Double?
    var timestamp: Double?
    var isPlaying: Bool
    var bundleID: String?
    /// Absent when unchanged, empty when the track has none.
    var artwork: String?

    private static let longestDuration: TimeInterval = 1_000_000

    func item(now: Date = .now) -> NowPlaying? {
        guard let title, !title.isEmpty else { return nil }
        let reportedRate = rate ?? 1
        let reportedDuration = duration ?? 0
        return NowPlaying(
            title: title, artist: artist ?? "", album: album ?? "", duration: (0...Self.longestDuration).contains(reportedDuration) ? reportedDuration : 0,
            isPlaying: isPlaying, bundleID: bundleID, reportedElapsed: (elapsed ?? 0).clamped(to: 0...Self.longestDuration),
            reportedAt: timestamp.map(Date.init(timeIntervalSince1970:)) ?? now,
            rate: reportedRate > 0 ? reportedRate : 1)
    }
}
