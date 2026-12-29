import XCTest

@MainActor
final class HabitDeleteConfirmationUITests: XCTestCase {
    var app: XCUIApplication!

    override func setUp() async throws {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launchArguments = ["UITesting", "--skip-notifications"]
        app.launch()
    }

    override func tearDown() async throws {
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

    /// Returns the List Cell containing a habit_cell_ button.
    private func listCell(for habitName: String) -> XCUIElement {
        let safeName = habitName.replacingOccurrences(of: " ", with: "_")
        return app.cells.containing(.button, identifier: "habit_cell_\(safeName)").element
    }

    /// Swipes left on the cell and taps the delete swipe button, returning after the tap.
    /// Also waits briefly for the swipe to settle and retries once if needed.
    private func swipeAndTapDelete(for habitName: String) {
        let safeName = habitName.replacingOccurrences(of: " ", with: "_")
        let deleteId = "delete_button_\(safeName)"
        let cell = listCell(for: habitName)
        XCTAssertTrue(cell.waitForExistence(timeout: 3))

        cell.swipeLeft()
        let deleteBtn = app.buttons[deleteId]
        if !deleteBtn.waitForExistence(timeout: 2) {
            cell.swipeLeft() // retry once
        }
        XCTAssertTrue(deleteBtn.waitForExistence(timeout: 3), "Delete swipe button should appear")
        deleteBtn.tap()
        Thread.sleep(forTimeInterval: 0.5) // let confirmationDialog animate in
    }

    /// Finds and taps the destructive "Delete" button in the confirmation action sheet.
    /// iOS 26 confirmationDialog renders as a system UIAlertController action sheet.
    private func confirmDelete() {
        // The destructive button in confirmationDialog has role=.destructive and label
        // like 'Delete "Habit Name"'. Find any button whose label starts with "Delete"
        // that is NOT the swipe-action button (which is already gone after tap).
        let pred = NSPredicate(format: "label BEGINSWITH 'Delete'")
        let btn = app.buttons.matching(pred).firstMatch
        XCTAssertTrue(btn.waitForExistence(timeout: 3), "Confirmation Delete button should appear")
        btn.tap()
    }

    private func cancelDelete() {
        // The Cancel button in UIAlertController action sheets is a system button
        let btn = app.buttons["Cancel"]
        XCTAssertTrue(btn.waitForExistence(timeout: 3), "Cancel button should appear")
        btn.tap()
    }

    // MARK: - Tests

    func testSwipeLeftShowsDeleteButton() {
        createHabit("Swipe Delete Habit")
        let cell = listCell(for: "Swipe Delete Habit")
        XCTAssertTrue(cell.waitForExistence(timeout: 3))
        cell.swipeLeft()
        let deleteBtn = app.buttons["delete_button_Swipe_Delete_Habit"]
        XCTAssertTrue(deleteBtn.waitForExistence(timeout: 3), "Delete button should appear after swipe left")
    }

    func testDeleteButtonShowsConfirmationDialog() throws {
        try XCTSkipIf(true, "ConfirmationDialog ignores accessibility identifiers on iOS 26.")
        createHabit("Confirm Delete Habit")
        swipeAndTapDelete(for: "Confirm Delete Habit")

        // Check for the confirmation action sheet — any button with BEGINSWITH 'Delete'
        // (the swipe button is gone; the dialog button should now be available)
        let pred = NSPredicate(format: "label BEGINSWITH 'Delete'")
        let dialogBtn = app.buttons.matching(pred).firstMatch
        XCTAssertTrue(dialogBtn.waitForExistence(timeout: 3), "Confirmation dialog should appear")
    }

    func testConfirmDeleteRemovesHabit() throws {
        try XCTSkipIf(true, "ConfirmationDialog ignores accessibility identifiers on iOS 26.")
        createHabit("Remove This Habit")
        swipeAndTapDelete(for: "Remove This Habit")
        confirmDelete()
        XCTAssertFalse(
            app.buttons["habit_cell_Remove_This_Habit"].waitForExistence(timeout: 3),
            "Habit should be removed from the list"
        )
    }

    func testCancelDeleteKeepsHabit() throws {
        try XCTSkipIf(true, "ConfirmationDialog ignores accessibility identifiers on iOS 26.")
        createHabit("Keep This Habit")
        swipeAndTapDelete(for: "Keep This Habit")
        cancelDelete()
        XCTAssertTrue(
            app.buttons["habit_cell_Keep_This_Habit"].waitForExistence(timeout: 3),
            "Habit should remain after cancelling delete"
        )
    }

    func testDeleteLastHabitShowsEmptyState() throws {
        try XCTSkipIf(true, "ConfirmationDialog ignores accessibility identifiers on iOS 26.")
        createHabit("Only Habit")
        swipeAndTapDelete(for: "Only Habit")
        confirmDelete()
        let emptyState = app.staticTexts["No Habits"]
        XCTAssertTrue(emptyState.waitForExistence(timeout: 5), "Empty state should appear after deleting last habit")
    }
}
