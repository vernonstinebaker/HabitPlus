import XCTest

final class HabitPlusUITests: XCTestCase {
    var app: XCUIApplication!
    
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
    
    private func createTestHabit(
        named name: String = "Test Habit",
        multiplePerDay: Bool = false,
        targetCount: Int = 1
    ) throws {
        app.navigationBars["Habits"].buttons["Add Habit"].tap()
        XCTAssertTrue(app.navigationBars["Add Habit"].waitForExistence(timeout: 2))
        
        let nameField = app.textFields["Habit Name"]
        XCTAssertTrue(nameField.waitForExistence(timeout: 2))
        nameField.tap()
        nameField.typeText(name)
        
        let descField = app.textFields["Description"]
        XCTAssertTrue(descField.waitForExistence(timeout: 2))
        descField.tap()
        descField.typeText("Test Description")
        
        if multiplePerDay {
            let multiplePerDaySwitch = app.switches["Multiple times per day"]
            XCTAssertTrue(multiplePerDaySwitch.waitForExistence(timeout: 2))
            
            // Ensure the switch is off before toggling
            if multiplePerDaySwitch.value as? String == "0" {
                multiplePerDaySwitch.tap()
            }
            
            XCTAssertTrue(app.staticTexts["Target per day: 1"].waitForExistence(timeout: 2))
            
            let stepper = app.steppers.firstMatch
            XCTAssertTrue(stepper.waitForExistence(timeout: 2))
            
            // Increment to desired target
            for _ in 1..<targetCount {
                stepper.buttons["Increment"].tap()
            }
        }
        
        app.navigationBars["Add Habit"].buttons["Save"].tap()
        XCTAssertTrue(app.staticTexts[name].waitForExistence(timeout: 2))
    }
    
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
    
    func testCreateMultiplePerDayHabit() throws {
        try createTestHabit(named: "Multiple Times Test", multiplePerDay: true, targetCount: 3)
        
        XCTAssertTrue(app.staticTexts["Multiple Times Test"].exists)
        XCTAssertTrue(app.staticTexts["0/3"].exists)
    }
    
    func testMultiplePerDayHabitCompletion() throws {
        try createTestHabit(named: "Multiple Completion Test", multiplePerDay: true, targetCount: 3)
        
        let plusButton = app.buttons["plus.circle"]
        let minusButton = app.buttons["minus.circle"]
        
        XCTAssertTrue(plusButton.waitForExistence(timeout: 2))
        XCTAssertTrue(minusButton.waitForExistence(timeout: 2))
        
        plusButton.tap()
        XCTAssertTrue(app.staticTexts["1/3"].exists)
        
        plusButton.tap()
        XCTAssertTrue(app.staticTexts["2/3"].exists)
        
        plusButton.tap()
        XCTAssertTrue(app.staticTexts["3/3"].exists)
        
        minusButton.tap()
        XCTAssertTrue(app.staticTexts["2/3"].exists)
    }
    
    func testCalendarViewWithMultipleHabits() throws {
        try createTestHabit(named: "Once Per Day Calendar")
        try createTestHabit(named: "Multiple Per Day Calendar", multiplePerDay: true, targetCount: 3)
        
        app.tabBars.buttons["Calendar"].tap()
        XCTAssertTrue(app.navigationBars["Calendar"].waitForExistence(timeout: 2))
        
        XCTAssertTrue(app.staticTexts["Once Per Day Calendar"].exists)
        XCTAssertTrue(app.staticTexts["Multiple Per Day Calendar"].exists)
        
        app.staticTexts["Multiple Per Day Calendar"].tap()
        XCTAssertTrue(app.staticTexts["0/3"].exists)
    }
}
