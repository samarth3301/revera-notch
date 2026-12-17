import Foundation

enum AgendaTime {
    static func label(for entry: AgendaEntry, now: Date, calendar: Calendar = .current) -> String {
        let isToday = calendar.isDate(entry.start, inSameDayAs: now) || entry.start < now
        let day = isToday ? "" : entry.start.formatted(.dateTime.weekday(.wide))
        if entry.isAllDay { return isToday ? "All day" : day }
        let time = entry.start.formatted(date: .omitted, time: .shortened)
        if entry.isReminder { return isToday ? time : "\(day), \(time)" }
        if entry.start <= now { return "Until \(entry.end.formatted(date: .omitted, time: .shortened))" }
        let minutes = Int((entry.start.timeIntervalSince(now) / 60).rounded(.up))
        if minutes <= 60 { return "In \(minutes) min" }
        return isToday ? time : "\(day), \(time)"
    }
}
