// Your imports
import XCTest

final class HabitPlusUITests: XCTestCase {
    // Properties remain the same
    var app: XCUIApplication!
    
    // MARK: - Setup and Teardown remain the same
    override func setUpWithError() throws {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launchArguments = ["UITesting"]
        app.launch()
        
        XCTAssertTrue(app.navigationBars["Habits"].waitForExistence(timeout: 2))
    }
    
    override func tearDownWithError() throws {
        app.terminate()
    }
    
    // MARK: - Helper Methods
    private func createTestHabit(
        named name: String = "Test Habit",
        multiplePerDay: Bool = false,
        targetCount: Int = 1
    ) throws {
        app.navigationBars["Habits"].buttons["Add Habit"].tap()
        XCTAssertTrue(app.navigationBars["Add Habit"].waitForExistence(timeout: 2))
        
        // Use original text field labels
        let nameField = app.textFields["Habit Name"]
        XCTAssertTrue(nameField.waitForExistence(timeout: 2))
        nameField.tap()
        nameField.typeText(name)
        
        let descField = app.textFields["Description"]
        XCTAssertTrue(descField.waitForExistence(timeout: 2))
        descField.tap()
        descField.typeText("Test Description")
        
        if multiplePerDay {
            app.switches["Multiple times per day"].tap()
            XCTAssertTrue(app.staticTexts["Target per day: 1"].waitForExistence(timeout: 2))
            
            // Increment to desired target
            let stepper = app.steppers.firstMatch
            XCTAssertTrue(stepper.waitForExistence(timeout: 2))
            for _ in 1..<targetCount {
                stepper.buttons["Increment"].tap()
            }
        }
        
        app.navigationBars["Add Habit"].buttons["Save"].tap()
        XCTAssertTrue(app.staticTexts[name].waitForExistence(timeout: 2))
    }
    
    // MARK: - Basic Tests remain the same
    func testTabNavigation() throws {
        app.tabBars.buttons["Calendar"].tap()
        XCTAssertTrue(app.navigationBars["Calendar"].waitForExistence(timeout: 2))
        
        app.tabBars.buttons["Habits"].tap()
        XCTAssertTrue(app.navigationBars["Habits"].waitForExistence(timeout: 2))
    }
    
    func testCreateHabit() throws {
        try createTestHabit(named: "Create Test")
        XCTAssertTrue(app.staticTexts["Create Test"].exists)
    }
    
    func testEditHabit() throws {
        try createTestHabit(named: "Edit Test")
        
        let habitText = app.staticTexts["Edit Test"]
        XCTAssertTrue(habitText.waitForExistence(timeout: 2))
        
        habitText.swipeLeft()
        
        let editButton = app.buttons["Edit"].firstMatch
        XCTAssertTrue(editButton.waitForExistence(timeout: 2))
        editButton.tap()
        
        let nameField = app.textFields["Habit Name"]
        XCTAssertTrue(nameField.waitForExistence(timeout: 2))
        nameField.tap()
        nameField.typeText(" (Edited)")
        
        app.navigationBars["Edit Habit"].buttons["Save"].tap()
        
        XCTAssertTrue(app.staticTexts["Edit Test (Edited)"].exists)
    }
    
    func testDeleteHabit() throws {
        try createTestHabit(named: "Delete Test")
        
        let habitText = app.staticTexts["Delete Test"]
        XCTAssertTrue(habitText.waitForExistence(timeout: 2))
        
        habitText.swipeLeft()
        
        let deleteButton = app.buttons["Delete"].firstMatch
        XCTAssertTrue(deleteButton.waitForExistence(timeout: 2))
        deleteButton.tap()
        
        XCTAssertFalse(app.staticTexts["Delete Test"].exists)
    }
    
    // MARK: - Multiple Per Day Tests
    func testCreateMultiplePerDayHabit() throws {
        try createTestHabit(named: "Multiple Times Test", multiplePerDay: true, targetCount: 3)
        
        // Verify the text directly
        XCTAssertTrue(app.staticTexts["Multiple Times Test"].exists)
        XCTAssertTrue(app.staticTexts["0/3"].exists)
    }
    
    func testMultiplePerDayHabitCompletion() throws {
        // Create a habit with target of 3
        try createTestHabit(named: "Multiple Completion Test", multiplePerDay: true, targetCount: 3)
        
        // Test incrementing using the direct images
        let plusImage = app.buttons["plus.circle"].firstMatch
        XCTAssertTrue(plusImage.waitForExistence(timeout: 2))
        
        plusImage.tap()
        XCTAssertTrue(app.staticTexts["1/3"].exists)
        
        plusImage.tap()
        XCTAssertTrue(app.staticTexts["2/3"].exists)
        
        plusImage.tap()
        XCTAssertTrue(app.staticTexts["3/3"].exists)
        
        // Test decrementing using the direct image
        let minusImage = app.buttons["minus.circle"].firstMatch
        XCTAssertTrue(minusImage.waitForExistence(timeout: 2))
        minusImage.tap()
        
        XCTAssertTrue(app.staticTexts["2/3"].exists)
    }
    
    func testCalendarViewWithMultipleHabits() throws {
        // Create both types of habits
        try createTestHabit(named: "Once Per Day Calendar")
        try createTestHabit(named: "Multiple Per Day Calendar", multiplePerDay: true, targetCount: 3)
        
        // Switch to calendar view
        app.tabBars.buttons["Calendar"].tap()
        XCTAssertTrue(app.navigationBars["Calendar"].waitForExistence(timeout: 2))
        
        // Verify both habits appear
        XCTAssertTrue(app.staticTexts["Once Per Day Calendar"].exists)
        XCTAssertTrue(app.staticTexts["Multiple Per Day Calendar"].exists)
        
        // Tap into multiple per day habit
        app.staticTexts["Multiple Per Day Calendar"].tap()
        XCTAssertTrue(app.staticTexts["0/3"].exists)
    }
}

// End of file. No additional code.
