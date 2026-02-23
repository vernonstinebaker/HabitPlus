import XCTest

@MainActor
final class HabitListViewUITests: XCTestCase {
    var app: XCUIApplication!

    override func setUpWithError() throws {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launchArguments = ["UITesting"]
        app.launch()
        
        XCTAssertTrue(app.navigationBars["Habits"].exists)
    }

    override func tearDownWithError() throws {
        app.terminate()
    }

    func testCompletingSingleHabit() throws {
        try createTestHabit(named: "Single Test")
        
        let button = app.buttons["completion_button_Single Test"]
        XCTAssertTrue(button.exists)
        
        XCTAssertFalse(button.isSelected)
        
        button.tap()
        
        XCTAssertTrue(button.isSelected)
    }
    
    func testRemovingSingleHabitCompletion() throws {
        try createTestHabit(named: "Single Test")
        
        let button = app.buttons["completion_button_Single Test"]
        XCTAssertTrue(button.exists)
        
        button.tap()
        XCTAssertTrue(button.isSelected)
        
        button.tap()
        XCTAssertFalse(button.isSelected)
    }

    func testCreateHabit() throws {
        try createTestHabit(named: "Create Test")
        XCTAssertTrue(app.staticTexts["Create Test"].exists)
    }
    
    func testEditHabit() throws {
        try createTestHabit(named: "Edit Test")
        
        let habitText = app.staticTexts["Edit Test"]
        XCTAssertTrue(habitText.exists)
        
        habitText.swipeLeft()
        
        let editButton = app.buttons["Edit"].firstMatch
        XCTAssertTrue(editButton.exists)
        editButton.tap()
        
        let nameField = app.textFields["Habit Name"]
        XCTAssertTrue(nameField.exists)
        nameField.tap()
        nameField.typeText(" (Edited)")
        
        app.navigationBars["Edit Habit"].buttons["Save"].tap()
        
        XCTAssertTrue(app.staticTexts["Edit Test (Edited)"].exists)
    }
    
    func testDeleteHabit() throws {
        try createTestHabit(named: "Delete Test")
        
        let habitText = app.staticTexts["Delete Test"]
        XCTAssertTrue(habitText.exists)
        
        habitText.swipeLeft()
        
        let deleteButton = app.buttons["Delete"].firstMatch
        XCTAssertTrue(deleteButton.exists)
        deleteButton.tap()
        
        XCTAssertFalse(app.staticTexts["Delete Test"].exists)
    }

    func testMultipleHabitDecrement() throws {
        try createTestHabit(named: "Multiple Test", multiplePerDay: true, targetCount: 3)
        
        let habitRow = app.buttons["habit_cell_Multiple Test"]
        XCTAssertTrue(habitRow.exists)
        
        let plusButton = app.buttons["plus.circle"]
        XCTAssertTrue(plusButton.exists)
        
        let minusButton = app.buttons["minus.circle"]
        XCTAssertTrue(minusButton.exists)
        
        // Minus button should be disabled at 0
        XCTAssertFalse(minusButton.isEnabled)
        
        // Increment to 1
        plusButton.tap()
        XCTAssertTrue(app.staticTexts["1/3"].exists)
        
        // Minus button should now be enabled
        XCTAssertTrue(minusButton.isEnabled)
        
        // Decrement back to 0
        minusButton.tap()
        XCTAssertTrue(app.staticTexts["0/3"].exists)
        
        // Minus button should be disabled again
        XCTAssertFalse(minusButton.isEnabled)
    }
    
    func testMultipleHabitCompletion() throws {
        try createTestHabit(named: "Multiple Test", multiplePerDay: true, targetCount: 3)
        
        let habitRow = app.buttons["habit_cell_Multiple Test"]
        XCTAssertTrue(habitRow.exists)
        
        XCTAssertTrue(app.staticTexts["0/3"].exists)
        
        let plusButton = app.buttons["plus.circle"]
        XCTAssertTrue(plusButton.exists)
        
        plusButton.tap()
        XCTAssertTrue(app.staticTexts["1/3"].exists)
        
        plusButton.tap()
        XCTAssertTrue(app.staticTexts["2/3"].exists)
        
        plusButton.tap()
        XCTAssertTrue(app.staticTexts["3/3"].exists)
        
        XCTAssertFalse(plusButton.isEnabled)
    }

    private func createTestHabit(
        named name: String = "Test Habit",
        multiplePerDay: Bool = false,
        targetCount: Int = 1,
        allowNotes: Bool = false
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
        
        if multiplePerDay {
            let multipleTimesSwitch = app.switches["Multiple times per day"]
            XCTAssertTrue(multipleTimesSwitch.exists, "The 'Multiple times per day' switch was not found.")
            
            let coordinate = multipleTimesSwitch.coordinate(withNormalizedOffset: CGVector(dx: 0.9, dy: 0.5))
            coordinate.tap()
            
            let stepperText = app.staticTexts["Target per day: 1"]
            XCTAssertTrue(stepperText.exists, "The toggle was tapped, but the target stepper did not appear.")
            
            let stepper = app.steppers.firstMatch
            XCTAssertTrue(stepper.exists)
            
            for _ in 1..<targetCount {
                stepper.buttons["Increment"].tap()
            }
        }
        
        if allowNotes {
            let allowNotesSwitch = app.switches["Allow Notes"]
            XCTAssertTrue(allowNotesSwitch.exists)
            allowNotesSwitch.tap()
        }
        
        app.navigationBars["Add Habit"].buttons["Save"].tap()
        XCTAssertTrue(app.staticTexts[name].exists)
    }
}
