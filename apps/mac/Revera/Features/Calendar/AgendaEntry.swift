import EventKit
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
