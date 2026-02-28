import XCTest

@MainActor
final class HabitDuplicateNameUITests: XCTestCase {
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
    
    // MARK: - Duplicate Name Tests
    
    func testDuplicateNameShowsError() throws {
        // Given - Create first habit
        createTestHabit(name: "Unique Habit")
        
        // When - Try to create habit with same name
        tapAddHabit()
        enterHabitName("Unique Habit")
        
        // Then - Error should be visible
        let errorText = app.staticTexts["A habit with this name already exists"]
        XCTAssertTrue(errorText.waitForExistence(timeout: 2), "Should show duplicate name error")
    }
    
    func testDuplicateNameDisablesSaveButton() throws {
        // Given - Create first habit
        createTestHabit(name: "My Habit")
        
        // When - Try to create duplicate
        tapAddHabit()
        enterHabitName("My Habit")
        
        // Then - Save button should be disabled
        let saveButton = app.buttons["Save"]
        XCTAssertFalse(saveButton.isEnabled, "Save button should be disabled for duplicate name")
    }
    
    func testDifferentNameAllowsSave() throws {
        // Given - Create first habit
        createTestHabit(name: "First Habit")
        
        // When - Create habit with different name
        tapAddHabit()
        enterHabitName("Second Habit")
        
        // Then - Save button should be enabled
        let saveButton = app.buttons["Save"]
        XCTAssertTrue(saveButton.waitForExistence(timeout: 2))
        XCTAssertTrue(saveButton.isEnabled, "Save button should be enabled for unique name")
    }
    
    func testCaseInsensitiveDuplicateDetection() throws {
        // Given - Create habit with lowercase
        createTestHabit(name: "exercise")
        
        // When - Try to create with uppercase
        tapAddHabit()
        enterHabitName("EXERCISE")
        
        // Then - Should detect as duplicate
        let errorText = app.staticTexts["A habit with this name already exists"]
        XCTAssertTrue(errorText.waitForExistence(timeout: 2), "Should detect case-insensitive duplicate")
    }
    
    func testEditingHabitAllowsSameName() throws {
        // Given - Create and edit a habit
        createTestHabit(name: "Edit Test")

        // When - Edit the habit (should allow same name for itself)
        let formattedName = "Edit_Test"
        XCTAssertTrue(app.buttons["habit_cell_\(formattedName)"].waitForExistence(timeout: 5))

        // Swipe the table CELL (NavigationLink row) to reveal swipe actions
        let cell = app.cells.containing(.button, identifier: "habit_cell_\(formattedName)").element
        XCTAssertTrue(cell.waitForExistence(timeout: 3))
        cell.swipeLeft()

        let editButton = app.buttons["edit_button_\(formattedName)"]
        XCTAssertTrue(editButton.waitForExistence(timeout: 5), "Edit button should appear after swipe")
        editButton.tap()

        // Clear and re-enter same name
        let nameField = app.textFields["habit_name_field"]
        XCTAssertTrue(nameField.waitForExistence(timeout: 3))
        nameField.tap()
        nameField.clearText()
        nameField.typeText("Edit Test")

        // Then - Save should still be enabled (editing same habit)
        let saveButton = app.buttons["save_habit_button"]
        XCTAssertTrue(saveButton.waitForExistence(timeout: 2))
        XCTAssertTrue(saveButton.isEnabled, "Save should be enabled when editing with same name")
    }
    
    // MARK: - Helper Methods
    
    private func createTestHabit(name: String) {
        tapAddHabit()
        enterHabitName(name)
        tapSave()
        
        // Verify created
        let formattedName = name.replacingOccurrences(of: " ", with: "_")
        let habitCell = app.buttons["habit_cell_\(formattedName)"]
        XCTAssertTrue(habitCell.waitForExistence(timeout: 3))
    }
    
    private func tapAddHabit() {
        let addButton = app.buttons["add_habit_button"]
        XCTAssertTrue(addButton.waitForExistence(timeout: 2))
        addButton.tap()
    }
    
    private func enterHabitName(_ name: String) {
        let nameField = app.textFields["habit_name_field"]
        XCTAssertTrue(nameField.waitForExistence(timeout: 2))
        nameField.tap()
        nameField.typeText(name + "\n")
    }
    
    private func tapSave() {
        let saveButton = app.buttons["save_habit_button"]
        XCTAssertTrue(saveButton.waitForExistence(timeout: 2))
        saveButton.tap()
    }
}

// MARK: - XCUIElement Extensions

extension XCUIElement {
    func clearText() {
        guard let stringValue = self.value as? String else { return }
        
        let deleteString = String(repeating: XCUIKeyboardKey.delete.rawValue, count: stringValue.count)
        self.typeText(deleteString)
    }
}
