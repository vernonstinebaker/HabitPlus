import XCTest

@MainActor
final class MonthGridViewUITests: XCTestCase {
    var app: XCUIApplication!

    override func setUpWithError() throws {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launchArguments = ["UITesting"]
        app.launch()
    }

    override func tearDownWithError() throws {
        app.terminate()
    }

    func testMonthGridView() throws {
        try createTestHabit(named: "Month Grid Test")
        
        // After creating the habit, we are on the HabitListView.
        // We need to tap the habit to navigate to the HabitOverviewView where the grid is.
        app.staticTexts["Month Grid Test"].tap()
        
        let month = Calendar.current.component(.month, from: Date())
        let year = Calendar.current.component(.year, from: Date())
        
        // Now that we are on the HabitOverviewView, we can find the grid.
        let monthGridIdentifier = "month_grid_\(month)_\(year)"
        XCTAssertTrue(app.buttons[monthGridIdentifier].exists)
    }
    
    private func createTestHabit(
        named name: String = "Test Habit"
    ) throws {
        app.navigationBars["Habits"].buttons["Add Habit"].tap()
        XCTAssertTrue(app.navigationBars["Add Habit"].exists)
        
        let nameField = app.textFields["Habit Name"]
        XCTAssertTrue(nameField.exists)
        nameField.tap()
        nameField.typeText(name)
        
        let descField = app.textFields["Description"]
        XCTAssertTrue(descField.exists)
        descField.tap()
        descField.typeText("Test Description")
        
        app.navigationBars["Add Habit"].buttons["Save"].tap()
        XCTAssertTrue(app.staticTexts[name].exists)
    }
}
