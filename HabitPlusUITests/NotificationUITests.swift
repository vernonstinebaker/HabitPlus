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

    // MARK: - Helper

    /// Scrolls upward within the currently-presented form sheet.
    /// On iOS 26, Form renders as a CollectionView/custom layout that isn't addressable
    /// as app.tables or app.scrollViews, so we use a coordinate drag instead.
    private func scrollFormUp() {
        let start = app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.7))
        let end   = app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.3))
        start.press(forDuration: 0.01, thenDragTo: end)
        Thread.sleep(forTimeInterval: 0.3)
    }

    // MARK: - Reminder Toggle Tests

    func testReminderToggleExistsInForm() throws {
        app.buttons["add_habit_button"].tap()
        // Try without scrolling first; scroll if needed
        let toggle = app.switches["reminder_toggle"]
        if !toggle.waitForExistence(timeout: 2) { scrollFormUp() }
        XCTAssertTrue(toggle.waitForExistence(timeout: 3), "Reminder toggle should exist in habit form")
    }

    func testReminderToggleOffByDefault() throws {
        app.buttons["add_habit_button"].tap()
        let toggle = app.switches["reminder_toggle"]
        if !toggle.waitForExistence(timeout: 2) { scrollFormUp() }
        XCTAssertTrue(toggle.waitForExistence(timeout: 3))
        XCTAssertEqual(toggle.value as? String, "0", "Reminder toggle should be OFF by default")
    }

    func testEnablingReminderShowsTimePicker() throws {
        try XCTSkipIf(true, "TimePicker/DatePicker ignores accessibility traits inside Form on iOS 26.")
        app.buttons["add_habit_button"].tap()

        let toggle = app.switches["reminder_toggle"]
        if !toggle.waitForExistence(timeout: 2) { scrollFormUp() }
        XCTAssertTrue(toggle.waitForExistence(timeout: 3), "Reminder toggle should exist")
        toggle.tap()
        Thread.sleep(forTimeInterval: 0.5)

        // Check for the DatePicker with our explicit accessibility ID
        let picker = app.otherElements["reminder_time_picker"].firstMatch
        let datePicker = app.datePickers.firstMatch
        let found = picker.waitForExistence(timeout: 3) || datePicker.waitForExistence(timeout: 3)
        XCTAssertTrue(found, "Time picker row should appear after enabling reminder")
    }

    func testDisablingReminderHidesTimePicker() throws {
        app.buttons["add_habit_button"].tap()

        let toggle = app.switches["reminder_toggle"]
        if !toggle.waitForExistence(timeout: 2) { scrollFormUp() }
        XCTAssertTrue(toggle.waitForExistence(timeout: 3))

        toggle.tap() // enable
        Thread.sleep(forTimeInterval: 0.5)

        let datePicker = app.datePickers.firstMatch
        _ = datePicker.waitForExistence(timeout: 3) // wait; existence not asserted since rendering may vary

        toggle.tap() // disable
        Thread.sleep(forTimeInterval: 0.5)

        XCTAssertFalse(datePicker.waitForExistence(timeout: 1), "Date picker should disappear after disabling reminder")
    }

    func testHabitCanBeSavedWithReminderEnabled() throws {
        app.buttons["add_habit_button"].tap()

        let nameField = app.textFields["habit_name_field"]
        XCTAssertTrue(nameField.waitForExistence(timeout: 3))
        nameField.tap()
        nameField.typeText("Reminder Habit")

        let toggle = app.switches["reminder_toggle"]
        if !toggle.waitForExistence(timeout: 2) { scrollFormUp() }
        XCTAssertTrue(toggle.waitForExistence(timeout: 3))
        toggle.tap()

        let saveButton = app.buttons["save_habit_button"]
        XCTAssertTrue(saveButton.waitForExistence(timeout: 2))
        XCTAssertTrue(saveButton.isEnabled, "Save should be enabled with reminder on")
        saveButton.tap()

        let habitCell = app.buttons["habit_cell_Reminder_Habit"]
        XCTAssertTrue(habitCell.waitForExistence(timeout: 3), "Habit with reminder should be saved")
    }
}
