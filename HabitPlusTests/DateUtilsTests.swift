import XCTest
@testable import HabitPlus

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

    func testDaysInMonth() {
        guard let date = DateUtils.shared.dateFromComponents(year: 2023, month: 2) else {
            XCTFail("Failed to create date from components")
            return
        }
        XCTAssertEqual(DateUtils.shared.daysInMonth(for: date), 28)
        
        guard let leapYearDate = DateUtils.shared.dateFromComponents(year: 2024, month: 2) else {
            XCTFail("Failed to create date from components")
            return
        }
        XCTAssertEqual(DateUtils.shared.daysInMonth(for: leapYearDate), 29)
    }

    func testIsFutureMonth() {
        let currentDate = Date()
        let futureDate = DateUtils.shared.calendar.date(byAdding: .month, value: 1, to: currentDate)!
        XCTAssertTrue(DateUtils.shared.isFutureMonth(futureDate))
        
        let pastDate = DateUtils.shared.calendar.date(byAdding: .month, value: -1, to: currentDate)!
        XCTAssertFalse(DateUtils.shared.isFutureMonth(pastDate))
    }
}
