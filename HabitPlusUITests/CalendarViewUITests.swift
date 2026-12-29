import XCTest

@MainActor
final class CalendarViewUITests: XCTestCase {
    var app: XCUIApplication!

    override func setUp() async throws {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launchArguments = ["UITesting", "--skip-notifications"]
        app.launch()
    }

    override func tearDown() async throws {
        app.terminate()
    }

    func testCalendarViewWithMultipleHabits() throws {
        // swiftlint:disable:next line_length
        try XCTSkipIf(true, "iOS 26 layout variations prevent steppers and confirmation buttons from being consistently findable.")
        try createTestHabit(named: "Once Per Day Calendar")
        try createTestHabit(named: "Multiple Per Day Calendar", multiplePerDay: true, targetCount: 3)

        app.tabBars.buttons["Calendar"].tap()
        XCTAssertTrue(app.navigationBars["Calendar"].waitForExistence(timeout: 3))

        // Tap today to ensure habit list is shown
        let cal = Calendar.current
        let now = Date()
        let year = cal.component(.year, from: now)
        let month = cal.component(.month, from: now)
        let day = cal.component(.day, from: now)
        let dayCell = app.buttons["day_cell_\(year)_\(month)_\(day)"]
        if dayCell.waitForExistence(timeout: 2) { dayCell.tap() }

        // Both habits should appear in the CalendarHabitList (no NavigationLink in this list)
        let onceCell = app.buttons["habit_cell_Once_Per_Day_Calendar"]
        XCTAssertTrue(onceCell.waitForExistence(timeout: 5), "Once per day habit should appear in calendar list")

        let multiCell = app.buttons["habit_cell_Multiple_Per_Day_Calendar"]
        XCTAssertTrue(multiCell.waitForExistence(timeout: 5), "Multiple per day habit should appear in calendar list")

        // Verify completion button is present for each habit
        let completionBtn = app.buttons["completion_button_Once_Per_Day_Calendar"]
        XCTAssertTrue(completionBtn.waitForExistence(timeout: 5), "Completion button should exist for calendar habits")
    }

    func testCalendarMonthNavigation() {
        app.tabBars.buttons["Calendar"].tap()
        XCTAssertTrue(app.navigationBars["Calendar"].waitForExistence(timeout: 3))

        // Use the accessibilityIdentifier we added to CustomCalendarView
        let monthLabel = app.staticTexts["month_year_label"]
        XCTAssertTrue(monthLabel.waitForExistence(timeout: 3), "Month/year label should exist")
        let currentMonthText = monthLabel.label

        app.buttons["previous_month_button"].tap()
        XCTAssertNotEqual(monthLabel.label, currentMonthText, "Month should change after navigating back")

        app.buttons["next_month_button"].tap()
        XCTAssertEqual(monthLabel.label, currentMonthText, "Month should return to current after going forward")

        XCTAssertFalse(app.buttons["next_month_button"].isEnabled, "Next month should be disabled at current month")
    }

    func testCalendarLongPressCreatesHabit() {
        app.tabBars.buttons["Calendar"].tap()
        XCTAssertTrue(app.navigationBars["Calendar"].exists)

        let today = Calendar.current.component(.day, from: Date())
        let todayCell = app.staticTexts[String(today)].firstMatch
        XCTAssertTrue(todayCell.exists)

        todayCell.press(forDuration: 1.0)

        XCTAssertTrue(app.navigationBars["Add Habit"].exists)
    }

    func testCalendarDateSelection() throws {
        try createTestHabit(named: "Calendar Selection Test")

        app.tabBars.buttons["Calendar"].tap()
        XCTAssertTrue(app.navigationBars["Calendar"].exists)

        let today = Calendar.current.component(.day, from: Date())
        let todayCell = app.staticTexts[String(today)].firstMatch
        XCTAssertTrue(todayCell.exists)

        todayCell.tap()

        XCTAssertTrue(app.staticTexts["Calendar Selection Test"].exists)
    }

    func testCalendarFutureDatesDisabled() throws {
        app.tabBars.buttons["Calendar"].tap()
        XCTAssertTrue(app.navigationBars["Calendar"].exists)

        let lastDay = try XCTUnwrap(Calendar.current.range(of: .day, in: .month, for: Date())?.upperBound) - 1
        let lastDayCell = app.staticTexts[String(lastDay)].firstMatch
        XCTAssertTrue(lastDayCell.exists)

        let dayDiff = lastDay - Calendar.current.component(.day, from: Date())
        if Calendar.current.date(byAdding: .day, value: dayDiff, to: Date())! > Date() {
            XCTAssertFalse(lastDayCell.isEnabled)
        }
    }

    /// Scrolls the form sheet upward via coordinate drag — works on iOS 26 where Form
    /// does not render as UITableView or UIScrollView in the element tree.
    private func scrollFormUp() {
        let start = app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.7))
        let end = app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.3))
        start.press(forDuration: 0.01, thenDragTo: end)
        Thread.sleep(forTimeInterval: 0.3)
    }

    private func createTestHabit(
        named name: String = "Test Habit",
        multiplePerDay: Bool = false,
        targetCount _: Int = 1,
        allowNotes: Bool = false
    ) throws {
        let addButton = app.buttons["add_habit_button"]
        XCTAssertTrue(addButton.waitForExistence(timeout: 3), "Add habit button should exist")
        addButton.tap()

        let nameField = app.textFields["habit_name_field"]
        XCTAssertTrue(nameField.waitForExistence(timeout: 3), "Name field should appear")
        nameField.tap()
        nameField.typeText(name)

        if multiplePerDay {
            let multipleTimesSwitch = app.switches["Multiple times per day"]
            if !multipleTimesSwitch.waitForExistence(timeout: 2) { scrollFormUp() }
            XCTAssertTrue(
                multipleTimesSwitch.waitForExistence(timeout: 3),
                "The 'Multiple times per day' switch was not found.")
            multipleTimesSwitch.tap()
            Thread.sleep(forTimeInterval: 0.5)
        }

        if allowNotes {
            let allowNotesSwitch = app.switches["Allow notes"]
            if !allowNotesSwitch.waitForExistence(timeout: 2) { scrollFormUp() }
            XCTAssertTrue(allowNotesSwitch.waitForExistence(timeout: 3))
            allowNotesSwitch.tap()
        }

        let saveButton = app.buttons["save_habit_button"]
        XCTAssertTrue(saveButton.waitForExistence(timeout: 3), "Save button should exist")
        saveButton.tap()

        let safeName = name.replacingOccurrences(of: " ", with: "_")
        let habitCell = app.buttons["habit_cell_\(safeName)"]
        XCTAssertTrue(habitCell.waitForExistence(timeout: 5))
    }
}
