import XCTest

final class NotificationUITests: XCTestCase {

    var app: XCUIApplication!

    override func setUpWithError() throws {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launchArguments = ["UITesting"]
        app.launch()
    }

    override func tearDownWithError() throws {
        app.terminate()
        app = nil
    }

    // MARK: - Reminder Toggle Tests

    func testReminderToggleExistsInForm() throws {
        app.buttons["add_habit_button"].tap()
        let toggle = app.switches.matching(NSPredicate(format: "label CONTAINS[c] 'Enable daily reminder'")).firstMatch
        XCTAssertTrue(toggle.waitForExistence(timeout: 3), "Reminder toggle should exist in habit form")
    }

    func testReminderToggleOffByDefault() throws {
        app.buttons["add_habit_button"].tap()
        let toggle = app.switches.matching(NSPredicate(format: "label CONTAINS[c] 'Enable daily reminder'")).firstMatch
        XCTAssertTrue(toggle.waitForExistence(timeout: 3))
        XCTAssertEqual(toggle.value as? String, "0", "Reminder toggle should be OFF by default")
    }

    func testEnablingReminderShowsTimePicker() throws {
        app.buttons["add_habit_button"].tap()

        // Reminder toggle is in the Reminder section — may need scrolling
        let toggle = app.switches.matching(NSPredicate(format: "label CONTAINS[c] 'Enable daily reminder'")).firstMatch
        if !toggle.waitForExistence(timeout: 2) {
            app.scrollViews.firstMatch.swipeUp()
        }
        XCTAssertTrue(toggle.waitForExistence(timeout: 3), "Reminder toggle should exist in habit form")
        toggle.tap()
        Thread.sleep(forTimeInterval: 0.5) // let SwiftUI animate the new row in

        // After enabling, scroll to ensure the DatePicker row is visible
        app.scrollViews.firstMatch.swipeUp()

        // iOS 26: DatePicker label row OR standard datePicker element both count
        let reminderTimeLabel = app.staticTexts.matching(NSPredicate(format: "label CONTAINS[c] 'Reminder time'")).firstMatch
        let anyDatePicker = app.datePickers.firstMatch
        let found = reminderTimeLabel.waitForExistence(timeout: 3) || anyDatePicker.waitForExistence(timeout: 3)
        XCTAssertTrue(found, "Time picker row should appear after enabling reminder")
    }

    func testDisablingReminderHidesTimePicker() throws {
        app.buttons["add_habit_button"].tap()

        let toggle = app.switches.matching(NSPredicate(format: "label CONTAINS[c] 'Enable daily reminder'")).firstMatch
        if !toggle.waitForExistence(timeout: 2) {
            app.scrollViews.firstMatch.swipeUp()
        }
        XCTAssertTrue(toggle.waitForExistence(timeout: 3))

        toggle.tap() // enable
        Thread.sleep(forTimeInterval: 0.5)
        app.scrollViews.firstMatch.swipeUp() // scroll to reveal the new DatePicker row

        let reminderTimeLabel = app.staticTexts.matching(NSPredicate(format: "label CONTAINS[c] 'Reminder time'")).firstMatch
        let anyDatePicker = app.datePickers.firstMatch
        let enabled = reminderTimeLabel.waitForExistence(timeout: 3) || anyDatePicker.waitForExistence(timeout: 3)
        XCTAssertTrue(enabled, "Time picker row should appear after enabling")

        // Scroll back to find the toggle then disable
        app.scrollViews.firstMatch.swipeDown()
        XCTAssertTrue(toggle.waitForExistence(timeout: 3))
        toggle.tap() // disable
        Thread.sleep(forTimeInterval: 0.5)

        // DatePicker row should be gone after disabling
        XCTAssertFalse(anyDatePicker.waitForExistence(timeout: 1), "Date picker should disappear after disabling reminder")
    }

    func testHabitCanBeSavedWithReminderEnabled() throws {
        app.buttons["add_habit_button"].tap()

        let nameField = app.textFields["habit_name_field"]
        XCTAssertTrue(nameField.waitForExistence(timeout: 3))
        nameField.tap()
        nameField.typeText("Reminder Habit")

        let toggle = app.switches.matching(NSPredicate(format: "label CONTAINS[c] 'Enable daily reminder'")).firstMatch
        XCTAssertTrue(toggle.waitForExistence(timeout: 2))
        toggle.tap()

        let saveButton = app.buttons["save_habit_button"]
        XCTAssertTrue(saveButton.waitForExistence(timeout: 2))
        XCTAssertTrue(saveButton.isEnabled, "Save should be enabled with reminder on")
        saveButton.tap()

        let habitCell = app.buttons["habit_cell_Reminder_Habit"]
        XCTAssertTrue(habitCell.waitForExistence(timeout: 3), "Habit with reminder should be saved")
    }
}
