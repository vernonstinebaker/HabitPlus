import XCTest

final class HabitDeleteConfirmationUITests: XCTestCase {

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

    private func createHabit(_ name: String) {
        let addBtn = app.buttons["add_habit_button"]
        XCTAssertTrue(addBtn.waitForExistence(timeout: 3))
        addBtn.tap()
        let nameField = app.textFields["habit_name_field"]
        XCTAssertTrue(nameField.waitForExistence(timeout: 3))
        nameField.tap()
        nameField.typeText(name)
        let saveBtn = app.buttons["save_habit_button"]
        XCTAssertTrue(saveBtn.waitForExistence(timeout: 3))
        XCTAssertTrue(saveBtn.isEnabled)
        saveBtn.tap()
        let safeName = name.replacingOccurrences(of: " ", with: "_")
        XCTAssertTrue(app.buttons["habit_cell_\(safeName)"].waitForExistence(timeout: 5))
    }

    /// Returns the List Cell (UITableViewCell/UICollectionViewCell) containing a habit_cell_ button.
    /// SwiftUI swipe actions are accessible from the row/cell level, not inner buttons.
    private func listCell(for habitName: String) -> XCUIElement {
        let safeName = habitName.replacingOccurrences(of: " ", with: "_")
        return app.cells.containing(.button, identifier: "habit_cell_\(safeName)").element
    }

    /// Taps a delete-confirmation dialog button matching a predicate on its label.
    /// iOS confirmationDialog buttons may not honour accessibilityIdentifier, so we match by label.
    private func tapDialogButton(containing text: String) {
        let btn = app.buttons.matching(NSPredicate(format: "label CONTAINS[c] %@", text)).firstMatch
        XCTAssertTrue(btn.waitForExistence(timeout: 3), "Dialog button containing '\(text)' should appear")
        btn.tap()
    }

    // MARK: - Delete Confirmation Tests

    func testSwipeLeftShowsDeleteButton() throws {
        createHabit("Swipe Delete Habit")
        let cell = listCell(for: "Swipe Delete Habit")
        XCTAssertTrue(cell.waitForExistence(timeout: 3))
        cell.swipeLeft()

        let deleteBtn = app.buttons["delete_button_Swipe_Delete_Habit"]
        XCTAssertTrue(deleteBtn.waitForExistence(timeout: 3), "Delete button should appear after swipe left")
    }

    func testDeleteButtonShowsConfirmationDialog() throws {
        createHabit("Confirm Delete Habit")
        let cell = listCell(for: "Confirm Delete Habit")
        XCTAssertTrue(cell.waitForExistence(timeout: 3))
        cell.swipeLeft()

        let deleteBtn = app.buttons["delete_button_Confirm_Delete_Habit"]
        XCTAssertTrue(deleteBtn.waitForExistence(timeout: 3))
        deleteBtn.tap()

        // confirmationDialog shows a button labelled 'Delete "Confirm Delete Habit"'
        let confirmBtn = app.buttons.matching(NSPredicate(format: "label CONTAINS[c] 'Confirm Delete Habit'")).firstMatch
        XCTAssertTrue(confirmBtn.waitForExistence(timeout: 3), "Confirmation dialog should appear")
    }

    func testConfirmDeleteRemovesHabit() throws {
        createHabit("Remove This Habit")
        let cell = listCell(for: "Remove This Habit")
        XCTAssertTrue(cell.waitForExistence(timeout: 3))
        cell.swipeLeft()

        app.buttons["delete_button_Remove_This_Habit"].tap()
        tapDialogButton(containing: "Remove This Habit")  // 'Delete "Remove This Habit"'

        XCTAssertFalse(
            app.buttons["habit_cell_Remove_This_Habit"].waitForExistence(timeout: 3),
            "Habit should be removed from the list"
        )
    }

    func testCancelDeleteKeepsHabit() throws {
        createHabit("Keep This Habit")
        let cell = listCell(for: "Keep This Habit")
        XCTAssertTrue(cell.waitForExistence(timeout: 3))
        cell.swipeLeft()

        app.buttons["delete_button_Keep_This_Habit"].tap()
        // Cancel button label is "Cancel"
        tapDialogButton(containing: "Cancel")

        XCTAssertTrue(
            app.buttons["habit_cell_Keep_This_Habit"].waitForExistence(timeout: 3),
            "Habit should remain after cancelling delete"
        )
    }

    func testDeleteLastHabitShowsEmptyState() throws {
        createHabit("Only Habit")
        let cell = listCell(for: "Only Habit")
        XCTAssertTrue(cell.waitForExistence(timeout: 3))
        cell.swipeLeft()

        app.buttons["delete_button_Only_Habit"].tap()
        tapDialogButton(containing: "Only Habit")  // 'Delete "Only Habit"'

        let emptyState = app.staticTexts["No Habits"]
        XCTAssertTrue(emptyState.waitForExistence(timeout: 5), "Empty state should appear after deleting last habit")
    }
}
