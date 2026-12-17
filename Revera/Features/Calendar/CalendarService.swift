import EventKit
import Observation
import SwiftUI

struct AgendaEntry: Identifiable, Equatable {
    var id: String
    var title: String
    var start: Date
    var end: Date
    var isAllDay: Bool
    var color: Color
    var meetingURL: URL?
    var isReminder = false
}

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

nonisolated extension AgendaEntry {
    init(event: EKEvent) {
        self.init(
            id: "\(event.calendarItemIdentifier)-\(event.startDate.timeIntervalSince1970)",
            title: event.title ?? "Untitled", start: event.startDate, end: event.endDate, isAllDay: event.isAllDay,
            color: Color(cgColor: event.calendar.cgColor),
            meetingURL: MeetingLink.find(in: [event.url?.absoluteString, event.location, event.notes]))
    }

    init?(reminder: EKReminder) {
        guard let components = reminder.dueDateComponents,
              let due = Calendar.current.date(from: components) else { return nil }
        self.init(
            id: reminder.calendarItemIdentifier, title: reminder.title ?? "Untitled", start: due, end: due,
            isAllDay: components.hour == nil, color: Color(cgColor: reminder.calendar.cgColor), isReminder: true)
    }
}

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
