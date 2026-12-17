import Foundation

/// Turns trackpad scroll events into at most one swipe per gesture.
struct SwipeRecognizer {
    enum Swipe: Equatable { case up, down, left, right }
    enum Phase { case began, changed, ended }

    private static let threshold = 40.0
    private var travel = CGSize.zero
    private var hasFired = false

    mutating func track(dx: Double, dy: Double, phase: Phase) -> Swipe? {
        if phase == .began { self = SwipeRecognizer() }
        guard phase != .ended, !hasFired else { return nil }
        travel.width += dx
        travel.height += dy
        let isVertical = abs(travel.height) > abs(travel.width)
        guard max(abs(travel.width), abs(travel.height)) >= Self.threshold else { return nil }
        hasFired = true
        if isVertical { return travel.height > 0 ? .down : .up }
        return travel.width > 0 ? .right : .left
    }
}
