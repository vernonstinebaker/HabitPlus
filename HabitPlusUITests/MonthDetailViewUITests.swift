import XCTest

@MainActor
final class MonthDetailViewUITests: XCTestCase {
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

    func testMonthDetailViewNavigation() throws {
        let habitName = "Month Detail Navigation"
        try createTestHabit(named: habitName)
        
        // Navigate to the habit overview (Year View) by tapping the habit's name
        app.staticTexts[habitName].tap()
        
        // Tap on the current month's grid to navigate to the detail view
        let month = Calendar.current.component(.month, from: Date())
        let year = Calendar.current.component(.year, from: Date())
        let monthGridIdentifier = "month_grid_\(month)_\(year)"
        app.buttons[monthGridIdentifier].tap()

        // Check for a stable element on the MonthDetailView to confirm navigation.
        XCTAssertTrue(app.staticTexts["Days Completed"].exists)
    }
    
    func testCompletionOnHabitListReflectsInMonthDetail() throws {
        let habitName = "ReflectInDetail"
        try createTestHabit(named: habitName)
        
        // Complete the habit on the main list
        app.buttons["completion_button_\(habitName)"].tap()
        
        // Navigate to the detail view by tapping the habit's name
        app.staticTexts[habitName].tap()
        let month = Calendar.current.component(.month, from: Date())
        let year = Calendar.current.component(.year, from: Date())
        let monthGridIdentifier = "month_grid_\(month)_\(year)"
        app.buttons[monthGridIdentifier].tap()
        
        // Verify the stat values
        XCTAssertEqual(app.staticTexts["days_completed_value"].label, "1")
        XCTAssertEqual(app.staticTexts["current_streak_value"].label, "1")
        XCTAssertEqual(app.staticTexts["max_streak_value"].label, "1")
    }
    
    func testCompletionInMonthDetailView() throws {
        let habitName = "CompleteInDetail"
        try createTestHabit(named: habitName)
        
        // Navigate to the detail view by tapping the habit's name
        app.staticTexts[habitName].tap()
        let month = Calendar.current.component(.month, from: Date())
        let year = Calendar.current.component(.year, from: Date())
        let monthGridIdentifier = "month_grid_\(month)_\(year)"
        app.buttons[monthGridIdentifier].tap()
        
        // Tap the cell for today to complete it
        let day = Calendar.current.component(.day, from: Date())
        let dayCellIdentifier = "day_cell_\(day)_\(month)_\(year)"
        app.buttons[dayCellIdentifier].tap()
        
        // Verify the stat values
        XCTAssertEqual(app.staticTexts["days_completed_value"].label, "1")
        XCTAssertEqual(app.staticTexts["current_streak_value"].label, "1")
        XCTAssertEqual(app.staticTexts["max_streak_value"].label, "1")
        
        // Navigate back to the main list and verify completion
        app.tabBars.buttons["Habits"].tap()
        XCTAssertTrue(app.buttons["completion_button_\(habitName)"].isSelected)
    }
    
    func testStreakUpdates() throws {
        let habitName = "StreakTest"
        try createTestHabit(named: habitName)
        
        // Navigate to the detail view by tapping the habit's name
        app.staticTexts[habitName].tap()
        let month = Calendar.current.component(.month, from: Date())
        let year = Calendar.current.component(.year, from: Date())
        let monthGridIdentifier = "month_grid_\(month)_\(year)"
        app.buttons[monthGridIdentifier].tap()
        
        // Check initial streak values
        XCTAssertEqual(app.staticTexts["days_completed_value"].label, "0")
        XCTAssertEqual(app.staticTexts["current_streak_value"].label, "0")
        XCTAssertEqual(app.staticTexts["max_streak_value"].label, "0")
        
        // Complete 5 consecutive days
        let today = Calendar.current.component(.day, from: Date())
        for i in 0..<5 {
            let dayToTap = today - i
            let dayCellIdentifier = "day_cell_\(dayToTap)_\(month)_\(year)"
            app.buttons[dayCellIdentifier].tap()
        }
        
        // Check updated streak values
        XCTAssertEqual(app.staticTexts["days_completed_value"].label, "5")
        XCTAssertEqual(app.staticTexts["current_streak_value"].label, "5")
        XCTAssertEqual(app.staticTexts["max_streak_value"].label, "5")
    }
    
    func testMultiDayStreak() throws {
        let habitName = "MultiDayStreak"
        try createTestHabit(named: habitName)
        
        // Navigate to the detail view
        app.staticTexts[habitName].tap()
        let month = Calendar.current.component(.month, from: Date())
        let year = Calendar.current.component(.year, from: Date())
        let monthGridIdentifier = "month_grid_\(month)_\(year)"
        app.buttons[monthGridIdentifier].tap()
        
        // Complete today and yesterday
        let today = Calendar.current.component(.day, from: Date())
        let yesterday = today - 1
        
        app.buttons["day_cell_\(today)_\(month)_\(year)"].tap()
        app.buttons["day_cell_\(yesterday)_\(month)_\(year)"].tap()
        
        // Verify streaks
        XCTAssertEqual(app.staticTexts["days_completed_value"].label, "2")
        XCTAssertEqual(app.staticTexts["current_streak_value"].label, "2")
        XCTAssertEqual(app.staticTexts["max_streak_value"].label, "2")
        
        // Go back three days and complete that day. This does not break the current streak
        // which is calculated from today backwards.
        let threeDaysAgo = today - 3
        app.buttons["day_cell_\(threeDaysAgo)_\(month)_\(year)"].tap()
        
        // Verify streaks again
        XCTAssertEqual(app.staticTexts["days_completed_value"].label, "3")
        XCTAssertEqual(app.staticTexts["current_streak_value"].label, "2")
        XCTAssertEqual(app.staticTexts["max_streak_value"].label, "2")
    }

    private func createTestHabit(named name: String) throws {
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
