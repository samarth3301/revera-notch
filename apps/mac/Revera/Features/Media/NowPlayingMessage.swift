import Foundation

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
