@testable import HabitPlus
import XCTest

final class DateUtilsTests: XCTestCase {
    func testFirstWeekdayOffset() {
        guard let date = DateUtils.shared.dateFromComponents(year: 2023, month: 12) else {
            XCTFail("Failed to create date from components")
            return
        }
        XCTAssertEqual(DateUtils.shared.firstWeekdayOffset(for: date), 5)
    }

    func testMonthYearString() {
        guard let date = DateUtils.shared.dateFromComponents(year: 2023, month: 12) else {
            XCTFail("Failed to create date from components")
            return
        }
        XCTAssertEqual(DateUtils.shared.monthYearString(for: date), "December 2023")
    }

    func testDatesInMonth() {
        guard let date = DateUtils.shared.dateFromComponents(year: 2023, month: 1, day: 1) else {
            XCTFail("Failed to create date")
            return
        }
        let dates = DateUtils.shared.datesInMonth(for: date)
        // Jan 2023 starts on a Sunday (weekday 1), so there are 0 padding days at the start.
        // The dates array will contain all 31 days of January.
        XCTAssertEqual(dates.count, 31)
    }

    func testIsFutureMonth() throws {
        let currentDate = Date()
        let futureDate = try XCTUnwrap(DateUtils.shared.calendar.date(byAdding: .month, value: 1, to: currentDate))
        XCTAssertTrue(DateUtils.shared.isFutureMonth(futureDate))

        let pastDate = try XCTUnwrap(DateUtils.shared.calendar.date(byAdding: .month, value: -1, to: currentDate))
        XCTAssertFalse(DateUtils.shared.isFutureMonth(pastDate))
    }

    func testDateFromComponents() throws {
        let date = DateUtils.shared.dateFromComponents(year: 2023, month: 12, day: 25)
        XCTAssertNotNil(date)

        // Creating a date with components that are out of bounds (e.g., month 13)
        // results in a 'rolled-over' date (e.g., Jan of next year).
        let invalidDate = DateUtils.shared.dateFromComponents(year: 2023, month: 13, day: 1)
        XCTAssertNotNil(invalidDate, "Date components rolling over should produce a valid date, not nil.")

        let components = try Calendar.current.dateComponents([.year, .month], from: XCTUnwrap(invalidDate))
        XCTAssertEqual(components.year, 2024)
        XCTAssertEqual(components.month, 1)
    }

    func testStartOfDay() {
        let date = Date()
        let startOfDay = DateUtils.shared.startOfDay(for: date)

        // The start of the day should have the same year, month, and day as the original date,
        // but the hour, minute, second, and nanosecond should be zero.
        let calendar = Calendar.current
        XCTAssertEqual(calendar.component(.year, from: startOfDay), calendar.component(.year, from: date))
        XCTAssertEqual(calendar.component(.month, from: startOfDay), calendar.component(.month, from: date))
        XCTAssertEqual(calendar.component(.day, from: startOfDay), calendar.component(.day, from: date))
        XCTAssertEqual(calendar.component(.hour, from: startOfDay), 0)
        XCTAssertEqual(calendar.component(.minute, from: startOfDay), 0)
        XCTAssertEqual(calendar.component(.second, from: startOfDay), 0)
        XCTAssertEqual(calendar.component(.nanosecond, from: startOfDay), 0)
    }
}
