import AppKit

/// Keeps one notch window per chosen display and routes system-wide input to them.
final class NotchCoordinator {
    private let app: AppContext
    private var controllers: [CGDirectDisplayID: NotchWindowController] = [:]
    private var eventMonitors: [Any] = []
    private let hotKey = HotKey()
    private var registeredShortcut: Shortcut?
    private let dragPasteboard = NSPasteboard(name: .drag)
    private var dragChangeCount = 0

    init(app: AppContext) {
        self.app = app
    }

    func start() {
        syncDisplays()
        registerShortcut()
        monitorEvents()
        observe(NSApplication.didChangeScreenParametersNotification, in: .default) { $0.syncDisplays() }
        let workspace = NSWorkspace.shared.notificationCenter
        for name in [NSWorkspace.activeSpaceDidChangeNotification, NSWorkspace.didActivateApplicationNotification] {
            observe(name, in: workspace) { $0.updateFullscreen() }
        }
        observe(NSWorkspace.activeSpaceDidChangeNotification, in: workspace) { coordinator in
            coordinator.controllers.values.forEach { $0.repin() }
        }
    }

    func applySettings() {
        syncDisplays()
        updateFullscreen()
        registerShortcut()
    }

    var hasNotch: Bool { !controllers.isEmpty }

    func setPinned(_ isPinned: Bool) {
        controllers.values.forEach { $0.isPinned = isPinned }
    }

    func open(_ tab: NotchTab?) { activeController?.open(tab) }
    func close() { controllers.values.forEach { $0.close() } }
    func toggle() { activeController?.toggle() }

    private var activeController: NotchWindowController? {
        let pointerScreen = NSScreen.screens.first { NSMouseInRect(NSEvent.mouseLocation, $0.frame, false) }
        return pointerScreen.flatMap { controllers[$0.displayID] } ?? controllers.values.first
    }

    private func syncDisplays() {
        let screens = chosenScreens
        let wanted = Set(screens.map(\.displayID))
        for (id, controller) in controllers where !wanted.contains(id) {
            controller.tearDown()
            controllers[id] = nil
        }
        for screen in screens {
            if let controller = controllers[screen.displayID] {
                controller.place(on: screen)
            } else {
                controllers[screen.displayID] = NotchWindowController(screen: screen, app: app)
            }
        }
    }

    private var chosenScreens: [NSScreen] {
        switch app.settings.current.general.displays {
        case .all: NSScreen.screens
        case .builtIn: NSScreen.screens.filter { $0.safeAreaInsets.top > 0 }
        case .main: Array(NSScreen.screens.prefix(1))
        }
    }

    private func updateFullscreen() {
        for screen in NSScreen.screens {
            controllers[screen.displayID]?.updateFullscreen(on: screen)
        }
    }

    private func registerShortcut() {
        let shortcut = app.settings.current.general.toggleShortcut
        guard shortcut != registeredShortcut else { return }
        registeredShortcut = shortcut
        hotKey.register(shortcut) { [weak self] in self?.toggle() }
    }

    private func monitorEvents() {
        let pointerEvents: NSEvent.EventTypeMask = [.mouseMoved, .leftMouseDown, .leftMouseDragged]
        if let monitor = NSEvent.addGlobalMonitorForEvents(matching: pointerEvents, handler: { [weak self] event in
            self?.handlePointer(event)
        }) { eventMonitors.append(monitor) }
        if let monitor = NSEvent.addLocalMonitorForEvents(matching: pointerEvents.union(.scrollWheel), handler: { [weak self] event in
            if event.type == .scrollWheel {
                self?.controllers.values.forEach { $0.handleScroll(event) }
            } else {
                self?.handlePointer(event)
            }
            return event
        }) { eventMonitors.append(monitor) }
    }

    private func handlePointer(_ event: NSEvent) {
        let point = NSEvent.mouseLocation
        switch event.type {
        case .leftMouseDown:
            dragChangeCount = dragPasteboard.changeCount
            controllers.values.forEach { $0.pointerPressed(at: point) }
        case .leftMouseDragged:
            let isDraggingFiles = dragPasteboard.changeCount != dragChangeCount
                && dragPasteboard.types?.contains(.fileURL) == true
            controllers.values.forEach { $0.pointerMoved(to: point, isDraggingFiles: isDraggingFiles) }
        default:
            controllers.values.forEach { $0.pointerMoved(to: point) }
        }
    }

    private func observe(
        _ name: Notification.Name, in center: NotificationCenter, perform action: @escaping (NotchCoordinator) -> Void
    ) {
        Task { [weak self] in
            for await _ in center.notifications(named: name).map({ _ in () }) {
                guard let self else { return }
                action(self)
            }
        }
    }
}

private extension NSScreen {
    var displayID: CGDirectDisplayID {
        deviceDescription[NSDeviceDescriptionKey("NSScreenNumber")] as? CGDirectDisplayID ?? 0
    }
}
