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
        app.terminate()
    }

    func testCalendarLayout() throws {
        try createTestHabit(named: "Calendar Layout Test")
        
        let habitCell = app.staticTexts["Calendar Layout Test"]
        XCTAssertTrue(habitCell.exists)
        habitCell.tap()
        
        let yearLabel = app.staticTexts["year_label"]
        XCTAssertTrue(yearLabel.exists)
        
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
        XCTAssertTrue(jan1Day.exists, "January 1st cell not found")
        XCTAssertEqual(jan1Day.value as? String, weekdaySymbols[1], "January 1st, 2024 should be Monday")
        
        let dec31Day = app.staticTexts["day_cell_12_31_2024"]
        XCTAssertTrue(dec31Day.exists, "December 31st cell not found")
        XCTAssertEqual(dec31Day.value as? String, weekdaySymbols[2], "December 31st, 2024 should be Tuesday")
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
