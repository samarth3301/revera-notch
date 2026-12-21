import AppKit
import SwiftUI

/// Owns the window for one display and decides when it opens, closes and takes the mouse.
final class NotchWindowController {
    let model: NotchModel
    var isPinned = false {
        didSet {
            guard isPinned != oldValue else { return }
            isPinned ? model.open() : close()
        }
    }

    private let app: AppContext
    private let panel: NotchPanel
    /// Only a real notch gets a private Space; it belongs to one display and cannot follow the panel.
    private let space: NotchSpace?
    private var screenFrame = CGRect.zero
    private var swipe = SwipeRecognizer()
    private var isPointerInside = false
    /// Opening from a shortcut leaves the pointer elsewhere; only leaving after a visit should close it.
    private var hasPointerVisited = false
    private var pressBeganInside = false
    private var pendingOpen: Task<Void, Never>?
    private var pendingClose: Task<Void, Never>?
    private var tracking: Task<Void, Never>?

    init(screen: NSScreen, app: AppContext) {
        self.app = app
        let metrics = NotchMetrics(screen: screen, simulatedWidth: app.settings.current.appearance.simulatedNotchWidth)
        model = NotchModel(metrics: metrics, app: app)
        panel = NotchPanel(content: NotchView(model: model).services(from: app))
        space = metrics.isHardware ? NotchSpace() : nil
        place(on: screen)
        panel.orderFrontRegardless()
        space?.take(panel)
    }

    /// A Space change and any order-front put the panel back on the active desktop; re-weld it.
    func repin() {
        panel.orderFrontRegardless()
        space?.stick()
    }

    func tearDown() {
        [pendingOpen, pendingClose, tracking].forEach { $0?.cancel() }
        panel.close()
    }

    func place(on screen: NSScreen) {
        let appearance = app.settings.current.appearance
        screenFrame = screen.frame
        let metrics = NotchMetrics(screen: screen, simulatedWidth: appearance.simulatedNotchWidth)
        if model.metrics != metrics { model.metrics = metrics }
        panel.setFrame(
            NotchLayout.topCentered(NotchLayout.windowSize(appearance: appearance), in: screenFrame), display: true)
    }

    func updateFullscreen(on screen: NSScreen) {
        let isFullscreen = app.settings.current.general.hideInFullscreen && FullscreenDetector.isFullscreen(screen)
        if model.isInFullscreen != isFullscreen { model.isInFullscreen = isFullscreen }
    }

    func open(_ tab: NotchTab? = nil) {
        pendingClose?.cancel()
        pendingClose = nil
        hasPointerVisited = isPointerInside
        model.open(tab)
        panel.orderFrontRegardless()
        space?.stick()
        startTracking()
    }

    func close() {
        guard !isPinned else { return }
        pendingOpen?.cancel()
        model.close()
    }

    func toggle() {
        model.isOpen ? close() : open()
    }

    // MARK: Pointer

    func pointerMoved(to point: CGPoint, isDraggingFiles: Bool = false) {
        if isDraggingFiles, opensForDrag(at: point) { open(.shelf) }

        let isInside = hitArea.contains(point)
        if isInside != isPointerInside {
            isPointerInside = isInside
            panel.ignoresMouseEvents = !isInside
            isInside ? pointerEntered() : pointerLeft()
        }
        if !isInside { closeIfAbandoned() }
    }

    func pointerPressed(at point: CGPoint) {
        pressBeganInside = hitArea.contains(point)
        if model.isOpen, !pressBeganInside { close() }
    }

    private var hitArea: CGRect {
        if model.isInvisible { return .null }
        var area = NotchLayout.topCentered(model.visibleSize, in: screenFrame)
        // The pointer can rest exactly on the top edge, which a plain rect excludes.
        area.size.height += 2
        return area
    }

    private func opensForDrag(at point: CGPoint) -> Bool {
        let settings = app.settings.current
        guard !model.isOpen, settings.shelf.openWhenDraggingFiles, settings.layout.tabs.contains(.shelf) else { return false }
        return hitArea.insetBy(dx: -40, dy: -24).contains(point)
    }

    private func pointerEntered() {
        hasPointerVisited = true
        pendingClose?.cancel()
        pendingClose = nil
        startTracking()
        guard !model.isOpen else { return }
        model.isHovering = true
        let general = app.settings.current.general
        guard general.openTrigger == .hover, !model.isInFullscreen else { return }
        pendingOpen = Task { [weak self] in
            try? await Task.sleep(for: .seconds(general.openDelay))
            if !Task.isCancelled { self?.open() }
        }
    }

    private func pointerLeft() {
        model.isHovering = false
        pendingOpen?.cancel()
    }

    private func closeIfAbandoned() {
        if NSEvent.pressedMouseButtons == 0 { pressBeganInside = false }
        let isMenuOpen = RunLoop.main.currentMode == .eventTracking
        guard model.isOpen, hasPointerVisited, !pressBeganInside, !isMenuOpen, pendingClose == nil else { return }
        pendingClose = Task { [weak self, delay = app.settings.current.general.closeDelay] in
            try? await Task.sleep(for: .seconds(delay))
            guard let self, !Task.isCancelled else { return }
            pendingClose = nil
            if !isPointerInside { close() }
        }
    }

    /// Mouse-moved events stop arriving over our own inactive panel, so poll while the pointer matters.
    private func startTracking() {
        guard tracking == nil else { return }
        tracking = Task { [weak self] in
            while let self, !Task.isCancelled, isPointerInside || model.isOpen {
                pointerMoved(to: NSEvent.mouseLocation)
                try? await Task.sleep(for: .milliseconds(80))
            }
            self?.tracking = nil
        }
    }

    // MARK: Trackpad

    func handleScroll(_ event: NSEvent) {
        guard event.window === panel, app.settings.current.general.gestures, !isOverScrollView(event) else { return }
        let phase: SwipeRecognizer.Phase
        switch event.phase {
        case .began: phase = .began
        case .changed: phase = .changed
        case .ended, .cancelled: phase = .ended
        default: return
        }
        let direction = event.isDirectionInvertedFromDevice ? 1.0 : -1.0
        let detected = swipe.track(
            dx: event.scrollingDeltaX * direction, dy: event.scrollingDeltaY * direction, phase: phase)
        switch detected {
        case .down: open()
        case .up: close()
        case .left: app.nowPlaying.perform(.next)
        case .right: app.nowPlaying.perform(.previous)
        case nil: break
        }
    }

    private func isOverScrollView(_ event: NSEvent) -> Bool {
        guard let hit = panel.contentView?.hitTest(event.locationInWindow) else { return false }
        return hit is NSScrollView || hit.enclosingScrollView != nil
    }
}
