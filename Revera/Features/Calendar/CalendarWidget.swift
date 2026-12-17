import SwiftUI

struct CalendarWidget: View {
    @Environment(CalendarService.self) private var calendar

    var body: some View {
        TimelineView(.everyMinute) { context in
            HStack(alignment: .top, spacing: 14) {
                VStack(alignment: .leading, spacing: 0) {
                    Text(context.date, format: .dateTime.weekday(.abbreviated))
                        .font(.system(size: 13))
                        .foregroundStyle(Color.notchSecondary)
                    Text(context.date, format: .dateTime.day())
                        .font(.system(size: 34, weight: .semibold))
                        .fontWidth(.compressed)
                        .foregroundStyle(Color.notchPrimary)
                }
                .accessibilityElement(children: .combine)
                agenda(now: context.date)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        }
        .task { await calendar.refresh() }
    }

    @ViewBuilder
    private func agenda(now: Date) -> some View {
        let upcoming = calendar.entries.filter { $0.isReminder || $0.end > now }
        if calendar.eventAccess == .notDetermined {
            EmptyState(symbol: "calendar", message: "See what's next") {
                Button("Allow calendar access") { Task { await calendar.requestEventAccess() } }
                    .buttonStyle(PillButtonStyle())
            }
        } else if calendar.eventAccess != .fullAccess {
            EmptyState(symbol: "calendar", message: "Calendar access is off") {
                Button("Open Privacy settings") { PrivacySettings.open(.calendars) }
                    .buttonStyle(PillButtonStyle())
            }
        } else if upcoming.isEmpty {
            EmptyState(symbol: "calendar", message: "Nothing coming up")
        } else {
            ScrollView {
                VStack(alignment: .leading, spacing: 8) {
                    ForEach(upcoming) { AgendaRow(entry: $0, now: now) }
                }
            }
            .scrollIndicators(.never)
        }
    }
}

private struct AgendaRow: View {
    @Environment(CalendarService.self) private var calendar
    @Environment(\.openURL) private var openURL
    let entry: AgendaEntry
    let now: Date

    var body: some View {
        HStack(spacing: 8) {
            Button { calendar.open(entry) } label: {
                HStack(spacing: 8) {
                    Capsule().fill(entry.color).frame(width: 3, height: 28)
                    VStack(alignment: .leading, spacing: 1) {
                        Text(entry.title)
                            .font(.system(size: 12, weight: .medium))
                            .foregroundStyle(Color.notchPrimary)
                        Text(AgendaTime.label(for: entry, now: now))
                            .font(.system(size: 11))
                            .foregroundStyle(Color.notchSecondary)
                    }
                    .lineLimit(1)
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            if let url = entry.meetingURL {
                Button("Join") { openURL(url) }
                    .buttonStyle(PillButtonStyle(prominent: entry.start.timeIntervalSince(now) < 600))
            }
        }
    }
}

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
