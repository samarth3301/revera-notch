import SwiftUI

/// Creates every service once and wires them together.
final class AppContext {
    static let shared = AppContext()

    let settings = SettingsStore()
    let hud: HUDCenter
    let nowPlaying: NowPlayingService
    let battery: BatteryMonitor
    let calendar: CalendarService
    let shelf: ShelfStore
    let timer: CountdownTimer
    let systemHUD: SystemHUD
    private var appliedCalendar: AppSettings.Calendar?
    private(set) lazy var notch = NotchCoordinator(app: self)
    private lazy var settingsWindow = SettingsWindow(app: self)

    private init() {
        hud = HUDCenter(settings: settings)
        nowPlaying = NowPlayingService(settings: settings)
        battery = BatteryMonitor(hud: hud, settings: settings)
        calendar = CalendarService(settings: settings)
        shelf = ShelfStore(settings: settings)
        timer = CountdownTimer(hud: hud, settings: settings)
        systemHUD = SystemHUD(hud: hud, settings: settings)
    }

    func start() {
        battery.start()
        calendar.start()
        shelf.start()
        systemHUD.canShowHUD = { [weak self] in self?.notch.hasNotch ?? false }
        systemHUD.start()
        notch.start()
        nowPlaying.onTrackChange = { [weak self] in self?.announceTrack() }
        settings.onChange = { [weak self] in self?.applySettings() }
        applySettings()
    }

    func stop() {
        settings.saveNow()
        shelf.save()
        nowPlaying.stop()
    }

    func showSettings() {
        notch.close()
        settingsWindow.show()
    }

    func perform(_ command: URLCommand) {
        switch command {
        case .open(let tab): notch.open(tab)
        case .close: notch.close()
        case .toggle: notch.toggle()
        case .settings: showSettings()
        case .startTimer(let minutes): if timer.countdown == nil { timer.start(minutes: minutes) }
        case .stopTimer: timer.stop()
        }
    }

    private func applySettings() {
        settings.current.media.enabled ? nowPlaying.start() : nowPlaying.stop()
        systemHUD.applySettings()
        notch.applySettings()
        if settings.current.calendar != appliedCalendar {
            appliedCalendar = settings.current.calendar
            Task { await calendar.refresh() }
        }
    }

    private func announceTrack() {
        guard settings.current.media.announceTrackChanges, settings.current.media.showWhenClosed,
              let item = nowPlaying.item else { return }
        hud.show(HUDEvent(message: item.artist.isEmpty ? item.title : "\(item.title), \(item.artist)"))
    }
}

extension View {
    func services(from app: AppContext) -> some View {
        environment(app.settings)
            .environment(app.hud)
            .environment(app.nowPlaying)
            .environment(app.battery)
            .environment(app.calendar)
            .environment(app.shelf)
            .environment(app.timer)
    }
}
