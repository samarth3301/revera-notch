import Foundation

nonisolated enum MeetingLink {
    private static let hosts = ["zoom.us", "meet.google.com", "teams.microsoft.com", "teams.live.com", "webex.com", "whereby.com", "facetime.apple.com"]

    static func find(in texts: [String?]) -> URL? {
        let detector = try? NSDataDetector(types: NSTextCheckingResult.CheckingType.link.rawValue)
        for text in texts.compactMap(\.self) {
            let matches = detector?.matches(in: text, range: NSRange(text.startIndex..., in: text)) ?? []
            if let url = matches.compactMap(\.url).first(where: isMeeting) { return url }
        }
        return nil
    }

    private static func isMeeting(_ url: URL) -> Bool {
        guard url.scheme == "https", let host = url.host()?.lowercased() else { return false }
        return hosts.contains { host == $0 || host.hasSuffix("." + $0) }
    }
}
