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
    
    func testCompletingSingleHabit() throws {
        try createTestHabit(named: "Single Test")
        
        let button = app.buttons["completion_button_Single Test"]
        XCTAssertTrue(button.waitForExistence(timeout: 2))
        
        XCTAssertFalse(button.isSelected)
        
        button.tap()
        
        XCTAssertTrue(button.isSelected)
    }
    
    func testRemovingSingleHabitCompletion() throws {
        try createTestHabit(named: "Single Test")
        
        let button = app.buttons["completion_button_Single Test"]
        XCTAssertTrue(button.waitForExistence(timeout: 2))
        
        button.tap()
        XCTAssertTrue(button.isSelected)
        
        button.tap()
        XCTAssertFalse(button.isSelected)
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
    
    func testMultipleHabitDecrement() throws {
        try createTestHabit(named: "Multiple Test", multiplePerDay: true, targetCount: 3)
        
        let habitRow = app.buttons["habit_cell_Multiple Test"]
        XCTAssertTrue(habitRow.waitForExistence(timeout: 2))
        
        let plusButton = app.buttons["plus.circle"]
        XCTAssertTrue(plusButton.exists)
        
        let minusButton = app.buttons["minus.circle"]
        XCTAssertTrue(minusButton.exists)
        
        // Minus button should be disabled at 0
        XCTAssertFalse(minusButton.isEnabled)
        
        // Increment to 1
        plusButton.tap()
        XCTAssertTrue(app.staticTexts["1/3"].waitForExistence(timeout: 2))
        
        // Minus button should now be enabled
        XCTAssertTrue(minusButton.isEnabled)
        
        // Decrement back to 0
        minusButton.tap()
        XCTAssertTrue(app.staticTexts["0/3"].waitForExistence(timeout: 2))
        
        // Minus button should be disabled again
        XCTAssertFalse(minusButton.isEnabled)
    }
    
    func testMultipleHabitCompletion() throws {
        try createTestHabit(named: "Multiple Test", multiplePerDay: true, targetCount: 3)
        
        let habitRow = app.buttons["habit_cell_Multiple Test"]
        XCTAssertTrue(habitRow.waitForExistence(timeout: 2))
        
        // The text "0/3" is a static text element, not a button.
        XCTAssertTrue(app.staticTexts["0/3"].exists)
        
        // The button to tap is the plus button.
        let plusButton = app.buttons["plus.circle"]
        XCTAssertTrue(plusButton.exists)
        
        plusButton.tap()
        XCTAssertTrue(app.staticTexts["1/3"].waitForExistence(timeout: 2))
        
        plusButton.tap()
        XCTAssertTrue(app.staticTexts["2/3"].waitForExistence(timeout: 2))
        
        plusButton.tap()
        XCTAssertTrue(app.staticTexts["3/3"].waitForExistence(timeout: 2))
        
        // Verify that the count wraps around to 0 after reaching the target.
        plusButton.tap()
        XCTAssertTrue(app.staticTexts["0/3"].waitForExistence(timeout: 2))
    }
    
    func testCalendarViewWithMultipleHabits() throws {
        try createTestHabit(named: "Once Per Day Calendar")
        try createTestHabit(named: "Multiple Per Day Calendar", multiplePerDay: true, targetCount: 3)
        
        app.tabBars.buttons["Calendar"].tap()
        XCTAssertTrue(app.navigationBars["Calendar"].waitForExistence(timeout: 2))
        
        XCTAssertTrue(app.staticTexts["Once Per Day Calendar"].exists)
        XCTAssertTrue(app.staticTexts["Multiple Per Day Calendar"].exists)
        
        app.staticTexts["Multiple Per Day Calendar"].tap()
        
        // After tapping, we should be on the detail view.
        // The navigation bar should now be titled with the habit's name.
        XCTAssertTrue(app.navigationBars["Multiple Per Day Calendar"].waitForExistence(timeout: 2))
    }
    
    func testCalendarMonthNavigation() throws {
        app.tabBars.buttons["Calendar"].tap()
        XCTAssertTrue(app.navigationBars["Calendar"].waitForExistence(timeout: 2))
        
        let currentMonth = Date().formatted(.dateTime.year().month(.wide))
        XCTAssertTrue(app.staticTexts[currentMonth].exists)
        
        app.buttons["chevron.left"].tap()
        let previousMonth = Calendar.current.date(byAdding: .month, value: -1, to: Date())!
        let previousMonthText = previousMonth.formatted(.dateTime.year().month(.wide))
        XCTAssertTrue(app.staticTexts[previousMonthText].exists)
        
        app.buttons["chevron.right"].tap()
        XCTAssertTrue(app.staticTexts[currentMonth].exists)
        
        XCTAssertTrue(app.buttons["chevron.right"].isEnabled == false)
    }
    
    func testCalendarLongPressCreatesHabit() throws {
        app.tabBars.buttons["Calendar"].tap()
        XCTAssertTrue(app.navigationBars["Calendar"].waitForExistence(timeout: 2))
        
        let today = Calendar.current.component(.day, from: Date())
        let todayCell = app.staticTexts[String(today)].firstMatch
        XCTAssertTrue(todayCell.waitForExistence(timeout: 2))
        
        todayCell.press(forDuration: 1.0)
        
        XCTAssertTrue(app.navigationBars["Add Habit"].waitForExistence(timeout: 2))
    }
    
    func testCalendarDateSelection() throws {
        try createTestHabit(named: "Calendar Selection Test")
        
        app.tabBars.buttons["Calendar"].tap()
        XCTAssertTrue(app.navigationBars["Calendar"].waitForExistence(timeout: 2))
        
        let today = Calendar.current.component(.day, from: Date())
        let todayCell = app.staticTexts[String(today)].firstMatch
        XCTAssertTrue(todayCell.waitForExistence(timeout: 2))
        
        todayCell.tap()
        
        XCTAssertTrue(app.staticTexts["Calendar Selection Test"].exists)
    }
    
    func testCalendarFutureDatesDisabled() throws {
        app.tabBars.buttons["Calendar"].tap()
        XCTAssertTrue(app.navigationBars["Calendar"].waitForExistence(timeout: 2))
        
        let lastDay = Calendar.current.range(of: .day, in: .month, for: Date())!.upperBound - 1
        let lastDayCell = app.staticTexts[String(lastDay)].firstMatch
        XCTAssertTrue(lastDayCell.waitForExistence(timeout: 2))
        
        if Calendar.current.date(byAdding: .day, value: lastDay - Calendar.current.component(.day, from: Date()), to: Date())! > Date() {
            XCTAssertFalse(lastDayCell.isEnabled)
        }
    }
    
    func testCalendarLayout() throws {
        try createTestHabit(named: "Calendar Layout Test")
        
        let habitCell = app.staticTexts["Calendar Layout Test"]
        XCTAssertTrue(habitCell.waitForExistence(timeout: 2))
        habitCell.tap()
        
        let yearLabel = app.staticTexts["year_label"]
        XCTAssertTrue(yearLabel.waitForExistence(timeout: 2))
        
        while yearLabel.label != "2024" {
            if Int(yearLabel.label) ?? 0 > 2024 {
                app.buttons["previous_year_button"].tap()
            } else {
                app.buttons["next_year_button"].tap()
            }
        }
        
        XCTAssertEqual(yearLabel.label, "2024")
        
        let weekdaySymbols = Calendar.current.veryShortWeekdaySymbols
        
        let jan1Day = app.staticTexts["day_cell_1_1_2024"]
        XCTAssertTrue(jan1Day.waitForExistence(timeout: 2), "January 1st cell not found")
        XCTAssertEqual(jan1Day.value as? String, weekdaySymbols[1], "January 1st, 2024 should be Monday")
        
        let dec31Day = app.staticTexts["day_cell_12_31_2024"]
        XCTAssertTrue(dec31Day.waitForExistence(timeout: 2), "December 31st cell not found")
        XCTAssertEqual(dec31Day.value as? String, weekdaySymbols[2], "December 31st, 2024 should be Tuesday")
    }
    
    private func createTestHabit(
        named name: String = "Test Habit",
        multiplePerDay: Bool = false,
        targetCount: Int = 1,
        allowNotes: Bool = false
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
            // Find the switch element directly.
            let multipleTimesSwitch = app.switches["Multiple times per day"]
            XCTAssertTrue(multipleTimesSwitch.waitForExistence(timeout: 5), "The 'Multiple times per day' switch was not found.")
            
            // Tap a specific coordinate within the switch's frame to ensure the interaction.
            let coordinate = multipleTimesSwitch.coordinate(withNormalizedOffset: CGVector(dx: 0.9, dy: 0.5))
            coordinate.tap()
            
            // Verify that the toggle worked by checking for the appearance of the stepper.
            let stepperText = app.staticTexts["Target per day: 1"]
            XCTAssertTrue(stepperText.waitForExistence(timeout: 2), "The toggle was tapped, but the target stepper did not appear.")
            
            let stepper = app.steppers.firstMatch
            XCTAssertTrue(stepper.waitForExistence(timeout: 2))
            
            for _ in 1..<targetCount {
                stepper.buttons["Increment"].tap()
            }
        }
        
        if allowNotes {
            let allowNotesSwitch = app.switches["Allow Notes"]
            XCTAssertTrue(allowNotesSwitch.waitForExistence(timeout: 2))
            allowNotesSwitch.tap()
        }
        
        app.navigationBars["Add Habit"].buttons["Save"].tap()
        XCTAssertTrue(app.staticTexts[name].waitForExistence(timeout: 2))
    }
}
