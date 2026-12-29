import Foundation
@testable import HabitPlus
import Testing

@Suite("DateUtils Tests")
struct DateUtilsTests {
    @Test("Computes first weekday offset for Sunday-first calendar")
    func firstWeekdayOffsetSundayFirst() throws {
        var calendar = Calendar(identifier: .gregorian)
        calendar.firstWeekday = 1
        let utils = DateUtils(calendar: calendar)
        let date = try #require(utils.dateFromComponents(year: 2023, month: 12))
        #expect(utils.firstWeekdayOffset(for: date) == 5)
    }

    @Test("Computes first weekday offset for Monday-first calendar")
    func firstWeekdayOffsetMondayFirst() throws {
        var calendar = Calendar(identifier: .gregorian)
        calendar.firstWeekday = 2
        let utils = DateUtils(calendar: calendar)
        // Dec 1, 2023 is Friday -> with Monday-first (Mon=0..Sun=6), offset is 4.
        let date = try #require(utils.dateFromComponents(year: 2023, month: 12))
        #expect(utils.firstWeekdayOffset(for: date) == 4)
    }

    @Test("datesInMonth respects Monday-first padding")
    func datesInMonthMondayFirst() throws {
        var calendar = Calendar(identifier: .gregorian)
        calendar.firstWeekday = 2
        let utils = DateUtils(calendar: calendar)
        // Jan 1, 2023 is Sunday -> with Monday-first, 6 padding cells before Jan 1.
        let date = try #require(utils.dateFromComponents(year: 2023, month: 1, day: 1))
        let dates = utils.datesInMonth(for: date)
        #expect(dates.count == 37)
    }

    @Test("Formats month name and year using the configured calendar timezone")
    func monthNameRespectsCalendarTimeZone() throws {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = try #require(TimeZone(secondsFromGMT: 8 * 3600))
        calendar.locale = Locale(identifier: "en_US")
        let utils = DateUtils(calendar: calendar)
        // 2023-12-01 00:00:00+08:00 is 2023-11-30 16:00:00Z — must still format as December.
        let date = try #require(utils.dateFromComponents(year: 2023, month: 12, day: 1))
        #expect(utils.monthNameString(for: date) == "December")
        #expect(utils.monthYearString(for: date) == "December 2023")
    }

    @Test("Formats month and year string")
    func monthYearString() throws {
        let date = try #require(DateUtils.shared.dateFromComponents(year: 2023, month: 12))
        #expect(DateUtils.shared.monthYearString(for: date) == "December 2023")
    }

    @Test("datesInMonth produces 31 days when month starts on Sunday under Sunday-first calendar")
    func datesInMonthSundayStart() throws {
        var calendar = Calendar(identifier: .gregorian)
        calendar.firstWeekday = 1
        let utils = DateUtils(calendar: calendar)
        let date = try #require(utils.dateFromComponents(year: 2023, month: 1, day: 1))
        #expect(utils.datesInMonth(for: date).count == 31)
    }

    @Test("Detects future and past months accurately")
    func isFutureMonth() throws {
        let now = Date()
        let future = try #require(DateUtils.shared.calendar.date(byAdding: .month, value: 1, to: now))
        let past = try #require(DateUtils.shared.calendar.date(byAdding: .month, value: -1, to: now))
        #expect(DateUtils.shared.isFutureMonth(future))
        #expect(!DateUtils.shared.isFutureMonth(past))
    }

    @Test("dateFromComponents handles rollover and startOfDay zeroes time")
    func componentsAndStartOfDay() throws {
        #expect(DateUtils.shared.dateFromComponents(year: 2023, month: 12, day: 25) != nil)
        let rolled = try #require(DateUtils.shared.dateFromComponents(year: 2023, month: 13, day: 1))
        let components = Calendar.current.dateComponents([.year, .month], from: rolled)
        #expect(components.year == 2024)
        #expect(components.month == 1)

        let now = Date()
        let start = DateUtils.shared.startOfDay(for: now)
        #expect(Calendar.current.component(.hour, from: start) == 0)
        #expect(Calendar.current.component(.minute, from: start) == 0)
        #expect(Calendar.current.component(.second, from: start) == 0)
        #expect(Calendar.current.component(.nanosecond, from: start) == 0)
    }
}
