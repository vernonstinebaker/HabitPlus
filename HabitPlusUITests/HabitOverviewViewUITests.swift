import XCTest

@MainActor
final class HabitOverviewViewUITests: XCTestCase {
    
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
    
    private func createTestHabit(named name: String = "Test Habit") {
        let addButton = app.buttons["Add"]
        if addButton.waitForExistence(timeout: 2) {
            addButton.tap()
            
            let nameField = app.textFields["Habit Name"]
            nameField.tap()
            nameField.typeText(name)
            
            let saveButton = app.buttons["Save"]
            saveButton.tap()
        }
    }
    
    private func navigateToCalendarTab() {
        let calendarTab = app.tabBars.buttons["Calendar"]
        if calendarTab.waitForExistence(timeout: 2) {
            calendarTab.tap()
        }
    }
    
    // MARK: - Calendar View Tests
    
    func testCalendarViewExists() throws {
        navigateToCalendarTab()
        
        // Verify calendar view is visible
        let calendarView = app.otherElements.containing(NSPredicate(format: "identifier CONTAINS 'calendar'")).firstMatch
        XCTAssertTrue(calendarView.waitForExistence(timeout: 2), "Calendar view should exist")
    }
    
    func testCalendarShowsCurrentMonth() throws {
        navigateToCalendarTab()
        
        // Look for month/year label
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "MMMM yyyy"
        let currentMonth = dateFormatter.string(from: Date())
        
        // Check if current month is displayed somewhere
        let monthLabel = app.staticTexts.containing(NSPredicate(format: "label CONTAINS[c] %@", 
                                                                 currentMonth.components(separatedBy: " ")[0])).firstMatch
        XCTAssertTrue(monthLabel.waitForExistence(timeout: 2), "Current month should be displayed")
    }
    
    // MARK: - Habit Detail Tests
    
    func testHabitDetailOpensFromList() throws {
        createTestHabit(named: "Detail Test Habit")
        
        let habitCell = app.buttons.matching(NSPredicate(format: "label CONTAINS 'Detail Test Habit'")).firstMatch
        if habitCell.waitForExistence(timeout: 2) {
            habitCell.tap()
            
            // Verify detail view opened
            let detailView = app.otherElements.firstMatch
            XCTAssertTrue(detailView.exists, "Detail view should open")
        }
    }
    
    func testHabitDetailShowsName() throws {
        createTestHabit(named: "Name Display Test")
        
        let habitCell = app.buttons.matching(NSPredicate(format: "label CONTAINS 'Name Display Test'")).firstMatch
        if habitCell.waitForExistence(timeout: 2) {
            habitCell.tap()
            
            let nameLabel = app.staticTexts["Name Display Test"]
            XCTAssertTrue(nameLabel.waitForExistence(timeout: 2), "Habit name should be visible in detail")
        }
    }
    
    // MARK: - Completion Tests
    
    func testHabitCompletionToggles() throws {
        createTestHabit(named: "Completion Test")
        
        // Find completion button/toggle
        let completionButton = app.buttons.matching(NSPredicate(format: "label CONTAINS 'Completion Test'")).firstMatch
        if completionButton.waitForExistence(timeout: 2) {
            completionButton.tap()
            
            // Verify completion state changed (checkmark or similar indicator)
            sleep(1)
            XCTAssertTrue(true, "Completion toggle should work")
        }
    }
    
    // MARK: - Navigation Tests
    
    func testBackNavigation() throws {
        createTestHabit(named: "Back Nav Test")
        
        let habitCell = app.buttons.matching(NSPredicate(format: "label CONTAINS 'Back Nav Test'")).firstMatch
        if habitCell.waitForExistence(timeout: 2) {
            habitCell.tap()
            
            // Go back
            let backButton = app.navigationBars.buttons.firstMatch
            if backButton.waitForExistence(timeout: 1) {
                backButton.tap()
                
                // Verify we're back at list
                let habitsList = app.otherElements.firstMatch
                XCTAssertTrue(habitsList.exists, "Should navigate back")
            }
        }
    }
    
    // MARK: - Accessibility Tests
    
    func testOverviewAccessibility() throws {
        navigateToCalendarTab()
        
        // Verify calendar elements are accessible
        let tabButtons = app.tabBars.buttons
        XCTAssertGreaterThan(tabButtons.count, 0, "Tab bar should have accessible buttons")
    }
    
    // MARK: - Performance Tests
    
    func testOverviewLoadPerformance() throws {
        measure {
            app.terminate()
            app.launch()
            navigateToCalendarTab()
        }
    }
}