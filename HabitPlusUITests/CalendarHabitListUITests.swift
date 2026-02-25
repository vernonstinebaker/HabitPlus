import XCTest

final class CalendarHabitListUITests: XCTestCase {
    var app: XCUIApplication!
    
    override func setUpWithError() throws {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launchArguments = ["UITesting"]
        app.launch()
    }
    
    override func tearDownWithError() throws {
        app = nil
    }
    
    // MARK: - Helper Methods
    
    private func navigateToCalendarTab() {
        let calendarTab = app.tabBars.buttons["Calendar"]
        if calendarTab.waitForExistence(timeout: 2) {
            calendarTab.tap()
        }
    }
    
    private func createTestHabit(name: String = "Test Habit") {
        let addHabitButton = app.buttons["add_habit_button"]
        if addHabitButton.waitForExistence(timeout: 2) {
            addHabitButton.tap()
            
            let nameField = app.textFields["habit_name_field"]
            nameField.tap()
            nameField.typeText(name)
            
            let saveButton = app.buttons["save_habit_button"]
            saveButton.tap()
        }
    }
    
    private func selectDate(year: Int, month: Int, day: Int) {
        // Navigate to specific date in calendar
        let dateCell = app.buttons["day_cell_\(year)_\(month)_\(day)"]
        if dateCell.waitForExistence(timeout: 2) {
            dateCell.tap()
        }
    }
    
    // MARK: - Calendar Habit List Display Tests
    
    func testCalendarHabitListDisplaysWhenDateSelected() throws {
        navigateToCalendarTab()
        
        // Select today's date
        let today = Date()
        let calendar = Calendar.current
        let year = calendar.component(.year, from: today)
        let month = calendar.component(.month, from: today)
        let day = calendar.component(.day, from: today)
        
        selectDate(year: year, month: month, day: day)
        
        // Verify habit list appears
        let habitList = app.scrollViews["calendar_habit_list"]
        XCTAssertTrue(habitList.waitForExistence(timeout: 2), "Calendar habit list should appear when date is selected")
    }
    
    func testCalendarHabitListShowsEmptyState() throws {
        navigateToCalendarTab()
        
        // Select a date with no habits
        selectDate(year: 2025, month: 1, day: 1)
        
        // Verify empty state message
        let emptyStateLabel = app.staticTexts["no_habits_message"]
        XCTAssertTrue(emptyStateLabel.waitForExistence(timeout: 2), "Empty state message should appear when no habits exist")
    }
    
    func testCalendarHabitListShowsHabitsForSelectedDate() throws {
        // Create a habit first
        createTestHabit(name: "Calendar Test Habit")
        
        navigateToCalendarTab()
        
        // Select today
        let today = Date()
        let calendar = Calendar.current
        let year = calendar.component(.year, from: today)
        let month = calendar.component(.month, from: today)
        let day = calendar.component(.day, from: today)
        
        selectDate(year: year, month: month, day: day)
        
        // Verify habit appears in list
        let habitCell = app.buttons["habit_cell_Calendar_Test_Habit"]
        XCTAssertTrue(habitCell.waitForExistence(timeout: 3), "Created habit should appear in calendar habit list")
    }
    
    // MARK: - Completion Status Tests
    
    func testCalendarHabitListShowsCompletionStatus() throws {
        createTestHabit(name: "Completion Status Habit")
        
        navigateToCalendarTab()
        
        let today = Date()
        let calendar = Calendar.current
        let year = calendar.component(.year, from: today)
        let month = calendar.component(.month, from: today)
        let day = calendar.component(.day, from: today)
        
        selectDate(year: year, month: month, day: day)
        
        // Check for completion indicator
        let completionIndicator = app.images["completion_status_Completion_Status_Habit"]
        XCTAssertTrue(completionIndicator.waitForExistence(timeout: 2), "Completion status indicator should be visible")
    }
    
    func testCalendarHabitListTogglesCompletion() throws {
        createTestHabit(name: "Toggle Completion Habit")
        
        navigateToCalendarTab()
        
        let today = Date()
        let calendar = Calendar.current
        let year = calendar.component(.year, from: today)
        let month = calendar.component(.month, from: today)
        let day = calendar.component(.day, from: today)
        
        selectDate(year: year, month: month, day: day)
        
        // Tap completion button
        let completionButton = app.buttons["completion_button_Toggle_Completion_Habit"]
        if completionButton.waitForExistence(timeout: 2) {
            completionButton.tap()
            
            // Verify completion state changed
            let completedIndicator = app.images["completed_indicator_Toggle_Completion_Habit"]
            XCTAssertTrue(completedIndicator.waitForExistence(timeout: 2), "Habit should show completed state after toggle")
        }
    }
    
    // MARK: - Navigation Tests
    
    func testCalendarHabitListNavigatesToHabitDetail() throws {
        createTestHabit(name: "Navigation Test Habit")
        
        navigateToCalendarTab()
        
        let today = Date()
        let calendar = Calendar.current
        let year = calendar.component(.year, from: today)
        let month = calendar.component(.month, from: today)
        let day = calendar.component(.day, from: today)
        
        selectDate(year: year, month: month, day: day)
        
        // Tap habit cell
        let habitCell = app.buttons["habit_cell_Navigation_Test_Habit"]
        if habitCell.waitForExistence(timeout: 2) {
            habitCell.tap()
            
            // Verify navigation to detail view
            let detailView = app.otherElements["habit_detail_view"]
            XCTAssertTrue(detailView.waitForExistence(timeout: 2), "Should navigate to habit detail view")
        }
    }
    
    // MARK: - Multiple Per Day Tests
    
    func testCalendarHabitListShowsMultiplePerDayProgress() throws {
        // Create habit with multiple per day
        let addHabitButton = app.buttons["add_habit_button"]
        if addHabitButton.waitForExistence(timeout: 2) {
            addHabitButton.tap()
            
            let nameField = app.textFields["habit_name_field"]
            nameField.tap()
            nameField.typeText("Multiple Per Day Habit")
            
            // Enable multiple per day
            let multipleToggle = app.switches["multiple_per_day_toggle"]
            if multipleToggle.exists {
                multipleToggle.tap()
            }
            
            let saveButton = app.buttons["save_habit_button"]
            saveButton.tap()
        }
        
        navigateToCalendarTab()
        
        let today = Date()
        let calendar = Calendar.current
        let year = calendar.component(.year, from: today)
        let month = calendar.component(.month, from: today)
        let day = calendar.component(.day, from: today)
        
        selectDate(year: year, month: month, day: day)
        
        // Verify progress counter
        let progressLabel = app.staticTexts["progress_label_Multiple_Per_Day_Habit"]
        XCTAssertTrue(progressLabel.waitForExistence(timeout: 2), "Progress label should be visible for multiple per day habits")
    }
    
    func testCalendarHabitListIncrementsMultiplePerDay() throws {
        // This test assumes a habit with multiple per day exists
        navigateToCalendarTab()
        
        let today = Date()
        let calendar = Calendar.current
        let year = calendar.component(.year, from: today)
        let month = calendar.component(.month, from: today)
        let day = calendar.component(.day, from: today)
        
        selectDate(year: year, month: month, day: day)
        
        // Find increment button
        let incrementButton = app.buttons["increment_button_Multiple_Per_Day_Habit"]
        if incrementButton.waitForExistence(timeout: 2) {
            let progressLabel = app.staticTexts["progress_label_Multiple_Per_Day_Habit"]
            let initialProgress = progressLabel.label
            
            incrementButton.tap()
            
            // Verify progress increased
            XCTAssertNotEqual(progressLabel.label, initialProgress, "Progress should increase after increment")
        }
    }
}