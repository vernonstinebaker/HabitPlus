import XCTest

final class CustomCalendarViewUITests: XCTestCase {

    var app: XCUIApplication!

    override func setUpWithError() throws {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launchArguments = ["UITesting"]
        app.launch()
    }

    override func tearDownWithError() throws {
        app.terminate()
        app = nil
    }

    // MARK: - Helper

    private func navigateToCalendarTab() {
        let calendarTab = app.tabBars.buttons["Calendar"]
        XCTAssertTrue(calendarTab.waitForExistence(timeout: 3))
        calendarTab.tap()
    }

    // MARK: - Calendar Rendering

    func testMonthYearLabelExists() throws {
        navigateToCalendarTab()
        let label = app.staticTexts["month_year_label"]
        XCTAssertTrue(label.waitForExistence(timeout: 3), "Month/year label should exist")
    }

    func testMonthYearLabelShowsCurrentMonth() throws {
        navigateToCalendarTab()
        let label = app.staticTexts["month_year_label"]
        XCTAssertTrue(label.waitForExistence(timeout: 3))

        let formatter = DateFormatter()
        formatter.dateFormat = "MMMM yyyy"
        XCTAssertEqual(label.label, formatter.string(from: Date()), "Should show current month/year")
    }

    func testPreviousAndNextMonthButtonsExist() throws {
        navigateToCalendarTab()
        XCTAssertTrue(app.buttons["previous_month_button"].waitForExistence(timeout: 3), "Previous month button should exist")
        XCTAssertTrue(app.buttons["next_month_button"].waitForExistence(timeout: 3), "Next month button should exist")
    }

    // MARK: - Month Navigation

    func testNavigateToPreviousMonth() throws {
        navigateToCalendarTab()
        let label = app.staticTexts["month_year_label"]
        XCTAssertTrue(label.waitForExistence(timeout: 3))
        let initialMonth = label.label

        app.buttons["previous_month_button"].tap()

        XCTAssertNotEqual(label.label, initialMonth, "Month should change after tapping previous")
    }

    func testNavigateAcrossYearBoundary() throws {
        navigateToCalendarTab()
        let label = app.staticTexts["month_year_label"]
        XCTAssertTrue(label.waitForExistence(timeout: 3))

        // Navigate back until we reach January
        var attempts = 0
        while !label.label.contains("January") && attempts < 15 {
            app.buttons["previous_month_button"].tap()
            attempts += 1
        }
        app.buttons["previous_month_button"].tap()
        XCTAssertTrue(label.label.contains("December"), "Should be able to navigate across year boundary to December")
    }

    // MARK: - Day Cell Interaction

    func testTodayDayCellExists() throws {
        navigateToCalendarTab()

        let calendar = Calendar.current
        let today = Date()
        let year = calendar.component(.year, from: today)
        let month = calendar.component(.month, from: today)
        let day = calendar.component(.day, from: today)

        let dayCell = app.buttons["day_cell_\(year)_\(month)_\(day)"]
        XCTAssertTrue(dayCell.waitForExistence(timeout: 3), "Today's day cell should exist")
        XCTAssertTrue(dayCell.isHittable, "Today's day cell should be tappable")
    }

    // MARK: - Long Press Creates Habit

    func testLongPressDayCellOpensHabitForm() throws {
        navigateToCalendarTab()

        let calendar = Calendar.current
        let today = Date()
        let year = calendar.component(.year, from: today)
        let month = calendar.component(.month, from: today)
        let day = calendar.component(.day, from: today)

        let dayCell = app.buttons["day_cell_\(year)_\(month)_\(day)"]
        XCTAssertTrue(dayCell.waitForExistence(timeout: 3))
        dayCell.press(forDuration: 1.0)

        let nameField = app.textFields["habit_name_field"]
        XCTAssertTrue(nameField.waitForExistence(timeout: 3), "Habit form should appear after long press on day cell")
    }
}
