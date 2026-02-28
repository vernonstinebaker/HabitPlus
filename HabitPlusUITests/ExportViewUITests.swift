import XCTest

@MainActor
final class ExportViewUITests: XCTestCase {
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
    
    // MARK: - Export View Tests
    
    func testExportButtonExists() throws {
        // Given - App is launched
        // When - Look for export button
        let exportButton = app.buttons["Export"]
        
        // Then - Export button should exist
        XCTAssertTrue(exportButton.waitForExistence(timeout: 2), "Export button should be visible")
    }
    
    func testExportButtonOpensExportView() throws {
        // Given - App is launched
        // When - Tap export button
        let exportButton = app.buttons["Export"]
        XCTAssertTrue(exportButton.waitForExistence(timeout: 2))
        exportButton.tap()
        
        // Then - Export view should appear
        let exportTitle = app.staticTexts["Export Data"]
        XCTAssertTrue(exportTitle.waitForExistence(timeout: 2), "Export view should open")
    }
    
    func testJSONExportButtonExists() throws {
        // Given - Export view is open
        openExportView()
        
        // When/Then - JSON export button should exist
        let jsonButton = app.buttons["Export as JSON"]
        XCTAssertTrue(jsonButton.waitForExistence(timeout: 2), "JSON export button should exist")
    }
    
    func testCSVExportButtonExists() throws {
        // Given - Export view is open
        openExportView()
        
        // When/Then - CSV export button should exist
        let csvButton = app.buttons["Export as CSV"]
        XCTAssertTrue(csvButton.waitForExistence(timeout: 2), "CSV export button should exist")
    }
    
    func testStatisticsShownInExportView() throws {
        // Given - Export view is open
        openExportView()
        
        // Then - Statistics should be visible
        let totalHabits = app.staticTexts["Total Habits"]
        XCTAssertTrue(totalHabits.waitForExistence(timeout: 2), "Statistics section should be visible")
    }
    
    func testExportViewCanBeDismissed() throws {
        // Given - Export view is open
        openExportView()
        
        // When - Look for dismiss button (usually "Done" or back button)
        // Note: In a sheet, there's usually a dismiss gesture or button
        // For now, we'll check the view exists then swipe down
        let exportTitle = app.staticTexts["Export Data"]
        XCTAssertTrue(exportTitle.exists)
        
        // Swipe down to dismiss
        exportTitle.swipeDown()
        
        // Then - Should return to main view
        let habitsTitle = app.staticTexts["Habits"]
        XCTAssertTrue(habitsTitle.waitForExistence(timeout: 2), "Should return to main view")
    }
    
    // MARK: - Helper Methods
    
    private func openExportView() {
        let exportButton = app.buttons["Export"]
        XCTAssertTrue(exportButton.waitForExistence(timeout: 2))
        exportButton.tap()
        
        let exportTitle = app.staticTexts["Export Data"]
        XCTAssertTrue(exportTitle.waitForExistence(timeout: 2))
    }
}
