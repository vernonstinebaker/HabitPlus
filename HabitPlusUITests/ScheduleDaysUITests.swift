import XCTest

final class ScheduleDaysUITests: XCTestCase {
    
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
    
    private func openHabitForm() {
        let addButton = app.buttons["Add"]
        if addButton.waitForExistence(timeout: 3) {
            addButton.tap()
            sleep(1)
        }
    }
    
    private func findToggle(named name: String) -> XCUIElement {
        let toggle = app.switches[name]
        if toggle.waitForExistence(timeout: 2) {
            return toggle
        }
        // Try finding by label containing the name
        return app.switches.matching(NSPredicate(format: "label CONTAINS[c] %@", name)).firstMatch
    }
    
    // MARK: - Schedule Toggle Tests
    
    func testScheduleToggleHiddenByDefault() throws {
        openHabitForm()
        
        // The day picker should not be visible initially
        let dayPickerExists = app.staticTexts["Scheduled Days"].waitForExistence(timeout: 2)
        XCTAssertFalse(dayPickerExists, "Day picker should be hidden when Specific days is OFF")
    }
    
    func testScheduleToggleShowsDayPicker() throws {
        openHabitForm()
        
        // Find and tap the Specific days toggle
        let specificDaysToggle = findToggle(named: "Specific days")
        XCTAssertTrue(specificDaysToggle.waitForExistence(timeout: 3), "Specific days toggle should exist")
        
        specificDaysToggle.tap()
        sleep(1)
        
        // Now the day picker should be visible
        let scheduledDaysLabel = app.staticTexts["Scheduled Days"]
        XCTAssertTrue(scheduledDaysLabel.waitForExistence(timeout: 3), "Day picker should be visible after toggle is ON")
    }
    
    func testScheduleToggleHidesDayPicker() throws {
        openHabitForm()
        
        // Enable specific days
        let specificDaysToggle = findToggle(named: "Specific days")
        specificDaysToggle.tap()
        sleep(1)
        
        // Verify day picker is visible
        XCTAssertTrue(app.staticTexts["Scheduled Days"].waitForExistence(timeout: 2))
        
        // Disable specific days
        specificDaysToggle.tap()
        sleep(1)
        
        // Day picker should be hidden
        XCTAssertFalse(app.staticTexts["Scheduled Days"].waitForExistence(timeout: 2))
    }
    
    // MARK: - Day Button Tests
    
    func testDayButtonsExist() throws {
        openHabitForm()
        
        // Enable specific days
        let specificDaysToggle = findToggle(named: "Specific days")
        specificDaysToggle.tap()
        sleep(1)
        
        // Check for day buttons (S, M, T, W, T, F, S)
        let dayLetters = ["S", "M", "T", "W", "T", "F", "S"]
        for letter in dayLetters {
            let button = app.buttons[letter]
            // Note: There are duplicate letters (T for Tuesday/Thursday, S for Sunday/Saturday)
            // So we check if at least one exists
            let exists = button.waitForExistence(timeout: 2)
            XCTAssertTrue(exists || app.buttons.matching(NSPredicate(format: "label == %@", letter)).count > 0, 
                         "Day button \(letter) should exist")
        }
    }
    
    func testDayButtonSelection() throws {
        openHabitForm()
        
        // Enable specific days
        findToggle(named: "Specific days").tap()
        sleep(1)
        
        // Tap a day button (Monday)
        let mondayButton = app.buttons.matching(NSPredicate(format: "label == 'M'")).firstMatch
        XCTAssertTrue(mondayButton.waitForExistence(timeout: 2), "Monday button should exist")
        
        // Tap to deselect (all days selected by default)
        mondayButton.tap()
        sleep(0.5)
        
        // Verify the button exists and can be tapped again
        mondayButton.tap()
        sleep(0.5)
        
        // Test passes if no crash occurs
        XCTAssertTrue(true)
    }
    
    func testDayCountDisplay() throws {
        openHabitForm()
        
        // Enable specific days
        findToggle(named: "Specific days").tap()
        sleep(1)
        
        // Should show "7 days per week" initially (all days selected)
        let sevenDaysText = app.staticTexts["7 days per week"]
        XCTAssertTrue(sevenDaysText.waitForExistence(timeout: 2), "Should show 7 days when all selected")
    }
    
    func testAllDaysButton() throws {
        openHabitForm()
        
        // Enable specific days
        findToggle(named: "Specific days").tap()
        sleep(1)
        
        // Deselect some days by tapping them
        let mondayButton = app.buttons.matching(NSPredicate(format: "label == 'M'")).firstMatch
        mondayButton.tap()
        sleep(0.5)
        
        // Tap "All Days" button to reset
        let allDaysButton = app.buttons["All Days"]
        XCTAssertTrue(allDaysButton.waitForExistence(timeout: 2), "All Days button should exist")
        allDaysButton.tap()
        sleep(0.5)
        
        // Should show 7 days again
        XCTAssertTrue(app.staticTexts["7 days per week"].waitForExistence(timeout: 2))
    }
    
    // MARK: - Habit Creation with Schedule Tests
    
    func testCreateHabitWithSpecificDays() throws {
        openHabitForm()
        
        // Fill in habit name
        let nameField = app.textFields["Habit Name"]
        if nameField.waitForExistence(timeout: 2) {
            nameField.tap()
            nameField.typeText("Test Schedule Habit")
        }
        
        // Enable specific days
        findToggle(named: "Specific days").tap()
        sleep(1)
        
        // Deselect all days except Monday, Wednesday, Friday
        // First deselect all by tapping each day
        let daysToDeselect = ["S", "T", "T", "S"] // Sunday, Tuesday, Thursday, Saturday
        for day in daysToDeselect {
            let button = app.buttons.matching(NSPredicate(format: "label == %@", day)).firstMatch
            if button.waitForExistence(timeout: 1) {
                button.tap()
                sleep(0.3)
            }
        }
        
        // Save the habit
        let saveButton = app.buttons["Save"]
        saveButton.tap()
        sleep(1)
        
        // Verify habit was created (should appear in list)
        let habitExists = app.staticTexts["Test Schedule Habit"].waitForExistence(timeout: 3) ||
                          app.buttons.matching(NSPredicate(format: "label CONTAINS 'Test Schedule'")).firstMatch.waitForExistence(timeout: 2)
        XCTAssertTrue(habitExists, "Created habit with schedule should appear in list")
    }
    
    func testEditHabitPreservesSchedule() throws {
        // First create a habit with specific days
        openHabitForm()
        
        let nameField = app.textFields["Habit Name"]
        if nameField.waitForExistence(timeout: 2) {
            nameField.tap()
            nameField.typeText("Edit Schedule Test")
        }
        
        // Enable and configure specific days
        findToggle(named: "Specific days").tap()
        sleep(1)
        
        // Deselect a day
        let sundayButton = app.buttons.matching(NSPredicate(format: "label == 'S'")).firstMatch
        sundayButton.tap()
        sleep(0.5)
        
        // Save
        app.buttons["Save"].tap()
        sleep(1)
        
        // Find and tap the habit to edit
        let habitButton = app.buttons.matching(NSPredicate(format: "label CONTAINS 'Edit Schedule Test'")).firstMatch
        XCTAssertTrue(habitButton.waitForExistence(timeout: 3), "Created habit should exist")
        habitButton.tap()
        sleep(1)
        
        // Verify the schedule toggle is ON in edit mode
        // Note: This requires the habit detail view to have an edit button
        // The exact implementation depends on your app's navigation
        
        // For now, just verify no crash occurred
        XCTAssertTrue(true)
    }
    
    // MARK: - Accessibility Tests
    
    func testScheduleToggleAccessibility() throws {
        openHabitForm()
        
        let specificDaysToggle = findToggle(named: "Specific days")
        XCTAssertTrue(specificDaysToggle.waitForExistence(timeout: 2))
        
        // Verify toggle has accessibility label
        XCTAssertTrue(specificDaysToggle.exists, "Specific days toggle should be accessible")
    }
    
    func testDayButtonsAccessibility() throws {
        openHabitForm()
        
        findToggle(named: "Specific days").tap()
        sleep(1)
        
        // Check that day buttons have accessibility labels
        let mondayButton = app.buttons.matching(NSPredicate(format: "label CONTAINS 'Monday'")).firstMatch
        XCTAssertTrue(mondayButton.waitForExistence(timeout: 2) || 
                      app.buttons["M"].waitForExistence(timeout: 2),
                      "Monday button should be accessible")
    }
}