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
