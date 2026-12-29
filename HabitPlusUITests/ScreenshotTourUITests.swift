import XCTest

@MainActor
final class ScreenshotTourUITests: XCTestCase {
    func test01LightTour() {
        captureTour(appearance: "light")
    }

    func test02DarkTour() {
        captureTour(appearance: "dark")
    }

    func test03EmptyState() {
        let app = XCUIApplication()
        app.launchArguments = ["-UITesting", "--skip-notifications", "-habitplus.appearance", "light"]
        app.launch()
        XCTAssertTrue(app.navigationBars["Habits"].waitForExistence(timeout: 10))
        attach(app, name: "10_empty_state_light")
        app.terminate()
    }

    private func captureTour(appearance: String) {
        let app = XCUIApplication()
        app.launchArguments = [
            "--demo-data",
            "--skip-notifications",
            "-habitplus.appearance",
            appearance,
            "-habitplus.firstWeekday",
            "monday"
        ]
        app.launch()

        XCTAssertTrue(app.navigationBars["Habits"].waitForExistence(timeout: 10))
        attach(app, name: "01_habits_\(appearance)")

        let archiveToggle = app.buttons["toggle_archived_view"]
        if archiveToggle.waitForExistence(timeout: 4) {
            archiveToggle.tap()
            _ = app.navigationBars["Archived"].waitForExistence(timeout: 4)
            attach(app, name: "02_archived_\(appearance)")
            archiveToggle.tap()
            _ = app.navigationBars["Habits"].waitForExistence(timeout: 4)
        }

        if app.buttons["add_habit_button"].waitForExistence(timeout: 4) {
            app.buttons["add_habit_button"].tap()
            _ = app.navigationBars["Add Habit"].waitForExistence(timeout: 4)
            attach(app, name: "06_add_form_\(appearance)")
            if app.buttons["Cancel"].waitForExistence(timeout: 3) {
                app.buttons["Cancel"].tap()
            }
        }

        if app.buttons["export_button"].waitForExistence(timeout: 4) {
            app.buttons["export_button"].tap()
            _ = app.navigationBars["Export Data"].waitForExistence(timeout: 4)
            attach(app, name: "07_export_\(appearance)")
            if app.buttons["Done"].waitForExistence(timeout: 3) {
                app.buttons["Done"].tap()
            }
        }

        let mobilityRow = app.staticTexts["Morning Mobility"].firstMatch
        if mobilityRow.waitForExistence(timeout: 5) {
            mobilityRow.tap()
            _ = app.navigationBars["Morning Mobility"].waitForExistence(timeout: 4)
            attach(app, name: "03_overview_\(appearance)")

            let cal = Calendar.current
            let month = cal.component(.month, from: Date())
            let year = cal.component(.year, from: Date())
            let monthGrid = app.buttons["month_grid_\(month)_\(year)"]
            if monthGrid.waitForExistence(timeout: 4) {
                monthGrid.tap()
                _ = app.staticTexts["Completion Notes"].waitForExistence(timeout: 4)
                attach(app, name: "04_month_detail_\(appearance)")
                app.swipeUp()
                attach(app, name: "05_month_notes_\(appearance)")
            }
        }

        if app.tabBars.buttons["Calendar"].waitForExistence(timeout: 4) {
            app.tabBars.buttons["Calendar"].tap()
            _ = app.navigationBars["Calendar"].waitForExistence(timeout: 4)
            attach(app, name: "08_calendar_\(appearance)")
        }

        if app.tabBars.buttons["Settings"].waitForExistence(timeout: 4) {
            app.tabBars.buttons["Settings"].tap()
            _ = app.navigationBars["Settings"].waitForExistence(timeout: 4)
            attach(app, name: "09_settings_\(appearance)")
        }

        app.terminate()
    }

    private func attach(_ app: XCUIApplication, name: String) {
        let attachment = XCTAttachment(screenshot: app.screenshot())
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }
}
