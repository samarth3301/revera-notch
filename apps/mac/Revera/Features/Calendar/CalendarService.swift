import EventKit
import Observation
import SwiftUI

@Observable
final class CalendarService {
    private(set) var entries: [AgendaEntry] = []
    private(set) var eventAccess = EKEventStore.authorizationStatus(for: .event)
    private(set) var reminderAccess = EKEventStore.authorizationStatus(for: .reminder)

    @ObservationIgnored private let store = EKEventStore()
    @ObservationIgnored private let settings: SettingsStore
    @ObservationIgnored private var changes: Task<Void, Never>?

    init(settings: SettingsStore) {
        self.settings = settings
    }

    func start() {
        changes = Task { [weak self] in
            for await _ in NotificationCenter.default.notifications(named: .EKEventStoreChanged).map({ _ in () }) {
                await self?.refresh()
            }
        }
    }

    func requestEventAccess() async {
        _ = try? await store.requestFullAccessToEvents()
        await refresh()
    }

    func requestReminderAccess() async {
        _ = try? await store.requestFullAccessToReminders()
        await refresh()
    }

    func refresh() async {
        eventAccess = EKEventStore.authorizationStatus(for: .event)
        reminderAccess = EKEventStore.authorizationStatus(for: .reminder)
        let preferences = settings.current.calendar
        let now = Date.now
        let today = Calendar.current.startOfDay(for: now)
        guard let end = Calendar.current.date(byAdding: .day, value: preferences.daysAhead, to: today) else { return }

        var found: [AgendaEntry] = []
        if eventAccess == .fullAccess {
            let predicate = store.predicateForEvents(withStart: today, end: end, calendars: nil)
            found += store.events(matching: predicate).map(AgendaEntry.init(event:))
        }
        if preferences.showReminders, reminderAccess == .fullAccess {
            let predicate = store.predicateForIncompleteReminders(
                withDueDateStarting: today, ending: end, calendars: nil)
            found += await reminders(matching: predicate)
        }
        entries = found
            .filter { $0.isReminder || $0.end > now }
            .filter { preferences.showAllDayEvents || !$0.isAllDay }
            .sorted { $0.start < $1.start }
    }

    private func reminders(matching predicate: NSPredicate) async -> [AgendaEntry] {
        await withCheckedContinuation { continuation in
            store.fetchReminders(matching: predicate) { @Sendable reminders in
                continuation.resume(returning: (reminders ?? []).compactMap(AgendaEntry.init(reminder:)))
            }
        }
    }

    func open(_ entry: AgendaEntry) {
        let app = entry.isReminder ? "com.apple.reminders" : "com.apple.iCal"
        guard let url = NSWorkspace.shared.urlForApplication(withBundleIdentifier: app) else { return }
        NSWorkspace.shared.openApplication(at: url, configuration: .init())
    }
}
