import XCTest

@MainActor
final class HabitPlusUITests: XCTestCase {
    var app: XCUIApplication!

    override func setUp() async throws {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launchArguments = ["UITesting", "--skip-notifications"]
        app.launch()

        XCTAssertTrue(app.navigationBars["Habits"].waitForExistence(timeout: 2))
    }

    override func tearDown() async throws {
        app.terminate()
    }

    func testTabNavigation() {
        app.tabBars.buttons["Calendar"].tap()
        XCTAssertTrue(app.navigationBars["Calendar"].waitForExistence(timeout: 2))

        app.tabBars.buttons["Habits"].tap()
        XCTAssertTrue(app.navigationBars["Habits"].waitForExistence(timeout: 2))
    }
}
