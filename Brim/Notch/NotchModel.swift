import Observation
import SwiftUI

/// State of the notch on one display.
@Observable
final class NotchModel {
    var metrics: NotchMetrics
    var tab: NotchTab
    private(set) var isOpen = false
    var isHovering = false
    var isDropTargeted = false
    var isInFullscreen = false

    @ObservationIgnored let app: AppContext

    init(metrics: NotchMetrics, app: AppContext) {
        self.metrics = metrics
        self.app = app
        tab = app.settings.current.layout.tabs.first ?? .home
    }

    var activity: LiveActivity {
        if let event = app.hud.current { return .hud(event) }
        if isInFullscreen { return .idle }
        if app.timer.countdown != nil { return .timer }
        let media = app.settings.current.media
        if media.enabled, media.showWhenClosed, !app.nowPlaying.isIdle { return .media }
        return .idle
    }

    var visibleSize: CGSize {
        let appearance = app.settings.current.appearance
        if isOpen { return CGSize(width: appearance.openWidth, height: appearance.openHeight) }
        return NotchLayout.closedSize(
            notch: metrics.size, activity: activity, isHovering: isHovering, appearance: appearance)
    }

    /// A drawn notch would cover content in fullscreen, unlike the real one.
    var isInvisible: Bool {
        isInFullscreen && !metrics.isHardware && !isOpen && activity == .idle
    }

    func open(_ requested: NotchTab? = nil) {
        let tabs = app.settings.current.layout.tabs
        if let requested, tabs.contains(requested) { tab = requested }
        if !tabs.contains(tab) { tab = tabs.first ?? .home }
        guard !isOpen else { return }
        isOpen = true
        if app.settings.current.general.haptics {
            NSHapticFeedbackManager.defaultPerformer.perform(.alignment, performanceTime: .now)
        }
    }

    func close() {
        isOpen = false
        isDropTargeted = false
    }
}
