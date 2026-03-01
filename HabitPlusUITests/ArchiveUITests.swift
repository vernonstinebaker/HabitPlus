import XCTest

@MainActor
final class ArchiveUITests: XCTestCase {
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

    // MARK: - Archive Toggle Tests

    func testArchivedViewToggleExists() throws {
        let archiveToggle = app.buttons["toggle_archived_view"]
        XCTAssertTrue(archiveToggle.waitForExistence(timeout: 3), "Archive view toggle should be visible")
    }

    func testArchiveViewShowsArchivedHabits() throws {
        let archiveToggle = app.buttons["toggle_archived_view"]
        XCTAssertTrue(archiveToggle.waitForExistence(timeout: 3))
        archiveToggle.tap()

        let archivedTitle = app.staticTexts["Archived"]
        XCTAssertTrue(archivedTitle.waitForExistence(timeout: 3), "Should show Archived view")
    }

    func testCanToggleBackToActiveHabits() throws {
        let archiveToggle = app.buttons["toggle_archived_view"]
        XCTAssertTrue(archiveToggle.waitForExistence(timeout: 3))
        archiveToggle.tap()

        let archivedTitle = app.staticTexts["Archived"]
        XCTAssertTrue(archivedTitle.waitForExistence(timeout: 3))

        archiveToggle.tap()

        let habitsTitle = app.navigationBars["Habits"]
        XCTAssertTrue(habitsTitle.waitForExistence(timeout: 3), "Should return to Habits view")
    }

    func testHabitFormShowsArchiveToggle() throws {
        createTestHabit(name: "Archive Edit Habit")

        let formattedName = "Archive_Edit_Habit"
        XCTAssertTrue(app.buttons["habit_cell_\(formattedName)"].waitForExistence(timeout: 5))

        // Swipe on the List cell (NavigationLink row) to reveal swipe actions
        let cell = app.cells.containing(.button, identifier: "habit_cell_\(formattedName)").element
        XCTAssertTrue(cell.waitForExistence(timeout: 3))
        cell.swipeLeft()

        // Tap Edit from swipe actions
        let editButton = app.buttons["edit_button_\(formattedName)"]
        XCTAssertTrue(editButton.waitForExistence(timeout: 5), "Edit button should appear after swipe")
        editButton.tap()

        // Archive toggle is in the Options section — scroll with coordinate drag if needed
        let archiveToggle = app.switches["archive_habit_toggle"]
        if !archiveToggle.waitForExistence(timeout: 2) {
            // Coordinate-drag: works on iOS 26 where Form is not a UIScrollView
            let start = app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.7))
            let end   = app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.3))
            start.press(forDuration: 0.01, thenDragTo: end)
            Thread.sleep(forTimeInterval: 0.3)
        }
        XCTAssertTrue(archiveToggle.waitForExistence(timeout: 5), "Archive toggle should be visible in edit mode")
    }

    // MARK: - Helper Methods

    private func createTestHabit(name: String) {
        let addButton = app.buttons["add_habit_button"]
        XCTAssertTrue(addButton.waitForExistence(timeout: 3), "Add habit button should exist")
        addButton.tap()

        let nameField = app.textFields["habit_name_field"]
        XCTAssertTrue(nameField.waitForExistence(timeout: 3), "Name field should appear")
        nameField.tap()
        nameField.typeText(name)   // No trailing \n — that would embed into the name

        let saveButton = app.buttons["save_habit_button"]
        XCTAssertTrue(saveButton.waitForExistence(timeout: 3), "Save button should exist")
        XCTAssertTrue(saveButton.isEnabled, "Save button should be enabled")
        saveButton.tap()

        // Verify habit appears in list
        let safeName = name.replacingOccurrences(of: " ", with: "_")
        let habitCell = app.buttons["habit_cell_\(safeName)"]
        XCTAssertTrue(habitCell.waitForExistence(timeout: 5), "Habit '\(name)' should appear in list")
    }
}
