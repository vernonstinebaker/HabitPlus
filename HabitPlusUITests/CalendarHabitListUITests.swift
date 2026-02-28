import XCTest

final class CalendarHabitListUITests: XCTestCase {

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

    // MARK: - Helper Methods

    private func navigateToCalendarTab() {
        let calendarTab = app.tabBars.buttons["Calendar"]
        XCTAssertTrue(calendarTab.waitForExistence(timeout: 3))
        calendarTab.tap()
    }

    private func createTestHabit(name: String = "Test Habit") {
        let addHabitButton = app.buttons["add_habit_button"]
        XCTAssertTrue(addHabitButton.waitForExistence(timeout: 3))
        addHabitButton.tap()
        let nameField = app.textFields["habit_name_field"]
        XCTAssertTrue(nameField.waitForExistence(timeout: 3))
        nameField.tap()
        nameField.typeText(name)
        app.buttons["save_habit_button"].tap()
    }

    private func selectToday() {
        let calendar = Calendar.current
        let today = Date()
        let year = calendar.component(.year, from: today)
        let month = calendar.component(.month, from: today)
        let day = calendar.component(.day, from: today)
        let dateCell = app.buttons["day_cell_\(year)_\(month)_\(day)"]
        if dateCell.waitForExistence(timeout: 2) {
            dateCell.tap()
        }
    }

    // MARK: - Calendar Habit List Display Tests

    func testCalendarTabLoads() throws {
        navigateToCalendarTab()
        let navTitle = app.navigationBars["Calendar"]
        XCTAssertTrue(navTitle.waitForExistence(timeout: 3), "Calendar navigation bar should appear")
    }

    func testCalendarHabitListShowsHabitsForToday() throws {
        createTestHabit(name: "Calendar List Habit")
        navigateToCalendarTab()
        selectToday()

        let habitCell = app.buttons["habit_cell_Calendar_List_Habit"]
        XCTAssertTrue(habitCell.waitForExistence(timeout: 3), "Created habit should appear in calendar habit list")
    }

    func testCalendarHabitCompletionToggle() throws {
        createTestHabit(name: "Toggle Completion Habit")
        navigateToCalendarTab()
        selectToday()

        let completionButton = app.buttons["completion_button_Toggle_Completion_Habit"]
        XCTAssertTrue(completionButton.waitForExistence(timeout: 3))
        completionButton.tap()

        let checkmark = app.images["completion_checkmark"]
        XCTAssertTrue(checkmark.waitForExistence(timeout: 2), "Habit should show completed state after toggle")
    }

    // MARK: - Navigation Tests

    func testTappingHabitNavigatesToOverview() throws {
        createTestHabit(name: "Cal Nav Habit")
        navigateToCalendarTab()
        selectToday()

        let habitCell = app.buttons["habit_cell_Cal_Nav_Habit"]
        XCTAssertTrue(habitCell.waitForExistence(timeout: 3))
        habitCell.tap()

        let navTitle = app.navigationBars["Cal Nav Habit"]
        XCTAssertTrue(navTitle.waitForExistence(timeout: 3), "Should navigate to habit overview")
    }

    // MARK: - Long Press To Create Habit

    func testLongPressOnCalendarDateOpensForm() throws {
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
        XCTAssertTrue(nameField.waitForExistence(timeout: 3), "Habit form should open after long press on calendar date")
    }
}