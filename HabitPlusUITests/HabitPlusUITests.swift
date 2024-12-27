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
    
    private func createTestHabit(named name: String = "Test Habit") throws {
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

// Todo: figure out how to make the complete indicator work properly for testing
    
//    func testHabitCompletion() throws {
//        try createTestHabit(named: "Completion Test")
//        
//        let completionButton = app.buttons["toggle-completion"].firstMatch
//        XCTAssertTrue(completionButton.waitForExistence(timeout: 2))
//        
//        XCTAssertEqual(completionButton.label, "Mark as completed")
//        XCTAssertEqual(completionButton.value as? String, "Not completed")
//        
//        completionButton.tap()
//        
//        let completedExpectation = XCTNSPredicateExpectation(
//            predicate: NSPredicate(format: "label == 'Mark as not completed' AND value == 'Completed'"),
//            object: completionButton
//        )
//        XCTAssertEqual(
//            XCTWaiter().wait(for: [completedExpectation], timeout: 2.0),
//            .completed,
//            "Button did not update to completed state"
//        )
//    }
    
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
    
    func testCalendarInteraction() throws {
        app.tabBars.buttons["Calendar"].tap()
        XCTAssertTrue(app.navigationBars["Calendar"].waitForExistence(timeout: 2))
        
        let screenshot = app.screenshot()
        let attachment = XCTAttachment(screenshot: screenshot)
        attachment.lifetime = .keepAlways
        add(attachment)
    }
}
