import AppKit

enum FullscreenDetector {
    /// A fullscreen Space has no menu bar window and a normal window as wide as the display.
    static func isFullscreen(_ screen: NSScreen) -> Bool {
        guard let primary = NSScreen.screens.first,
              let windows = CGWindowListCopyWindowInfo(.optionOnScreenOnly, kCGNullWindowID) as? [[String: Any]]
        else { return false }

        // Window bounds count down from the primary display's top edge.
        let frame = CGRect(
            x: screen.frame.minX, y: primary.frame.maxY - screen.frame.maxY,
            width: screen.frame.width, height: screen.frame.height)
        let usableHeight = frame.height - screen.safeAreaInsets.top
        let menuBarLayer = Int(CGWindowLevelForKey(.mainMenuWindow))

        var hasFullWidthWindow = false
        for window in windows {
            guard let layer = window[kCGWindowLayer as String] as? Int,
                  let dictionary = window[kCGWindowBounds as String] as? NSDictionary,
                  let bounds = CGRect(dictionaryRepresentation: dictionary), frame.intersects(bounds) else { continue }
            if layer == menuBarLayer, bounds.width == frame.width, bounds.minY == frame.minY { return false }
            if layer == 0, bounds.width >= frame.width, bounds.height >= usableHeight - 2 { hasFullWidthWindow = true }
        }
        return hasFullWidthWindow
    }
}
