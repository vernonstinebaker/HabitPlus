import XCTest

final class ContentViewUITests: XCTestCase {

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

    // MARK: - Tab Bar Tests

    func testTabBarHasTwoTabs() throws {
        let tabBar = app.tabBars.firstMatch
        XCTAssertTrue(tabBar.waitForExistence(timeout: 3), "Tab bar should exist")

        let habitsTab = tabBar.buttons["Habits"]
        let calendarTab = tabBar.buttons["Calendar"]

        XCTAssertTrue(habitsTab.exists, "Habits tab should exist")
        XCTAssertTrue(calendarTab.exists, "Calendar tab should exist")
    }

    func testHabitsTabIsSelectedOnLaunch() throws {
        let habitsTab = app.tabBars.buttons["Habits"]
        XCTAssertTrue(habitsTab.waitForExistence(timeout: 3))
        XCTAssertTrue(habitsTab.isSelected, "Habits tab should be selected on launch")
    }

    func testNavigateToCalendarTab() throws {
        let calendarTab = app.tabBars.buttons["Calendar"]
        XCTAssertTrue(calendarTab.waitForExistence(timeout: 3))
        calendarTab.tap()

        // Calendar tab title should appear
        let navTitle = app.navigationBars["Calendar"]
        XCTAssertTrue(navTitle.waitForExistence(timeout: 3), "Calendar navigation title should appear")
    }

    func testNavigateBackToHabitsTab() throws {
        // Go to calendar
        let calendarTab = app.tabBars.buttons["Calendar"]
        XCTAssertTrue(calendarTab.waitForExistence(timeout: 3))
        calendarTab.tap()

        // Go back to habits
        let habitsTab = app.tabBars.buttons["Habits"]
        habitsTab.tap()

        let navTitle = app.navigationBars["Habits"]
        XCTAssertTrue(navTitle.waitForExistence(timeout: 3), "Habits navigation title should appear")
    }

    // MARK: - Toolbar Tests

    func testAddHabitButtonExists() throws {
        let addButton = app.buttons["add_habit_button"]
        XCTAssertTrue(addButton.waitForExistence(timeout: 3), "Add habit button should exist on launch")
    }

    func testExportButtonExists() throws {
        let exportButton = app.buttons["export_button"]
        XCTAssertTrue(exportButton.waitForExistence(timeout: 3), "Export button should exist on habits tab")
    }

    func testAddHabitButtonOpensForm() throws {
        let addButton = app.buttons["add_habit_button"]
        XCTAssertTrue(addButton.waitForExistence(timeout: 3))
        addButton.tap()

        let nameField = app.textFields["habit_name_field"]
        XCTAssertTrue(nameField.waitForExistence(timeout: 3), "Habit form should open with name field")
    }

    func testExportButtonOpensExportView() throws {
        let exportButton = app.buttons["export_button"]
        XCTAssertTrue(exportButton.waitForExistence(timeout: 3))
        exportButton.tap()

        let exportTitle = app.staticTexts["Export Data"]
        XCTAssertTrue(exportTitle.waitForExistence(timeout: 3), "Export view should open")
    }

    // MARK: - Orientation Tests

    func testPortraitLayout() throws {
        XCUIDevice.shared.orientation = .portrait
        let tabBar = app.tabBars.firstMatch
        XCTAssertTrue(tabBar.waitForExistence(timeout: 3), "Tab bar should be visible in portrait")
    }

    func testLandscapeLayout() throws {
        XCUIDevice.shared.orientation = .landscapeLeft
        let tabBar = app.tabBars.firstMatch
        XCTAssertTrue(tabBar.waitForExistence(timeout: 3), "Tab bar should be visible in landscape")
        XCUIDevice.shared.orientation = .portrait
    }

    // MARK: - Performance Tests

    func testContentViewLoadPerformance() throws {
        measure(metrics: [XCTApplicationLaunchMetric()]) {
            app.terminate()
            app.launch()
        }
    }

    func testTabSwitchingPerformance() throws {
        measure {
            let habitsTab = app.tabBars.buttons["Habits"]
            let calendarTab = app.tabBars.buttons["Calendar"]
            habitsTab.tap()
            calendarTab.tap()
        }
    }
}