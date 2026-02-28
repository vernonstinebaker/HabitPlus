import XCTest

/// Tests for error-related UI in HabitFormView.
/// Note: The app prevents saving invalid data by disabling the Save button,
/// so most error conditions are surfaced via inline UI, not alert dialogs.
final class ErrorHandlerUITests: XCTestCase {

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

    // MARK: - Inline Validation UI

    func testSaveButtonIsDisabledWithNoName() throws {
        app.buttons["add_habit_button"].tap()
        let saveButton = app.buttons["save_habit_button"]
        XCTAssertTrue(saveButton.waitForExistence(timeout: 3))
        XCTAssertFalse(saveButton.isEnabled, "Save should be disabled when name is empty")
    }

    func testSaveButtonIsDisabledWithNoDaysSelected() throws {
        app.buttons["add_habit_button"].tap()

        let nameField = app.textFields["habit_name_field"]
        XCTAssertTrue(nameField.waitForExistence(timeout: 3))
        nameField.tap()
        nameField.typeText("Test")

        // Deselect all days
        let days = ["sunday", "monday", "tuesday", "wednesday", "thursday", "friday", "saturday"]
        for day in days {
            let btn = app.buttons["day_button_\(day)"]
            if btn.waitForExistence(timeout: 1) { btn.tap() }
        }

        let saveButton = app.buttons["save_habit_button"]
        XCTAssertTrue(saveButton.waitForExistence(timeout: 2))
        XCTAssertFalse(saveButton.isEnabled, "Save should be disabled when no days are selected")
    }

    func testDuplicateNameShowsInlineError() throws {
        // Create first habit
        func createHabit(_ name: String) {
            let addBtn = app.buttons["add_habit_button"]
            XCTAssertTrue(addBtn.waitForExistence(timeout: 3))
            addBtn.tap()
            let nameField = app.textFields["habit_name_field"]
            XCTAssertTrue(nameField.waitForExistence(timeout: 3))
            nameField.tap()
            nameField.typeText(name)
            app.buttons["save_habit_button"].tap()
        }

        createHabit("Duplicate Habit")

        // Try to create another with the same name
        app.buttons["add_habit_button"].tap()
        let nameField = app.textFields["habit_name_field"]
        XCTAssertTrue(nameField.waitForExistence(timeout: 3))
        nameField.tap()
        nameField.typeText("Duplicate Habit")

        let errorLabel = app.staticTexts["duplicate_name_error"]
        XCTAssertTrue(errorLabel.waitForExistence(timeout: 2), "Duplicate name inline error should appear")

        let saveButton = app.buttons["save_habit_button"]
        XCTAssertFalse(saveButton.isEnabled, "Save should be disabled for duplicate name")
    }

    func testFormCancelDismissesSheet() throws {
        app.buttons["add_habit_button"].tap()
        let nameField = app.textFields["habit_name_field"]
        XCTAssertTrue(nameField.waitForExistence(timeout: 3))

        let cancelButton = app.buttons["Cancel"]
        XCTAssertTrue(cancelButton.waitForExistence(timeout: 2))
        cancelButton.tap()

        // Form should be gone; habits list should be visible
        let addButton = app.buttons["add_habit_button"]
        XCTAssertTrue(addButton.waitForExistence(timeout: 3), "Should return to habits list after cancel")
    }
}