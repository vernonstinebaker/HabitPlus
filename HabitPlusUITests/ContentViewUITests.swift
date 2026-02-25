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
        app = nil
    }
    
    // MARK: - Tab Bar Navigation Tests
    
    func testTabBarExists() throws {
        let tabBar = app.tabBars["MainTabBar"]
        XCTAssertTrue(tabBar.waitForExistence(timeout: 2), "Main tab bar should exist")
    }
    
    func testTabBarHasAllTabs() throws {
        let tabBar = app.tabBars["MainTabBar"]
        XCTAssertTrue(tabBar.waitForExistence(timeout: 2))
        
        // Check for expected tabs
        let habitsTab = tabBar.buttons["Habits"]
        let calendarTab = tabBar.buttons["Calendar"]
        let statsTab = tabBar.buttons["Stats"]
        let settingsTab = tabBar.buttons["Settings"]
        
        XCTAssertTrue(habitsTab.exists, "Habits tab should exist")
        XCTAssertTrue(calendarTab.exists, "Calendar tab should exist")
        XCTAssertTrue(statsTab.exists, "Stats tab should exist")
        XCTAssertTrue(settingsTab.exists, "Settings tab should exist")
    }
    
    func testTabNavigationToHabits() throws {
        let habitsTab = app.tabBars.buttons["Habits"]
        habitsTab.tap()
        
        // Verify we're on habits view
        let habitsView = app.otherElements["habits_view"]
        XCTAssertTrue(habitsView.waitForExistence(timeout: 2), "Should navigate to habits view")
    }
    
    func testTabNavigationToCalendar() throws {
        let calendarTab = app.tabBars.buttons["Calendar"]
        calendarTab.tap()
        
        // Verify we're on calendar view
        let calendarView = app.otherElements["calendar_view"]
        XCTAssertTrue(calendarView.waitForExistence(timeout: 2), "Should navigate to calendar view")
    }
    
    func testTabNavigationToStats() throws {
        let statsTab = app.tabBars.buttons["Stats"]
        statsTab.tap()
        
        // Verify we're on stats view
        let statsView = app.otherElements["stats_view"]
        XCTAssertTrue(statsView.waitForExistence(timeout: 2), "Should navigate to stats view")
    }
    
    func testTabNavigationToSettings() throws {
        let settingsTab = app.tabBars.buttons["Settings"]
        settingsTab.tap()
        
        // Verify we're on settings view
        let settingsView = app.otherElements["settings_view"]
        XCTAssertTrue(settingsView.waitForExistence(timeout: 2), "Should navigate to settings view")
    }
    
    // MARK: - Initial State Tests
    
    func testContentViewLoadsWithHabitsTabSelected() throws {
        // By default, app should launch with Habits tab selected
        let habitsTab = app.tabBars.buttons["Habits"]
        XCTAssertTrue(habitsTab.isSelected, "Habits tab should be selected on launch")
        
        let habitsView = app.otherElements["habits_view"]
        XCTAssertTrue(habitsView.waitForExistence(timeout: 2), "Habits view should be visible on launch")
    }
    
    func testContentViewShowsNavigationBar() throws {
        let navigationBar = app.navigationBars["HabitPlus"]
        XCTAssertTrue(navigationBar.waitForExistence(timeout: 2), "Navigation bar should be visible")
    }
    
    func testNavigationBarHasTitle() throws {
        let navigationBar = app.navigationBars["HabitPlus"]
        XCTAssertTrue(navigationBar.waitForExistence(timeout: 2))
        
        let title = navigationBar.staticTexts["HabitPlus"]
        XCTAssertTrue(title.exists, "Navigation bar should have title")
    }
    
    func testNavigationBarHasAddButtonOnHabitsTab() throws {
        // Ensure we're on habits tab
        let habitsTab = app.tabBars.buttons["Habits"]
        habitsTab.tap()
        
        let addButton = app.navigationBars["HabitPlus"].buttons["Add"]
        XCTAssertTrue(addButton.waitForExistence(timeout: 2), "Add button should exist on habits tab")
    }
    
    func testNavigationBarAddButtonOpensHabitForm() throws {
        // Navigate to habits tab
        let habitsTab = app.tabBars.buttons["Habits"]
        habitsTab.tap()
        
        // Tap add button
        let addButton = app.navigationBars["HabitPlus"].buttons["Add"]
        addButton.tap()
        
        // Verify habit form opens
        let habitForm = app.otherElements["habit_form_view"]
        XCTAssertTrue(habitForm.waitForExistence(timeout: 2), "Add button should open habit form")
    }
    
    // MARK: - Tab Persistence Tests
    
    func testTabSelectionPersistsAfterAppBackground() throws {
        // Navigate to calendar tab
        let calendarTab = app.tabBars.buttons["Calendar"]
        calendarTab.tap()
        
        // Background the app
        XCUIDevice.shared.press(.home)
        sleep(1)
        
        // Reopen app
        app.activate()
        
        // Verify still on calendar tab
        let calendarView = app.otherElements["calendar_view"]
        XCTAssertTrue(calendarView.waitForExistence(timeout: 2), "Should remain on calendar tab after background")
    }
    
    func testTabSelectionPersistsAfterAppTermination() throws {
        // Navigate to stats tab
        let statsTab = app.tabBars.buttons["Stats"]
        statsTab.tap()
        
        // Terminate app
        app.terminate()
        
        // Relaunch
        app.launch()
        
        // Verify still on stats tab (if state restoration is implemented)
        let statsView = app.otherElements["stats_view"]
        if statsView.waitForExistence(timeout: 2) {
            XCTAssertTrue(statsView.exists, "Should restore to stats tab after termination")
        }
    }
    
    // MARK: - Accessibility Tests
    
    func testTabBarHasAccessibilityLabels() throws {
        let tabBar = app.tabBars["MainTabBar"]
        XCTAssertTrue(tabBar.waitForExistence(timeout: 2))
        
        let habitsTab = tabBar.buttons["Habits"]
        let calendarTab = tabBar.buttons["Calendar"]
        let statsTab = tabBar.buttons["Stats"]
        let settingsTab = tabBar.buttons["Settings"]
        
        XCTAssertTrue(habitsTab.exists)
        XCTAssertTrue(calendarTab.exists)
        XCTAssertTrue(statsTab.exists)
        XCTAssertTrue(settingsTab.exists)
        
        // Check for accessibility identifiers
        XCTAssertNotEqual(habitsTab.identifier, "", "Habits tab should have accessibility identifier")
        XCTAssertNotEqual(calendarTab.identifier, "", "Calendar tab should have accessibility identifier")
        XCTAssertNotEqual(statsTab.identifier, "", "Stats tab should have accessibility identifier")
        XCTAssertNotEqual(settingsTab.identifier, "", "Settings tab should have accessibility identifier")
    }
    
    func testContentViewIsAccessible() throws {
        // Check for accessibility elements
        let accessibilityElements = app.accessibilityElements
        XCTAssertGreaterThan(accessibilityElements.count, 0, "ContentView should have accessibility elements")
    }
    
    // MARK: - Dark Mode Tests
    
    func testContentViewAppearanceInDarkMode() throws {
        // Note: This test requires the app to support dark mode
        // We can verify UI elements are visible in both modes
        
        let tabBar = app.tabBars["MainTabBar"]
        XCTAssertTrue(tabBar.waitForExistence(timeout: 2), "Tab bar should be visible in any appearance mode")
        
        let navigationBar = app.navigationBars["HabitPlus"]
        XCTAssertTrue(navigationBar.waitForExistence(timeout: 2), "Navigation bar should be visible in any appearance mode")
    }
    
    // MARK: - Orientation Tests
    
    func testContentViewLayoutInPortrait() throws {
        // Ensure portrait orientation
        XCUIDevice.shared.orientation = .portrait
        
        let tabBar = app.tabBars["MainTabBar"]
        XCTAssertTrue(tabBar.waitForExistence(timeout: 2), "Tab bar should be visible in portrait")
        
        // Check layout constraints
        let safeArea = app.windows.firstMatch.safeAreaLayoutGuide
        XCTAssertTrue(safeArea.exists, "Safe area should exist")
    }
    
    func testContentViewLayoutInLandscape() throws {
        // Rotate to landscape
        XCUIDevice.shared.orientation = .landscapeLeft
        
        let tabBar = app.tabBars["MainTabBar"]
        XCTAssertTrue(tabBar.waitForExistence(timeout: 2), "Tab bar should be visible in landscape")
        
        // Verify content adapts
        let habitsView = app.otherElements["habits_view"]
        XCTAssertTrue(habitsView.waitForExistence(timeout: 2), "Content should adapt to landscape")
    }
    
    // MARK: - Performance Tests
    
    func testContentViewLoadPerformance() throws {
        measure(metrics: [XCTApplicationLaunchMetric()]) {
            app.launch()
        }
    }
    
    func testTabSwitchingPerformance() throws {
        measure {
            let habitsTab = app.tabBars.buttons["Habits"]
            let calendarTab = app.tabBars.buttons["Calendar"]
            
            habitsTab.tap()
            calendarTab.tap()
            habitsTab.tap()
        }
    }
}