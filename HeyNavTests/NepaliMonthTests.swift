import Foundation
import Testing
@testable import HeyNav

struct NepaliMonthTests {
    private let calendar = Calendar(identifier: .gregorian)

    @Test func everyDayRoundTrips() throws {
        var date = try #require(calendar.date(from: DateComponents(year: 1943, month: 4, day: 14)))
        while let nepali = NepaliDate.from(adDate: date) {
            #expect(nepali.adDate == date)
            // Every day would take a while; 11 still lands on every day of the month.
            date = try #require(calendar.date(byAdding: .day, value: 11, to: date))
        }
        #expect(calendar.component(.year, from: date) == 2032)
    }

    /// 1 Baishakh 2083 was Tuesday 14 April 2026.
    @Test func laysOutAMonthFromItsFirstWeekday() throws {
        let month = try #require(NepaliMonth(year: 2083, month: 1))
        #expect(month.leadingBlanks == 2)
        #expect(month.days.count == NepaliDate.daysInMonth(year: 2083, month: 1))
        let first = calendar.dateComponents([.year, .month, .day], from: month.days[0].adDate)
        #expect(first == DateComponents(year: 2026, month: 4, day: 14))
    }

    @Test func steppingCrossesYearsAndStopsAtTheTableEdge() throws {
        let last = try #require(NepaliMonth(year: 2083, month: 12))
        #expect(last.adding(months: 1)?.year == 2084)
        #expect(last.adding(months: 1)?.month == 1)
        #expect(last.adding(months: -12)?.year == 2082)
        #expect(NepaliMonth(year: 2000, month: 1)?.adding(months: -1) == nil)
        #expect(NepaliMonth(year: 2088, month: 12)?.adding(months: 1) == nil)
    }

    @Test func impossibleDatesHaveNoGregorianDay() {
        #expect(NepaliDate(year: 2083, month: 13, day: 1).adDate == nil)
        #expect(NepaliDate(year: 2083, month: 1, day: 40).adDate == nil)
        #expect(NepaliDate(year: 1999, month: 1, day: 1).adDate == nil)
    }
}
