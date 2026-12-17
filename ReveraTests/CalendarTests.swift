import Foundation
import Testing
@testable import Revera

struct MeetingLinkTests {
    @Test(arguments: [
        "https://zoom.us/j/123456", "https://us02web.zoom.us/j/123456?pwd=abc", "https://meet.google.com/abc-defg-hij",
        "https://teams.microsoft.com/l/meetup-join/abc", "https://acme.webex.com/meet/room",
    ])
    func findsMeetingInsideText(link: String) {
        #expect(MeetingLink.find(in: ["Join here: \(link) to talk"])?.absoluteString == link)
    }

    @Test(arguments: [
        "https://zoom.us.evil.com/j/1", "https://evilzoom.us/j/1", "https://zoom.us@evil.com/j/1",
        "https://evil.com/zoom.us/j/1", "https://evil.com/?next=https://zoom.us/j/1",
        "http://zoom.us/j/1", "ftp://zoom.us/j/1", "https://example.com", "No link", "",
    ])
    func rejectsEverythingElse(text: String) {
        #expect(MeetingLink.find(in: [text]) == nil)
    }

    @Test func skipsMissingTextAndOtherLinks() {
        let url = MeetingLink.find(in: [nil, "https://example.com", "https://example.com https://whereby.com/room"])
        #expect(url?.absoluteString == "https://whereby.com/room")
        #expect(MeetingLink.find(in: []) == nil)
    }
}

struct AgendaTimeTests {
    private let calendar = Calendar(identifier: .gregorian)

    private func date(day: Int = 14, _ hour: Int, _ minute: Int = 0, second: Int = 0) throws -> Date {
        try #require(calendar.date(from: DateComponents(
            year: 2026, month: 1, day: day, hour: hour, minute: minute, second: second)))
    }

    private func label(
        start: Date, end: Date? = nil, isAllDay: Bool = false, isReminder: Bool = false
    ) throws -> String {
        let entry = AgendaEntry(
            id: "1", title: "Standup", start: start, end: end ?? start + 1800, isAllDay: isAllDay,
            color: .white, isReminder: isReminder)
        return AgendaTime.label(for: entry, now: try date(10), calendar: calendar)
    }

    private func time(_ date: Date) -> String {
        date.formatted(date: .omitted, time: .shortened)
    }

    private func weekday(_ date: Date) -> String {
        date.formatted(.dateTime.weekday(.wide))
    }

    @Test func soonCountsMinutesRoundedUp() throws {
        #expect(try label(start: date(10, 0, second: 1)) == "In 1 min")
        #expect(try label(start: date(10, 4, second: 30)) == "In 5 min")
        #expect(try label(start: date(11)) == "In 60 min")
    }

    @Test func laterShowsTimeAndDay() throws {
        let today = try date(11, 1)
        let tomorrow = try date(day: 15, 9)
        #expect(try label(start: today) == time(today))
        #expect(try label(start: tomorrow) == "\(weekday(tomorrow)), \(time(tomorrow))")
    }

    @Test func ongoingShowsTheEnd() throws {
        let end = try date(10, 30)
        #expect(try label(start: date(10), end: end) == "Until \(time(end))")
        #expect(try label(start: date(day: 13, 23), end: end) == "Until \(time(end))")
    }

    @Test func allDayOmitsTime() throws {
        let tomorrow = try date(day: 15, 0)
        #expect(try label(start: date(0), end: tomorrow, isAllDay: true) == "All day")
        #expect(try label(start: date(day: 13, 0), end: tomorrow, isAllDay: true) == "All day")
        #expect(try label(start: tomorrow, isAllDay: true) == weekday(tomorrow))
    }

    @Test func remindersShowTheirDueTime() throws {
        let overdue = try date(9)
        let tomorrow = try date(day: 15, 9)
        #expect(try label(start: overdue, end: overdue, isReminder: true) == time(overdue))
        #expect(try label(start: tomorrow, end: tomorrow, isReminder: true) == "\(weekday(tomorrow)), \(time(tomorrow))")
    }
}
