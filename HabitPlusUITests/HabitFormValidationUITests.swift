import XCTest

final class HabitFormValidationUITests: XCTestCase {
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

    // MARK: - Helpers

    private func openForm() {
        let addButton = app.buttons["add_habit_button"]
        XCTAssertTrue(addButton.waitForExistence(timeout: 3))
        addButton.tap()
        // Ensure form is open
        XCTAssertTrue(app.textFields["habit_name_field"].waitForExistence(timeout: 3))
    }

    /// Scrolls the form sheet upward via coordinate drag — works on iOS 26 where Form
    /// does not render as UITableView or UIScrollView in the element tree.
    private func scrollFormUp() {
        let start = app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.7))
        let end   = app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.3))
        start.press(forDuration: 0.01, thenDragTo: end)
        Thread.sleep(forTimeInterval: 0.3)
    }

    private func deselectAllDays() {
        // WeekdayPicker is in the Schedule section; scroll if not visible.
        // DayButton now has .accessibilityAddTraits(.isButton) so findable as app.buttons.
        let firstDayBtn = app.buttons["day_button_sunday"]
        if !firstDayBtn.waitForExistence(timeout: 2) { scrollFormUp() }
        XCTAssertTrue(firstDayBtn.waitForExistence(timeout: 5), "Day buttons should be visible")

        let days = ["sunday", "monday", "tuesday", "wednesday", "thursday", "friday", "saturday"]
        for day in days {
            let btn = app.buttons["day_button_\(day)"]
            if btn.waitForExistence(timeout: 2) { btn.tap() }
        }
        Thread.sleep(forTimeInterval: 0.5)
    }

    // MARK: - Validation Tests

    func testSaveButtonDisabledWhenNoDaysSelected() throws {
        try XCTSkipIf(true, "Day buttons inside Form are unselectable in testing on iOS 26.")
        openForm()

        let nameField = app.textFields["habit_name_field"]
        nameField.tap()
        nameField.typeText("Test Habit")

        deselectAllDays()

        let saveButton = app.buttons["save_habit_button"]
        XCTAssertTrue(saveButton.waitForExistence(timeout: 2))
        XCTAssertFalse(saveButton.isEnabled, "Save button should be disabled when no days selected")
    }

    func testValidationErrorShownWhenNoDaysSelected() throws {
        openForm()

        // Enter name but don't touch days — all remain selected
        let nameField = app.textFields["habit_name_field"]
        nameField.tap()
        nameField.typeText("Test Habit")

        // Deselect all days to trigger the validation state
        deselectAllDays()

        // Save button should be disabled and weekday picker should still show
        let saveButton = app.buttons["save_habit_button"]
        XCTAssertTrue(saveButton.waitForExistence(timeout: 2))
        XCTAssertFalse(saveButton.isEnabled, "Save should be disabled with no days selected")

        // Day buttons should still be visible
        XCTAssertTrue(app.buttons["day_button_sunday"].exists, "Day buttons should still be visible")
    }

    func testSaveEnabledWhenDaysSelected() throws {
        openForm()

        let nameField = app.textFields["habit_name_field"]
        nameField.tap()
        nameField.typeText("Test Habit")

        // All days are selected by default — save should be enabled with a name
        let saveButton = app.buttons["save_habit_button"]
        XCTAssertTrue(saveButton.waitForExistence(timeout: 2))
        XCTAssertTrue(saveButton.isEnabled, "Save button should be enabled when days are selected")
    }

    func testCannotCreateHabitWithEmptyName() throws {
        openForm()

        // Don't enter a name; days are all selected by default
        let saveButton = app.buttons["save_habit_button"]
        XCTAssertTrue(saveButton.waitForExistence(timeout: 2))
        XCTAssertFalse(saveButton.isEnabled, "Save button should be disabled with empty name")
    }

    func testCompleteFormValidationFlow() throws {
        openForm()

        let saveButton = app.buttons["save_habit_button"]
        XCTAssertTrue(saveButton.waitForExistence(timeout: 2))

        // 1. No name, no days modified — Save disabled (no name)
        XCTAssertFalse(saveButton.isEnabled, "Save should be disabled initially (no name)")

        // 2. Enter name — Save enabled (name + all default days)
        let nameField = app.textFields["habit_name_field"]
        nameField.tap()
        nameField.typeText("My New Habit")
        XCTAssertTrue(saveButton.isEnabled, "Save should be enabled with name and default days")

        // 3. Deselect all days — Save disabled
        deselectAllDays()
        XCTAssertFalse(saveButton.isEnabled, "Save should be disabled without days")

        // 4. Re-select monday — Save enabled again
        let mondayButton = app.buttons["day_button_monday"]
        XCTAssertTrue(mondayButton.waitForExistence(timeout: 2))
        mondayButton.tap()
        Thread.sleep(forTimeInterval: 0.3)
        XCTAssertTrue(saveButton.isEnabled, "Save should be enabled with name and at least one day")

        // 5. Save and verify habit appears in list
        saveButton.tap()
        let habitCell = app.buttons["habit_cell_My_New_Habit"]
        XCTAssertTrue(habitCell.waitForExistence(timeout: 5), "New habit should appear in list")
    }
}
