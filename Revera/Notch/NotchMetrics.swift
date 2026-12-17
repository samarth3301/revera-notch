import AppKit

struct NotchMetrics: Equatable {
    var size: CGSize
    var isHardware: Bool

    init(size: CGSize, isHardware: Bool) {
        self.size = size
        self.isHardware = isHardware
    }

    init(screen: NSScreen, simulatedWidth: Double) {
        if let left = screen.auxiliaryTopLeftArea, let right = screen.auxiliaryTopRightArea {
            size = CGSize(width: screen.frame.width - left.width - right.width, height: screen.safeAreaInsets.top)
            isHardware = true
        } else {
            let menuBarHeight = screen.frame.maxY - screen.visibleFrame.maxY
            size = CGSize(width: simulatedWidth, height: menuBarHeight.clamped(to: 24...40))
            isHardware = false
        }
    }
}

enum LiveActivity: Equatable {
    case idle
    case media
    case timer
    case hud(HUDEvent)
}

/// Sizes of the black shape. The view draws with them and the window hit-tests with them.
enum NotchLayout {
    static let hudWingWidth = 48.0
    static let messageHeight = 24.0
    static let hoverGrowth = CGSize(width: 10, height: 4)

    static func wingWidth(for activity: LiveActivity, notch: CGSize) -> Double {
        switch activity {
        case .idle: 0
        case .media: notch.height + 6
        case .timer, .hud: hudWingWidth
        }
    }

    static func closedSize(
        notch: CGSize, activity: LiveActivity, isHovering: Bool, appearance: AppSettings.Appearance
    ) -> CGSize {
        var size = notch
        size.width += wingWidth(for: activity, notch: notch) * 2
        if activity != .idle, appearance.edgeEnabled { size.height += appearance.edgeThickness + 2 }
        if case .hud(let event) = activity, event.message != nil { size.height += messageHeight }
        if isHovering {
            size.width += hoverGrowth.width
            size.height += hoverGrowth.height
        }
        return size
    }

    /// The window is larger than the shape to leave room for the shadow and the spring's overshoot.
    static func windowSize(appearance: AppSettings.Appearance) -> CGSize {
        CGSize(width: appearance.openWidth + 120, height: appearance.openHeight + 60)
    }

    static func topCentered(_ size: CGSize, in screen: CGRect) -> CGRect {
        CGRect(x: screen.midX - size.width / 2, y: screen.maxY - size.height, width: size.width, height: size.height)
    }
}
