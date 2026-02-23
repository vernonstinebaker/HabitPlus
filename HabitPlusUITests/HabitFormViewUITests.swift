import XCTest
@testable import HabitPlus

@MainActor
final class HabitFormViewUITests: XCTestCase {

    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    func testAddNewHabit() throws {
        let app = XCUIApplication()
        app.launch()

        // Navigate to the HabitFormView
        app.buttons["Add Habit"].tap()

        // Fill out the form
        let nameTextField = app.textFields["Habit Name"]
        XCTAssertTrue(nameTextField.exists)
        nameTextField.tap()
        nameTextField.typeText("Test Habit")

        let descriptionTextField = app.textFields["Description"]
        descriptionTextField.tap()
        descriptionTextField.typeText("This is a test description.")

        // Ensure "Multiple times per day" is off
        let multipleTimesSwitch = app.switches["multiple_times_toggle"]
        if multipleTimesSwitch.value as? String == "1" {
            multipleTimesSwitch.tap()
        }

        // Toggle notes
        app.switches["Allow Notes"].tap()

        // Save the habit
        app.buttons["Save"].tap()

        // Verify the new habit appears in the list
        XCTAssertTrue(app.staticTexts["Test Habit"].exists)
    }
}
