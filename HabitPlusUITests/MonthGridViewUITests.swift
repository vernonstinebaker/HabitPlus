import XCTest

@MainActor
final class MonthGridViewUITests: XCTestCase {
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

    /// Creates a habit and navigates to HabitOverviewView by tapping the NavigationLink cell row.
    private func createHabitAndNavigateToOverview(_ name: String) {
        // Create the habit
        let addBtn = app.buttons["add_habit_button"]
        XCTAssertTrue(addBtn.waitForExistence(timeout: 3))
        addBtn.tap()
        let nameField = app.textFields["habit_name_field"]
        XCTAssertTrue(nameField.waitForExistence(timeout: 3))
        nameField.tap()
        nameField.typeText(name)
        let saveBtn = app.buttons["save_habit_button"]
        XCTAssertTrue(saveBtn.waitForExistence(timeout: 3))
        saveBtn.tap()

        // Wait for the cell then tap the LIST CELL (NavigationLink), not the inner button
        let safeName = name.replacingOccurrences(of: " ", with: "_")
        let habitBtn = app.buttons["habit_cell_\(safeName)"]
        XCTAssertTrue(habitBtn.waitForExistence(timeout: 5))

        // Tap the containing cell to activate the NavigationLink
        let cell = app.cells.containing(.button, identifier: "habit_cell_\(safeName)").element
        XCTAssertTrue(cell.waitForExistence(timeout: 3))
        cell.tap()

        // HabitOverviewView nav title is the habit name
        XCTAssertTrue(app.navigationBars[name].waitForExistence(timeout: 5), "HabitOverviewView should open")
    }

    // MARK: - MonthGridView via HabitOverviewView

    func testYearNavigationButtonsExist() {
        createHabitAndNavigateToOverview("Year Nav Habit")
        XCTAssertTrue(
            app.buttons["previous_year_button"].waitForExistence(timeout: 3),
            "Previous year button should exist")
        XCTAssertTrue(app.buttons["next_year_button"].waitForExistence(timeout: 3), "Next year button should exist")
    }

    func testHabitOverviewLoadsMonthGrid() {
        createHabitAndNavigateToOverview("Grid Test Habit")
        let yearLabel = app.staticTexts["year_label"]
        XCTAssertTrue(yearLabel.waitForExistence(timeout: 3), "Year label should be visible in overview")
    }

    func testNavigateToPreviousYear() {
        createHabitAndNavigateToOverview("Previous Year Habit")
        let yearLabel = app.staticTexts["year_label"]
        XCTAssertTrue(yearLabel.waitForExistence(timeout: 3))
        let initialYear = yearLabel.label

        app.buttons["previous_year_button"].tap()

        let yearInt = Int(initialYear) ?? 0
        let expectedPrev = String(yearInt - 1)
        XCTAssertTrue(
            app.staticTexts[expectedPrev].waitForExistence(timeout: 3),
            "Year should decrement after tapping previous")
    }

    func testNextYearButtonDisabledForCurrentYear() {
        createHabitAndNavigateToOverview("Next Year Disable Habit")
        let nextYear = app.buttons["next_year_button"]
        XCTAssertTrue(nextYear.waitForExistence(timeout: 3))
        XCTAssertFalse(nextYear.isEnabled, "Next year should be disabled when at current year")
    }
}
