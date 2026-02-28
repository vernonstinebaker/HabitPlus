import XCTest

final class HabitRowViewUITests: XCTestCase {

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

    private func createTestHabit(name: String = "Test Habit") {
        let addHabitButton = app.buttons["add_habit_button"]
        XCTAssertTrue(addHabitButton.waitForExistence(timeout: 3))
        addHabitButton.tap()

        let nameField = app.textFields["habit_name_field"]
        XCTAssertTrue(nameField.waitForExistence(timeout: 3))
        nameField.tap()
        nameField.typeText(name)

        let saveButton = app.buttons["save_habit_button"]
        XCTAssertTrue(saveButton.waitForExistence(timeout: 3))
        saveButton.tap()
    }

    private func createTestHabitWithNote(name: String) {
        let addHabitButton = app.buttons["add_habit_button"]
        XCTAssertTrue(addHabitButton.waitForExistence(timeout: 3))
        addHabitButton.tap()

        let nameField = app.textFields["habit_name_field"]
        XCTAssertTrue(nameField.waitForExistence(timeout: 3))
        nameField.tap()
        nameField.typeText(name)

        // Enable Allow Notes toggle (matches "Allow notes" label in HabitFormView)
        let allowNotes = app.switches.matching(NSPredicate(format: "label CONTAINS[c] 'Allow notes'")).firstMatch
        if allowNotes.waitForExistence(timeout: 2) {
            allowNotes.tap()
        }

        let saveButton = app.buttons["save_habit_button"]
        XCTAssertTrue(saveButton.waitForExistence(timeout: 3))
        saveButton.tap()
    }

    private func createMultiplePerDayHabit(name: String, target: Int = 3) {
        let addHabitButton = app.buttons["add_habit_button"]
        XCTAssertTrue(addHabitButton.waitForExistence(timeout: 3))
        addHabitButton.tap()

        let nameField = app.textFields["habit_name_field"]
        XCTAssertTrue(nameField.waitForExistence(timeout: 3))
        nameField.tap()
        nameField.typeText(name)

        // Enable "Multiple times per day" toggle
        let multipleToggle = app.switches.matching(NSPredicate(format: "label CONTAINS[c] 'Multiple times per day'")).firstMatch
        if multipleToggle.waitForExistence(timeout: 2) {
            multipleToggle.tap()
            // Increment stepper to reach target (starts at 2, tap (target-2) times)
            let incrementButton = app.steppers.firstMatch.buttons["Increment"]
            for _ in 0..<(target - 2) {
                incrementButton.tap()
            }
        }

        let saveButton = app.buttons["save_habit_button"]
        XCTAssertTrue(saveButton.waitForExistence(timeout: 3))
        saveButton.tap()
    }

    // MARK: - Row Rendering Tests

    func testHabitRowRenders() throws {
        createTestHabit(name: "Row Render Test")

        let habitRow = app.buttons["habit_cell_Row_Render_Test"]
        XCTAssertTrue(habitRow.waitForExistence(timeout: 3), "Habit row should render")
    }

    func testCompletionButtonExists() throws {
        createTestHabit(name: "Completion Button Test")

        let completionButton = app.buttons["completion_button_Completion_Button_Test"]
        XCTAssertTrue(completionButton.waitForExistence(timeout: 3), "Completion button should exist")
    }

    func testCompletionButtonIsTappable() throws {
        createTestHabit(name: "Tappable Completion Test")

        let completionButton = app.buttons["completion_button_Tappable_Completion_Test"]
        XCTAssertTrue(completionButton.waitForExistence(timeout: 3))
        XCTAssertTrue(completionButton.isHittable, "Completion button should be tappable")
    }

    func testCompletionButtonTogglesState() throws {
        createTestHabit(name: "Toggle State Test")

        let completionButton = app.buttons["completion_button_Toggle_State_Test"]
        XCTAssertTrue(completionButton.waitForExistence(timeout: 3))

        // Tap to complete — the checkmark image gains the identifier "completion_checkmark"
        completionButton.tap()
        let checkmark = app.images["completion_checkmark"]
        XCTAssertTrue(checkmark.waitForExistence(timeout: 2), "Checkmark should appear after completing")
    }

    func testCompletionButtonUncompletes() throws {
        createTestHabit(name: "Uncomplete Test")

        let completionButton = app.buttons["completion_button_Uncomplete_Test"]
        XCTAssertTrue(completionButton.waitForExistence(timeout: 3))

        completionButton.tap()
        let checkmark = app.images["completion_checkmark"]
        XCTAssertTrue(checkmark.waitForExistence(timeout: 2))

        completionButton.tap()
        XCTAssertFalse(checkmark.exists, "Checkmark should disappear after uncompleting")
    }

    // MARK: - Swipe Action Tests

    func testSwipeLeftRevealsEditAndDeleteButtons() throws {
        createTestHabit(name: "Swipe Actions Test")

        let habitRow = app.buttons["habit_cell_Swipe_Actions_Test"]
        XCTAssertTrue(habitRow.waitForExistence(timeout: 3))
        habitRow.swipeLeft()

        let editButton = app.buttons["edit_button_Swipe_Actions_Test"]
        XCTAssertTrue(editButton.waitForExistence(timeout: 2), "Edit button should appear after swipe left")

        let deleteButton = app.buttons["delete_button_Swipe_Actions_Test"]
        XCTAssertTrue(deleteButton.waitForExistence(timeout: 2), "Delete button should appear after swipe left")
    }

    func testDeleteButtonShowsConfirmation() throws {
        createTestHabit(name: "Delete Confirm Test")

        let habitRow = app.buttons["habit_cell_Delete_Confirm_Test"]
        XCTAssertTrue(habitRow.waitForExistence(timeout: 3))
        habitRow.swipeLeft()

        let deleteButton = app.buttons["delete_button_Delete_Confirm_Test"]
        XCTAssertTrue(deleteButton.waitForExistence(timeout: 2))
        deleteButton.tap()

        let confirmButton = app.buttons["confirm_delete_button"]
        XCTAssertTrue(confirmButton.waitForExistence(timeout: 2), "Delete confirmation should appear")
    }

    func testEditButtonOpensForm() throws {
        createTestHabit(name: "Edit Form Test")

        let habitRow = app.buttons["habit_cell_Edit_Form_Test"]
        XCTAssertTrue(habitRow.waitForExistence(timeout: 3))
        habitRow.swipeLeft()

        let editButton = app.buttons["edit_button_Edit_Form_Test"]
        XCTAssertTrue(editButton.waitForExistence(timeout: 2))
        editButton.tap()

        let nameField = app.textFields["habit_name_field"]
        XCTAssertTrue(nameField.waitForExistence(timeout: 2), "Habit form should open with name field")
    }

    // MARK: - Multiple Per Day Tests

    func testMultiplePerDayHabitRowRenders() throws {
        createMultiplePerDayHabit(name: "Multi Day Test", target: 3)

        let habitRow = app.buttons["habit_cell_Multi_Day_Test"]
        XCTAssertTrue(habitRow.waitForExistence(timeout: 3), "Multiple-per-day habit row should render")
    }

    func testMultiplePerDayDoesNotExceedTarget() throws {
        createMultiplePerDayHabit(name: "Target Limit Test", target: 2)

        let incrementButton = app.buttons.matching(NSPredicate(format: "label == 'Increment'")).firstMatch
        if incrementButton.waitForExistence(timeout: 2) {
            for _ in 0..<5 {
                if incrementButton.isEnabled { incrementButton.tap() }
            }
            // Increment should be disabled once at target
            XCTAssertFalse(incrementButton.isEnabled, "Increment should be disabled when at target")
        }
    }

    // MARK: - Allow Notes Feature Tests

    func testNoteAlertAppearsForAllowsNoteHabit() throws {
        createTestHabitWithNote(name: "Note Alert Test")

        let completionButton = app.buttons["completion_button_Note_Alert_Test"]
        XCTAssertTrue(completionButton.waitForExistence(timeout: 3))
        completionButton.tap()

        let noteAlert = app.alerts["Add Note"]
        XCTAssertTrue(noteAlert.waitForExistence(timeout: 2), "Note alert should appear for habits with allowsNote enabled")
    }

    func testNoteAlertDoesNotAppearForNonAllowsNoteHabit() throws {
        createTestHabit(name: "No Note Alert Test")

        let completionButton = app.buttons["completion_button_No_Note_Alert_Test"]
        XCTAssertTrue(completionButton.waitForExistence(timeout: 3))
        completionButton.tap()

        let noteAlert = app.alerts["Add Note"]
        XCTAssertFalse(noteAlert.waitForExistence(timeout: 1), "Note alert should NOT appear for habits without allowsNote")

        let checkmark = app.images["completion_checkmark"]
        XCTAssertTrue(checkmark.waitForExistence(timeout: 2), "Habit should complete without note alert")
    }

    func testNoteAlertHasSkipAndSaveButtons() throws {
        createTestHabitWithNote(name: "Note Buttons Test")

        let completionButton = app.buttons["completion_button_Note_Buttons_Test"]
        XCTAssertTrue(completionButton.waitForExistence(timeout: 3))
        completionButton.tap()

        let noteAlert = app.alerts["Add Note"]
        XCTAssertTrue(noteAlert.waitForExistence(timeout: 2))
        XCTAssertTrue(noteAlert.buttons["Skip"].exists, "Skip button should exist")
        XCTAssertTrue(noteAlert.buttons["Save"].exists, "Save button should exist")
        XCTAssertTrue(noteAlert.textFields.firstMatch.exists, "Note text field should exist")
    }

    func testNoteAlertSkipCompletesHabit() throws {
        createTestHabitWithNote(name: "Note Skip Test")

        let completionButton = app.buttons["completion_button_Note_Skip_Test"]
        XCTAssertTrue(completionButton.waitForExistence(timeout: 3))
        completionButton.tap()

        let noteAlert = app.alerts["Add Note"]
        XCTAssertTrue(noteAlert.waitForExistence(timeout: 2))
        noteAlert.buttons["Skip"].tap()

        let checkmark = app.images["completion_checkmark"]
        XCTAssertTrue(checkmark.waitForExistence(timeout: 2), "Habit should complete after skipping note")
    }

    func testNoteAlertSaveCompletesHabit() throws {
        createTestHabitWithNote(name: "Note Save Test")

        let completionButton = app.buttons["completion_button_Note_Save_Test"]
        XCTAssertTrue(completionButton.waitForExistence(timeout: 3))
        completionButton.tap()

        let noteAlert = app.alerts["Add Note"]
        XCTAssertTrue(noteAlert.waitForExistence(timeout: 2))
        noteAlert.textFields.firstMatch.typeText("Great session!")
        noteAlert.buttons["Save"].tap()

        let checkmark = app.images["completion_checkmark"]
        XCTAssertTrue(checkmark.waitForExistence(timeout: 2), "Habit should complete after saving note")
    }

    // MARK: - Special Character Tests

    func testSpecialCharactersInName() throws {
        createTestHabit(name: "Habit émoji test")

        let habitRow = app.buttons.matching(NSPredicate(format: "label CONTAINS 'Habit'")).firstMatch
        XCTAssertTrue(habitRow.waitForExistence(timeout: 3), "Habit with special characters should display")
    }

    // MARK: - Accessibility Tests

    func testHabitRowIsAccessible() throws {
        createTestHabit(name: "Accessibility Test")

        let habitRow = app.buttons["habit_cell_Accessibility_Test"]
        XCTAssertTrue(habitRow.waitForExistence(timeout: 3))
        XCTAssertTrue(habitRow.isAccessibilityElement, "Habit row should be an accessibility element")
    }

    func testCompletionButtonIsAccessible() throws {
        createTestHabit(name: "Button Accessibility Test")

        let completionButton = app.buttons["completion_button_Button_Accessibility_Test"]
        XCTAssertTrue(completionButton.waitForExistence(timeout: 3))
        XCTAssertTrue(completionButton.isAccessibilityElement, "Completion button should be an accessibility element")
    }
}
