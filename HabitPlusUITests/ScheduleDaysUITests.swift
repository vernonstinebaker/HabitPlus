import XCTest

/// Tests for the WeekdayPicker shown inside HabitFormView.
/// The picker is always visible in the Schedule section — there is no toggle to enable it.
final class ScheduleDaysUITests: XCTestCase {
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

    private func openHabitForm() {
        let addButton = app.buttons["add_habit_button"]
        XCTAssertTrue(addButton.waitForExistence(timeout: 3))
        addButton.tap()
    }

    // MARK: - WeekdayPicker Visibility

    func testWeekdayPickerExistsInForm() {
        openHabitForm()
        let picker = app.otherElements["weekday_picker"]
        XCTAssertTrue(picker.waitForExistence(timeout: 3), "WeekdayPicker should be visible in the form")
    }

    func testAllSevenDayButtonsExist() {
        openHabitForm()
        let days = ["sunday", "monday", "tuesday", "wednesday", "thursday", "friday", "saturday"]
        for day in days {
            let button = app.buttons["day_button_\(day)"]
            XCTAssertTrue(button.waitForExistence(timeout: 2), "Day button '\(day)' should exist")
        }
    }

    // MARK: - Day Selection

    func testDefaultSelectionIsAllDays() {
        openHabitForm()
        // All days should be selected by default, so the "All Days" reset button should NOT be visible
        let allDaysButton = app.buttons["day_button_all"]
        XCTAssertFalse(
            allDaysButton.waitForExistence(timeout: 1),
            "All Days button should be hidden when all days are selected")
    }

    func testDeselectingADayShowsAllDaysButton() {
        openHabitForm()
        let mondayButton = app.buttons["day_button_monday"]
        XCTAssertTrue(mondayButton.waitForExistence(timeout: 3))
        mondayButton.tap()

        let allDaysButton = app.buttons["day_button_all"]
        XCTAssertTrue(
            allDaysButton.waitForExistence(timeout: 2),
            "All Days button should appear when not all days are selected")
    }

    func testTappingAllDaysButtonResetsSelection() {
        openHabitForm()

        // Deselect monday
        let mondayButton = app.buttons["day_button_monday"]
        XCTAssertTrue(mondayButton.waitForExistence(timeout: 3))
        mondayButton.tap()

        // Tap All Days to reset
        let allDaysButton = app.buttons["day_button_all"]
        XCTAssertTrue(allDaysButton.waitForExistence(timeout: 2))
        allDaysButton.tap()

        // All Days button should disappear again (all days selected)
        XCTAssertFalse(
            allDaysButton.waitForExistence(timeout: 1),
            "All Days button should hide after resetting to all days")
    }

    func testDeselectAllDaysDisablesSaveButton() {
        openHabitForm()

        // Enter a name first
        let nameField = app.textFields["habit_name_field"]
        XCTAssertTrue(nameField.waitForExistence(timeout: 3))
        nameField.tap()
        nameField.typeText("Test Habit")

        // Deselect all days
        let days = ["sunday", "monday", "tuesday", "wednesday", "thursday", "friday", "saturday"]
        for day in days {
            let btn = app.buttons["day_button_\(day)"]
            if btn.waitForExistence(timeout: 1) { btn.tap() }
        }

        let saveButton = app.buttons["save_habit_button"]
        XCTAssertTrue(saveButton.waitForExistence(timeout: 2))
        XCTAssertFalse(saveButton.isEnabled, "Save should be disabled when no days selected")
    }

    func testSelectingOneOrMoreDaysEnablesSaveIfNameEntered() {
        openHabitForm()

        // Enter name
        let nameField = app.textFields["habit_name_field"]
        XCTAssertTrue(nameField.waitForExistence(timeout: 3))
        nameField.tap()
        nameField.typeText("My Habit")

        // Deselect all then re-select monday
        let days = ["sunday", "monday", "tuesday", "wednesday", "thursday", "friday", "saturday"]
        for day in days {
            let btn = app.buttons["day_button_\(day)"]
            if btn.waitForExistence(timeout: 1) { btn.tap() }
        }
        app.buttons["day_button_monday"].tap()

        let saveButton = app.buttons["save_habit_button"]
        XCTAssertTrue(saveButton.waitForExistence(timeout: 2))
        XCTAssertTrue(saveButton.isEnabled, "Save should be enabled with name + at least one day")
    }

    // MARK: - Create Habit With Specific Days

    func testCreateHabitWithWeekdaysOnly() {
        openHabitForm()

        let nameField = app.textFields["habit_name_field"]
        XCTAssertTrue(nameField.waitForExistence(timeout: 3))
        nameField.tap()
        nameField.typeText("Weekday Only Habit")

        // Deselect weekend days
        app.buttons["day_button_saturday"].tap()
        app.buttons["day_button_sunday"].tap()

        let saveButton = app.buttons["save_habit_button"]
        XCTAssertTrue(saveButton.waitForExistence(timeout: 2))
        saveButton.tap()

        let habitCell = app.buttons["habit_cell_Weekday_Only_Habit"]
        XCTAssertTrue(habitCell.waitForExistence(timeout: 3), "Habit should appear in list after creation")
    }
}
