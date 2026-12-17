import SwiftUI

struct CalendarPane: View {
    @Binding var preferences: AppSettings.Calendar
    @Environment(CalendarService.self) private var calendar

    var body: some View {
        Section {
            if calendar.eventAccess == .notDetermined {
                Button("Allow calendar access") { Task { await calendar.requestEventAccess() } }
            } else if calendar.eventAccess != .fullAccess {
                LabeledContent("Calendar access is off.") {
                    Button("Open Privacy settings") { PrivacySettings.open(.calendars) }
                }
            }
            Stepper("Show \(preferences.daysAhead) \(preferences.daysAhead == 1 ? "day" : "days")", value: $preferences.daysAhead, in: AppSettings.Limits.daysAhead)
            Toggle("Show all-day events", isOn: $preferences.showAllDayEvents)
            Toggle("Show reminders", isOn: $preferences.showReminders)
                .onChange(of: preferences.showReminders) { _, isOn in
                    if isOn, calendar.reminderAccess == .notDetermined { Task { await calendar.requestReminderAccess() } }
                }
            if preferences.showReminders, calendar.reminderAccess == .denied {
                LabeledContent("Reminders access is off.") {
                    Button("Open Privacy settings") { PrivacySettings.open(.reminders) }
                }
            }
        }
    }
}
