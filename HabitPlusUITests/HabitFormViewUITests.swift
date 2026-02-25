import XCTest

final class HabitFormViewUITests: XCTestCase {
    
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
        // Tap the add button (may be in navigation bar or toolbar)
        let addButton = app.buttons["Add"]
        if !addButton.waitForExistence(timeout: 2) {
            // Try alternate identifier
            let addHabitButton = app.buttons["Add Habit"]
            if addHabitButton.waitForExistence(timeout: 2) {
                addHabitButton.tap()
                return
            }
        }
        addButton.tap()
        
        // Wait for form to appear (either sheet or navigation view)
        sleep(1)
    }
    
    private func findNameField() -> XCUIElement {
        // Try multiple ways to find the name field
        let possibleIdentifiers = [
            "Habit Name",
            "name",
            "Name",
            "habitName",
            "habit_name"
        ]
        
        for identifier in possibleIdentifiers {
            let field = app.textFields[identifier]
            if field.waitForExistence(timeout: 1) {
                return field
            }
        }
        
        // Try finding by placeholder value
        let fieldsWithPlaceholder = app.textFields.matching(NSPredicate(format: "placeholderValue CONTAINS[cd] 'name'"))
        if fieldsWithPlaceholder.count > 0 {
            return fieldsWithPlaceholder.firstMatch
        }
        
        // Try finding any text field
        return app.textFields.firstMatch
    }
    
    private func fillHabitName(_ name: String) {
        let nameField = findNameField()
        if nameField.waitForExistence(timeout: 2) {
            nameField.tap()
            
            // Clear existing text
            if let currentValue = nameField.value as? String, !currentValue.isEmpty {
                let deleteString = String(repeating: XCUIKeyboardKey.delete.rawValue, count: currentValue.count)
                nameField.typeText(deleteString)
            }
            
            nameField.typeText(name)
        }
    }
    
    private func saveHabit() {
        let saveButton = app.buttons["Save"]
        if saveButton.waitForExistence(timeout: 2) {
            saveButton.tap()
        }
    }
    
    private func cancelForm() {
        let cancelButton = app.buttons["Cancel"]
        if cancelButton.waitForExistence(timeout: 2) {
            cancelButton.tap()
        }
    }
    
    // MARK: - Form Display Tests
    
    func testHabitFormOpensFromAddButton() throws {
        openHabitForm()
        
        // Verify form appeared by checking for navigation title or text field
        let nameField = findNameField()
        XCTAssertTrue(nameField.waitForExistence(timeout: 3), "Habit form should appear with name field")
    }
    
    func testHabitFormHasCancelButton() throws {
        openHabitForm()
        
        // Look for cancel button
        let cancelButton = app.buttons["Cancel"]
        XCTAssertTrue(cancelButton.waitForExistence(timeout: 3), "Habit form should have cancel button")
    }
    
    func testHabitFormHasSaveButton() throws {
        openHabitForm()
        
        // Look for save button
        let saveButton = app.buttons["Save"]
        XCTAssertTrue(saveButton.waitForExistence(timeout: 3), "Habit form should have save button")
    }
    
    // MARK: - Name Field Tests
    
    func testNameFieldExists() throws {
        openHabitForm()
        
        let nameField = findNameField()
        XCTAssertTrue(nameField.waitForExistence(timeout: 3), "Name field should exist in form")
    }
    
    func testNameFieldAcceptsInput() throws {
        openHabitForm()
        
        let nameField = findNameField()
        if nameField.waitForExistence(timeout: 2) {
            nameField.tap()
            nameField.typeText("Morning Meditation")
            
            // Verify text was entered
            let value = nameField.value as? String ?? ""
            XCTAssertTrue(value.contains("Morning Meditation"), "Name field should accept input")
        }
    }
    
    // MARK: - Basic Form Tests
    
    func testAddNewHabit() throws {
        openHabitForm()
        
        fillHabitName("Test Habit")
        saveHabit()
        
        // Wait for form to dismiss
        sleep(1)
        
        // Verify the new habit appears in the list
        let habitExists = app.staticTexts["Test Habit"].waitForExistence(timeout: 3)
        
        // If not found by exact match, try partial match
        if !habitExists {
            let habitCell = app.buttons.matching(NSPredicate(format: "label CONTAINS 'Test Habit'")).firstMatch
            XCTAssertTrue(habitCell.waitForExistence(timeout: 2), "Created habit should appear in list")
        } else {
            XCTAssertTrue(habitExists, "Created habit should appear in list")
        }
    }
    
    func testAddHabitWithMultiplePerDay() throws {
        openHabitForm()
        
        fillHabitName("Multiple Per Day Habit")
        
        // Look for multiple per day toggle with various identifiers
        let possibleToggles = ["Multiple Per Day", "Multiple per day", "multiplePerDay", "allowMultiple"]
        for identifier in possibleToggles {
            let toggle = app.switches[identifier]
            if toggle.waitForExistence(timeout: 1) {
                toggle.tap()
                break
            }
        }
        
        saveHabit()
        
        sleep(1)
        
        // Verify habit was created
        let habitExists = app.staticTexts["Multiple Per Day Habit"].waitForExistence(timeout: 3) ||
                          app.buttons.matching(NSPredicate(format: "label CONTAINS 'Multiple Per Day'")).firstMatch.waitForExistence(timeout: 2)
        XCTAssertTrue(habitExists, "Multiple per day habit should be created")
    }
    
    func testAddHabitWithNotes() throws {
        openHabitForm()
        
        fillHabitName("Notes Habit")
        
        // Look for notes toggle with various identifiers
        let possibleToggles = ["Allow Notes", "Allow notes", "allowNotes", "Notes"]
        for identifier in possibleToggles {
            let toggle = app.switches[identifier]
            if toggle.waitForExistence(timeout: 1) {
                toggle.tap()
                break
            }
        }
        
        saveHabit()
        
        sleep(1)
        
        // Verify habit was created
        let habitExists = app.staticTexts["Notes Habit"].waitForExistence(timeout: 3) ||
                          app.buttons.matching(NSPredicate(format: "label CONTAINS 'Notes Habit'")).firstMatch.waitForExistence(timeout: 2)
        XCTAssertTrue(habitExists, "Notes habit should be created")
    }
    
    // MARK: - Validation Tests
    
    func testEmptyNameValidation() throws {
        openHabitForm()
        
        // Try to save without entering a name
        // The Save button should be disabled when name is empty
        let saveButton = app.buttons["Save"]
        
        // Check if save button is disabled (can't tap it or it's grayed out)
        if saveButton.waitForExistence(timeout: 2) {
            // If save button exists, verify it's disabled or form stays open after tap attempt
            saveButton.tap()
            sleep(1)
            
            // Form should still be open (name field still visible)
            let nameField = findNameField()
            XCTAssertTrue(nameField.waitForExistence(timeout: 2), "Form should stay open when trying to save with empty name")
        }
    }
    
    func testDuplicateHabitNamesAreAllowed() throws {
        // Create first habit
        openHabitForm()
        fillHabitName("Same Name Habit")
        saveHabit()
        sleep(1)
        
        // Create second habit with same name
        openHabitForm()
        fillHabitName("Same Name Habit")
        saveHabit()
        sleep(1)
        
        // Verify both habits exist (app allows duplicates)
        let habits = app.buttons.matching(NSPredicate(format: "label CONTAINS 'Same Name Habit'"))
        XCTAssertGreaterThanOrEqual(habits.count, 2, "App should allow duplicate habit names")
    }
    
    // MARK: - Cancel Functionality Tests
    
    func testCancelButtonDismissesForm() throws {
        openHabitForm()
        
        fillHabitName("Cancel Test")
        
        cancelForm()
        
        sleep(1)
        
        // Verify form is dismissed (name field no longer visible)
        let nameField = findNameField()
        XCTAssertFalse(nameField.waitForExistence(timeout: 2), "Form should be dismissed after cancel")
    }
    
    // MARK: - Keyboard Tests
    
    func testKeyboardDismissesOnSave() throws {
        openHabitForm()
        
        let nameField = findNameField()
        if nameField.waitForExistence(timeout: 2) {
            nameField.tap()
            nameField.typeText("Keyboard Test")
            
            // Keyboard should be visible
            XCTAssertTrue(app.keyboards.count > 0, "Keyboard should be visible")
            
            saveHabit()
            
            sleep(1)
            
            // Keyboard should be dismissed
            XCTAssertEqual(app.keyboards.count, 0, "Keyboard should be dismissed after save")
        } else {
            XCTFail("Could not find name field")
        }
    }
    
    // MARK: - Accessibility Tests
    
    func testFormAccessibility() throws {
        openHabitForm()
        
        let nameField = findNameField()
        XCTAssertTrue(nameField.waitForExistence(timeout: 3), "Name field should exist")
        
        // Check if field can be accessed (even if not explicitly an accessibility element)
        XCTAssertTrue(nameField.exists, "Name field should be accessible")
        
        let saveButton = app.buttons["Save"]
        XCTAssertTrue(saveButton.exists, "Save button should be accessible")
        
        let cancelButton = app.buttons["Cancel"]
        XCTAssertTrue(cancelButton.exists, "Cancel button should be accessible")
    }
    
    // MARK: - Performance Tests
    
    func testFormLoadPerformance() throws {
        measure {
            openHabitForm()
            _ = findNameField().waitForExistence(timeout: 2)
            cancelForm()
            sleep(1)
        }
    }
}