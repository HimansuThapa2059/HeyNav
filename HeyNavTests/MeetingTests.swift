import Foundation
import Testing
@testable import HeyNav

struct MeetingTests {
    private var calendar: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Asia/Kathmandu")!
        return calendar
    }

    /// Tuesday 25 August 2026, 14:30.
    private var now: Date {
        calendar.date(from: DateComponents(year: 2026, month: 8, day: 25, hour: 14, minute: 30))!
    }

    private func meeting(_ id: String = "a", inMinutes start: Double, lasting length: Double = 30) -> Meeting {
        let startDate = now.addingTimeInterval(start * 60)
        return Meeting(id: id, title: id, startDate: startDate, endDate: startDate.addingTimeInterval(length * 60))
    }

    private func timing(_ minutes: Double) -> String {
        meeting(inMinutes: minutes)
            .timing(at: now, calendar: calendar, locale: Locale(identifier: "en_US"))
            .replacingOccurrences(of: "\u{202F}", with: " ")
    }

    @Test func timingNamesTheDayUnlessItIsToday() {
        #expect(timing(-5) == "now")
        #expect(timing(0) == "now")
        #expect(timing(12) == "in 12 min")
        #expect(timing(60) == "in 60 min")
        #expect(timing(90) == "4:00 PM")
        #expect(timing(24 * 60) == "Tomorrow 2:30 PM")
        #expect(timing(2 * 24 * 60) == "Thu 2:30 PM")
        #expect(timing(10 * 24 * 60) == "Sep 4 2:30 PM")
    }

    @Test func aMeetingThatJustStartedStaysInTheMenuBar() {
        let list = [meeting("current", inMinutes: -5), meeting("next", inMinutes: 25)]
        #expect(Meeting.mostRelevant(in: list, at: now)?.id == "current")
    }

    @Test func aLongRunningMeetingGivesWayToTheNext() {
        let long = meeting("long", inMinutes: -120, lasting: 480)
        #expect(Meeting.mostRelevant(in: [long, meeting("next", inMinutes: 25)], at: now)?.id == "next")
        #expect(Meeting.mostRelevant(in: [long], at: now)?.id == "long")
    }

    @Test func finishedMeetingsAreIgnored() {
        #expect(Meeting.mostRelevant(in: [meeting(inMinutes: -60)], at: now) == nil)
    }

    @Test func findsVideoLinks() {
        let notes = "Agenda: https://example.com/doc\nJoin: https://us02web.zoom.us/j/123?pwd=x"
        #expect(Meeting.joinURL(in: [nil, "Room 4", notes])?.host() == "us02web.zoom.us")
        #expect(Meeting.joinURL(in: ["https://meet.google.com/abc-defg-hij"]) != nil)
    }

    @Test func ignoresLinksThatOnlyLookLikeVideoServices() {
        #expect(Meeting.joinURL(in: ["https://zoom.us.evil.example/j/1", "https://notzoom.us/j/1"]) == nil)
        #expect(Meeting.joinURL(in: ["http://zoom.us/j/1"]) == nil)
        #expect(Meeting.joinURL(in: [nil, "", "Room 4"]) == nil)
    }
}
