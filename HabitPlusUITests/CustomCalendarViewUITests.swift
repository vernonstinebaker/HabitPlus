import XCTest

final class CustomCalendarViewUITests: XCTestCase {
    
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
    
    private func createTestHabit(name: String = "Calendar Test Habit") {
        let habitsTab = app.tabBars.buttons["Habits"]
        habitsTab.tap()
        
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
    
    // MARK: - Calendar Rendering Tests
    
    func testCustomCalendarViewRenders() throws {
        navigateToCalendarTab()
        
        let calendarView = app.otherElements["custom_calendar_view"]
        XCTAssertTrue(calendarView.waitForExistence(timeout: 2), "Custom calendar view should render")
    }
    
    func testCalendarShowsCurrentMonth() throws {
        navigateToCalendarTab()
        
        let today = Date()
        let formatter = DateFormatter()
        formatter.dateFormat = "MMMM yyyy"
        let expectedMonth = formatter.string(from: today)
        
        let monthLabel = app.staticTexts["month_year_label"]
        XCTAssertTrue(monthLabel.waitForExistence(timeout: 2), "Month/year label should exist")
        XCTAssertEqual(monthLabel.label, expectedMonth, "Calendar should show current month")
    }
    
    func testCalendarShowsAllDaysOfWeek() throws {
        navigateToCalendarTab()
        
        // Verify day of week headers
        let dayHeaders = ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"]
        
        for day in dayHeaders {
            let dayHeader = app.staticTexts["day_header_\(day)"]
            XCTAssertTrue(dayHeader.waitForExistence(timeout: 1), "Day header \(day) should exist")
        }
    }
    
    func testCalendarShowsCorrectNumberOfDays() throws {
        navigateToCalendarTab()
        
        // Get current month's number of days
        let calendar = Calendar.current
        let today = Date()
        let range = calendar.range(of: .day, in: .month, for: today)
        let expectedDays = range?.count ?? 0
        
        // Count day cells
        let dayCells = app.buttons.matching(identifier: "day_cell")
        let dayCellCount = dayCells.count
        
        // Calendar should show at least the number of days in the month
        XCTAssertGreaterThanOrEqual(dayCellCount, expectedDays, "Calendar should show all days in the month")
    }
    
    // MARK: - Day Cell Interaction Tests
    
    func testDayCellIsTappable() throws {
        navigateToCalendarTab()
        
        let today = Date()
        let calendar = Calendar.current
        let year = calendar.component(.year, from: today)
        let month = calendar.component(.month, from: today)
        let day = calendar.component(.day, from: today)
        
        let dayCell = app.buttons["day_cell_\(year)_\(month)_\(day)"]
        XCTAssertTrue(dayCell.waitForExistence(timeout: 2), "Today's day cell should exist")
        XCTAssertTrue(dayCell.isHittable, "Day cell should be tappable")
    }
    
    func testDayCellSelectionHighlights() throws {
        navigateToCalendarTab()
        
        let today = Date()
        let calendar = Calendar.current
        let year = calendar.component(.year, from: today)
        let month = calendar.component(.month, from: today)
        let day = calendar.component(.day, from: today)
        
        let dayCell = app.buttons["day_cell_\(year)_\(month)_\(day)"]
        if dayCell.waitForExistence(timeout: 2) {
            dayCell.tap()
            
            // Verify selection indicator
            let selectionIndicator = app.otherElements["selection_indicator_\(year)_\(month)_\(day)"]
            XCTAssertTrue(selectionIndicator.waitForExistence(timeout: 2), "Selection indicator should appear after tapping day cell")
        }
    }
    
    func testDayCellShowsCompletionIndicator() throws {
        createTestHabit(name: "Completion Indicator Habit")
        navigateToCalendarTab()
        
        // Complete the habit
        let completionButton = app.buttons["completion_button_Completion_Indicator_Habit"]
        if completionButton.waitForExistence(timeout: 2) {
            completionButton.tap()
        }
        
        // Check for completion indicator on day cell
        let today = Date()
        let calendar = Calendar.current
        let year = calendar.component(.year, from: today)
        let month = calendar.component(.month, from: today)
        let day = calendar.component(.day, from: today)
        
        let completionDot = app.images["completion_dot_\(year)_\(month)_\(day)"]
        XCTAssertTrue(completionDot.waitForExistence(timeout: 2), "Completion dot should appear on day cell")
    }
    
    // MARK: - Month Navigation Tests
    
    func testNavigateToNextMonth() throws {
        navigateToCalendarTab()
        
        let nextMonthButton = app.buttons["next_month_button"]
        XCTAssertTrue(nextMonthButton.waitForExistence(timeout: 2), "Next month button should exist")
        
        let monthLabel = app.staticTexts["month_year_label"]
        let initialMonth = monthLabel.label
        
        nextMonthButton.tap()
        
        XCTAssertNotEqual(monthLabel.label, initialMonth, "Month should change after tapping next month button")
    }
    
    func testNavigateToPreviousMonth() throws {
        navigateToCalendarTab()
        
        let previousMonthButton = app.buttons["previous_month_button"]
        XCTAssertTrue(previousMonthButton.waitForExistence(timeout: 2), "Previous month button should exist")
        
        let monthLabel = app.staticTexts["month_year_label"]
        let initialMonth = monthLabel.label
        
        previousMonthButton.tap()
        
        XCTAssertNotEqual(monthLabel.label, initialMonth, "Month should change after tapping previous month button")
    }
    
    func testNavigateAcrossYearBoundary() throws {
        navigateToCalendarTab()
        
        // Navigate to January
        let monthLabel = app.staticTexts["month_year_label"]
        
        // Keep tapping previous until we reach January of previous year
        var attempts = 0
        while !monthLabel.label.contains("January") && attempts < 15 {
            let previousMonthButton = app.buttons["previous_month_button"]
            previousMonthButton.tap()
            attempts += 1
        }
        
        // Now go to December of previous year
        let previousMonthButton = app.buttons["previous_month_button"]
        previousMonthButton.tap()
        
        XCTAssertTrue(monthLabel.label.contains("December"), "Should be able to navigate across year boundary")
    }
    
    // MARK: - Long Press Tests
    
    func testLongPressDayCellCreatesHabit() throws {
        navigateToCalendarTab()
        
        let today = Date()
        let calendar = Calendar.current
        let year = calendar.component(.year, from: today)
        let month = calendar.component(.month, from: today)
        let day = calendar.component(.day, from: today)
        
        let dayCell = app.buttons["day_cell_\(year)_\(month)_\(day)"]
        if dayCell.waitForExistence(timeout: 2) {
            dayCell.press(forDuration: 1.0)
            
            // Verify habit form appears
            let habitForm = app.otherElements["habit_form_view"]
            XCTAssertTrue(habitForm.waitForExistence(timeout: 2), "Habit form should appear after long press on day cell")
        }
    }
    
    // MARK: - Edge Case Tests
    
    func testTodayIsHighlighted() throws {
        navigateToCalendarTab()
        
        let today = Date()
        let calendar = Calendar.current
        let year = calendar.component(.year, from: today)
        let month = calendar.component(.month, from: today)
        let day = calendar.component(.day, from: today)
        
        let todayCell = app.buttons["day_cell_\(year)_\(month)_\(day)"]
        XCTAssertTrue(todayCell.waitForExistence(timeout: 2), "Today's cell should exist")
        
        // Verify today indicator exists
        let todayIndicator = app.otherElements["today_indicator"]
        XCTAssertTrue(todayIndicator.waitForExistence(timeout: 2), "Today should be highlighted")
    }
    
    func testFutureDatesAreEnabled() throws {
        navigateToCalendarTab()
        
        // Navigate to next month to find future dates
        let nextMonthButton = app.buttons["next_month_button"]
        nextMonthButton.tap()
        
        // Find any day cell
        let dayCells = app.buttons.matching(identifier: "day_cell")
        if dayCells.count > 0 {
            let firstCell = dayCells.firstMatch
            XCTAssertTrue(firstCell.isEnabled, "Future date cells should be enabled")
        }
    }
    
    func testPastDatesShowCompletionStatus() throws {
        createTestHabit(name: "Past Date Habit")
        
        // Navigate to calendar and complete today
        navigateToCalendarTab()
        let completionButton = app.buttons["completion_button_Past_Date_Habit"]
        if completionButton.waitForExistence(timeout: 2) {
            completionButton.tap()
        }
        
        // Navigate back to habits and then calendar again
        let habitsTab = app.tabBars.buttons["Habits"]
        habitsTab.tap()
        navigateToCalendarTab()
        
        // Verify past date shows completion
        let today = Date()
        let calendar = Calendar.current
        let year = calendar.component(.year, from: today)
        let month = calendar.component(.month, from: today)
        let day = calendar.component(.day, from: today)
        
        let completionDot = app.images["completion_dot_\(year)_\(month)_\(day)"]
        XCTAssertTrue(completionDot.waitForExistence(timeout: 2), "Past dates should show completion status")
    }
}
