import XCTest

@MainActor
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
    
    func testTabNavigation() throws {
        app.tabBars.buttons["Calendar"].tap()
        XCTAssertTrue(app.navigationBars["Calendar"].waitForExistence(timeout: 2))
        
        app.tabBars.buttons["Habits"].tap()
        XCTAssertTrue(app.navigationBars["Habits"].waitForExistence(timeout: 2))
    }
    
}
