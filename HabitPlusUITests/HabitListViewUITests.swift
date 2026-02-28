import XCTest

final class HabitListViewUITests: XCTestCase {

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

    private func createHabit(_ name: String) {
        let addBtn = app.buttons["add_habit_button"]
        XCTAssertTrue(addBtn.waitForExistence(timeout: 3))
        addBtn.tap()
        let nameField = app.textFields["habit_name_field"]
        XCTAssertTrue(nameField.waitForExistence(timeout: 3))
        nameField.tap()
        nameField.typeText(name)
        app.buttons["save_habit_button"].tap()
    }

    // MARK: - List Display

    func testEmptyStateShownWhenNoHabits() throws {
        // With no habits the "No Habits" ContentUnavailableView should be visible
        let emptyHeading = app.staticTexts["No Habits"]
        XCTAssertTrue(emptyHeading.waitForExistence(timeout: 3), "Empty state should be shown when there are no habits")
    }

    func testHabitAppearsAfterCreation() throws {
        createHabit("List View Habit")
        let cell = app.buttons["habit_cell_List_View_Habit"]
        XCTAssertTrue(cell.waitForExistence(timeout: 3), "Created habit should appear in the list")
    }

    func testCalendarSectionVisibleOnLaunch() throws {
        // The custom calendar is embedded in the first section
        let prevBtn = app.buttons["previous_month_button"]
        XCTAssertTrue(prevBtn.waitForExistence(timeout: 3), "Calendar navigation should be visible on the habits screen")
    }

    // MARK: - Archive Toggle

    func testArchiveToggleButtonExists() throws {
        let toggleBtn = app.buttons["toggle_archived_view"]
        XCTAssertTrue(toggleBtn.waitForExistence(timeout: 3), "Archive toggle button should exist")
    }

    func testArchiveToggleSwitchesToArchivedView() throws {
        let toggleBtn = app.buttons["toggle_archived_view"]
        XCTAssertTrue(toggleBtn.waitForExistence(timeout: 3))
        toggleBtn.tap()

        let archivedHeading = app.navigationBars["Archived"]
        XCTAssertTrue(archivedHeading.waitForExistence(timeout: 2), "Navigation title should change to 'Archived'")
    }

    func testArchiveToggleSwitchesBackToHabits() throws {
        let toggleBtn = app.buttons["toggle_archived_view"]
        XCTAssertTrue(toggleBtn.waitForExistence(timeout: 3))
        toggleBtn.tap()
        toggleBtn.tap()

        let habitsHeading = app.navigationBars["Habits"]
        XCTAssertTrue(habitsHeading.waitForExistence(timeout: 2), "Navigation title should return to 'Habits'")
    }

    // MARK: - Navigation

    func testTappingHabitNavigatesToOverview() throws {
        createHabit("Nav Test Habit")
        let safeName = "Nav_Test_Habit"
        XCTAssertTrue(app.buttons["habit_cell_\(safeName)"].waitForExistence(timeout: 5))

        // Tap the containing List cell to activate the NavigationLink
        let cell = app.cells.containing(.button, identifier: "habit_cell_\(safeName)").element
        XCTAssertTrue(cell.waitForExistence(timeout: 3))
        cell.tap()

        let navTitle = app.navigationBars["Nav Test Habit"]
        XCTAssertTrue(navTitle.waitForExistence(timeout: 5), "Should navigate to habit overview")
    }
}
