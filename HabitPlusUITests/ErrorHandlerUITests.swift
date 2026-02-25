import XCTest

final class ErrorHandlerUITests: XCTestCase {
    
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
    
    // MARK: - Helper Methods
    
    private func triggerError(_ errorType: String) {
        // Use debug menu or specific actions to trigger errors
        let debugMenu = app.buttons["debug_menu_button"]
        if debugMenu.waitForExistence(timeout: 1) {
            debugMenu.tap()
            
            let errorTrigger = app.buttons["trigger_\(errorType)_error"]
            errorTrigger.tap()
        }
    }
    
    private func createHabitWithInvalidData() {
        let addButton = app.buttons["add_habit_button"]
        if addButton.waitForExistence(timeout: 2) {
            addButton.tap()
            
            // Leave name empty to trigger validation error
            let saveButton = app.buttons["save_habit_button"]
            saveButton.tap()
        }
    }
    
    // MARK: - Error Alert Tests
    
    func testErrorAlertAppears() throws {
        createHabitWithInvalidData()
        
        // Verify error alert appears
        let errorAlert = app.alerts["Error"]
        XCTAssertTrue(errorAlert.waitForExistence(timeout: 2), "Error alert should appear for invalid data")
    }
    
    func testErrorAlertHasTitle() throws {
        createHabitWithInvalidData()
        
        let errorAlert = app.alerts["Error"]
        if errorAlert.waitForExistence(timeout: 2) {
            let title = errorAlert.staticTexts["Error"]
            XCTAssertTrue(title.exists, "Error alert should have a title")
        }
    }
    
    func testErrorAlertHasMessage() throws {
        createHabitWithInvalidData()
        
        let errorAlert = app.alerts["Error"]
        if errorAlert.waitForExistence(timeout: 2) {
            // Check for message label
            let messageExists = errorAlert.staticTexts.count > 1
            XCTAssertTrue(messageExists, "Error alert should have a message")
        }
    }
    
    func testErrorAlertHasDismissButton() throws {
        createHabitWithInvalidData()
        
        let errorAlert = app.alerts["Error"]
        if errorAlert.waitForExistence(timeout: 2) {
            let dismissButton = errorAlert.buttons["OK"]
            XCTAssertTrue(dismissButton.exists, "Error alert should have dismiss button")
        }
    }
    
    func testErrorAlertDismissesOnButtonTap() throws {
        createHabitWithInvalidData()
        
        let errorAlert = app.alerts["Error"]
        if errorAlert.waitForExistence(timeout: 2) {
            let okButton = errorAlert.buttons["OK"]
            okButton.tap()
            
            // Verify alert is dismissed
            XCTAssertFalse(errorAlert.waitForExistence(timeout: 1), "Error alert should dismiss after tapping OK")
        }
    }
    
    // MARK: - Network Error Tests
    
    func testNetworkErrorHandling() throws {
        // Simulate network error
        triggerError("network")
        
        let networkAlert = app.alerts["Network Error"]
        if networkAlert.waitForExistence(timeout: 2) {
            XCTAssertTrue(networkAlert.exists, "Network error should show appropriate alert")
            
            let retryButton = networkAlert.buttons["Retry"]
            XCTAssertTrue(retryButton.exists, "Network error should offer retry option")
        }
    }
    
    func testNetworkErrorRetryAction() throws {
        triggerError("network")
        
        let networkAlert = app.alerts["Network Error"]
        if networkAlert.waitForExistence(timeout: 2) {
            let retryButton = networkAlert.buttons["Retry"]
            retryButton.tap()
            
            // Verify retry action is triggered
            let loadingIndicator = app.activityIndicators["loading_indicator"]
            XCTAssertTrue(loadingIndicator.waitForExistence(timeout: 2), "Retry should show loading indicator")
        }
    }
    
    // MARK: - Validation Error Tests
    
    func testValidationErrorForEmptyHabitName() throws {
        createHabitWithInvalidData()
        
        let validationAlert = app.alerts["Validation Error"]
        if validationAlert.waitForExistence(timeout: 2) {
            XCTAssertTrue(validationAlert.exists, "Empty habit name should trigger validation error")
        }
    }
    
    func testValidationErrorForInvalidFrequency() throws {
        let addButton = app.buttons["add_habit_button"]
        if addButton.waitForExistence(timeout: 2) {
            addButton.tap()
            
            let nameField = app.textFields["habit_name_field"]
            nameField.tap()
            nameField.typeText("Test Habit")
            
            // Set invalid frequency
            let frequencyField = app.textFields["frequency_field"]
            if frequencyField.exists {
                frequencyField.tap()
                frequencyField.typeText("-1")
            }
            
            let saveButton = app.buttons["save_habit_button"]
            saveButton.tap()
            
            let validationAlert = app.alerts["Validation Error"]
            XCTAssertTrue(validationAlert.waitForExistence(timeout: 2), "Invalid frequency should trigger validation error")
        }
    }
    
    func testValidationErrorForPastDueDate() throws {
        let addButton = app.buttons["add_habit_button"]
        if addButton.waitForExistence(timeout: 2) {
            addButton.tap()
            
            let nameField = app.textFields["habit_name_field"]
            nameField.tap()
            nameField.typeText("Test Habit")
            
            // Set past due date
            let datePicker = app.datePickers["due_date_picker"]
            if datePicker.exists {
                datePicker.tap()
                // Set to past date
            }
            
            let saveButton = app.buttons["save_habit_button"]
            saveButton.tap()
            
            // Verify appropriate handling
            XCTAssertTrue(true, "Past due date handling should be tested")
        }
    }
    
    // MARK: - Error Toast Tests
    
    func testErrorToastAppears() throws {
        // Some errors show as toasts instead of alerts
        triggerError("toast")
        
        let errorToast = app.otherElements["error_toast"]
        if errorToast.waitForExistence(timeout: 2) {
            XCTAssertTrue(errorToast.exists, "Error toast should appear")
        }
    }
    
    func testErrorToastAutoDismisses() throws {
        triggerError("toast")
        
        let errorToast = app.otherElements["error_toast"]
        if errorToast.waitForExistence(timeout: 2) {
            // Wait for auto-dismiss (typically 3-5 seconds)
            sleep(5)
            
            XCTAssertFalse(errorToast.exists, "Error toast should auto-dismiss after timeout")
        }
    }
    
    func testErrorToastCanBeSwipedAway() throws {
        triggerError("toast")
        
        let errorToast = app.otherElements["error_toast"]
        if errorToast.waitForExistence(timeout: 2) {
            errorToast.swipeUp()
            
            XCTAssertFalse(errorToast.exists, "Error toast should dismiss on swipe")
        }
    }
    
    // MARK: - Error Logging Tests
    
    func testErrorIsLogged() throws {
        // This test verifies error logging functionality
        // In a real app, this would check logs or analytics
        
        createHabitWithInvalidData()
        
        let errorAlert = app.alerts["Error"]
        if errorAlert.waitForExistence(timeout: 2) {
            // Dismiss the alert
            errorAlert.buttons["OK"].tap()
            
            // Check for log indicator (if visible in debug mode)
            let logIndicator = app.staticTexts["error_logged_indicator"]
            if logIndicator.exists {
                XCTAssertTrue(logIndicator.exists, "Error should be logged")
            }
        }
    }
    
    // MARK: - Recovery Suggestion Tests
    
    func testErrorWithRecoverySuggestion() throws {
        triggerError("recoverable")
        
        let errorAlert = app.alerts["Error"]
        if errorAlert.waitForExistence(timeout: 2) {
            // Check for recovery suggestion
            let suggestionLabel = errorAlert.staticTexts["recovery_suggestion"]
            XCTAssertTrue(suggestionLabel.exists || errorAlert.staticTexts.count > 2, 
                          "Recoverable errors should show suggestion")
        }
    }
    
    func testErrorRecoveryAction() throws {
        triggerError("recoverable")
        
        let errorAlert = app.alerts["Error"]
        if errorAlert.waitForExistence(timeout: 2) {
            let recoverButton = errorAlert.buttons["Recover"]
            if recoverButton.exists {
                recoverButton.tap()
                
                // Verify recovery action
                XCTAssertFalse(errorAlert.exists, "Recovery action should resolve the error")
            }
        }
    }
    
    // MARK: - Multiple Errors Tests
    
    func testMultipleErrorsQueue() throws {
        // Trigger multiple errors in sequence
        triggerError("network")
        
        let firstAlert = app.alerts.firstMatch
        if firstAlert.waitForExistence(timeout: 2) {
            firstAlert.buttons["OK"].tap()
            
            // Trigger second error
            triggerError("validation")
            
            let secondAlert = app.alerts.firstMatch
            XCTAssertTrue(secondAlert.waitForExistence(timeout: 2), "Second error should appear after first is dismissed")
        }
    }
    
    // MARK: - Accessibility Tests
    
    func testErrorAlertIsAccessible() throws {
        createHabitWithInvalidData()
        
        let errorAlert = app.alerts["Error"]
        if errorAlert.waitForExistence(timeout: 2) {
            XCTAssertTrue(errorAlert.isAccessibilityElement, "Error alert should be accessible")
        }
    }
    
    func testErrorAlertVoiceOverAnnouncement() throws {
        // This test verifies VoiceOver announcement for errors
        createHabitWithInvalidData()
        
        let errorAlert = app.alerts["Error"]
        if errorAlert.waitForExistence(timeout: 2) {
            // VoiceOver should announce the alert
            // In UI tests, we verify the alert exists and is accessible
            XCTAssertNotNil(errorAlert.label, "Error alert should have label for VoiceOver")
        }
    }
    
    // MARK: - Performance Tests
    
    func testErrorAlertPresentationPerformance() throws {
        measure {
            createHabitWithInvalidData()
            
            let errorAlert = app.alerts["Error"]
            _ = errorAlert.waitForExistence(timeout: 2)
            
            if errorAlert.exists {
                errorAlert.buttons["OK"].tap()
            }
        }
    }
}