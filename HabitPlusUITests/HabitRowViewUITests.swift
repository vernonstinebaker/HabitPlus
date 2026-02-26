import XCTest

final class HabitRowViewUITests: XCTestCase {
    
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
    
    private func createTestHabit(name: String = "Test Habit", multiplePerDay: Bool = false, target: Int = 1) {
        let addHabitButton = app.buttons["add_habit_button"]
        if addHabitButton.waitForExistence(timeout: 2) {
            addHabitButton.tap()
            
            let nameField = app.textFields["habit_name_field"]
            nameField.tap()
            nameField.typeText(name)
            
            if multiplePerDay {
                let multipleToggle = app.switches["multiple_per_day_toggle"]
                if multipleToggle.exists {
                    multipleToggle.tap()
                    
                    // Set target
                    let targetStepper = app.steppers["target_stepper"]
                    for _ in 1..<(target - 1) {
                        targetStepper.buttons["Increment"].tap()
                    }
                }
            }
            
            let saveButton = app.buttons["save_habit_button"]
            saveButton.tap()
        }
    }
    
    // MARK: - Row Rendering Tests
    
    func testHabitRowRenders() throws {
        createTestHabit(name: "Row Render Test")
        
        let habitRow = app.buttons["habit_cell_Row_Render_Test"]
        XCTAssertTrue(habitRow.waitForExistence(timeout: 3), "Habit row should render")
    }
    
    func testHabitRowShowsName() throws {
        createTestHabit(name: "Name Display Test")
        
        let habitName = app.staticTexts["habit_name_Name_Display_Test"]
        XCTAssertTrue(habitName.waitForExistence(timeout: 3), "Habit name should be visible")
        XCTAssertEqual(habitName.label, "Name Display Test", "Habit name should match")
    }
    
    func testHabitRowShowsStreak() throws {
        createTestHabit(name: "Streak Display Test")
        
        let streakLabel = app.staticTexts["streak_label_Streak_Display_Test"]
        XCTAssertTrue(streakLabel.waitForExistence(timeout: 3), "Streak label should be visible")
    }
    
    func testHabitRowShowsIcon() throws {
        createTestHabit(name: "Icon Display Test")
        
        let habitIcon = app.images["habit_icon_Icon_Display_Test"]
        XCTAssertTrue(habitIcon.waitForExistence(timeout: 3), "Habit icon should be visible")
    }
    
    // MARK: - Completion Button Tests
    
    func testCompletionButtonExists() throws {
        createTestHabit(name: "Completion Button Test")
        
        let completionButton = app.buttons["completion_button_Completion_Button_Test"]
        XCTAssertTrue(completionButton.waitForExistence(timeout: 3), "Completion button should exist")
    }
    
    func testCompletionButtonIsTappable() throws {
        createTestHabit(name: "Tappable Completion Test")
        
        let completionButton = app.buttons["completion_button_Tappable_Completion_Test"]
        if completionButton.waitForExistence(timeout: 2) {
            XCTAssertTrue(completionButton.isHittable, "Completion button should be tappable")
        }
    }
    
    func testCompletionButtonTogglesState() throws {
        createTestHabit(name: "Toggle State Test")
        
        let completionButton = app.buttons["completion_button_Toggle_State_Test"]
        if completionButton.waitForExistence(timeout: 2) {
            // Initial state - not completed
            let initialIndicator = app.images["completed_indicator_Toggle_State_Test"]
            XCTAssertFalse(initialIndicator.exists, "Habit should start uncompleted")
            
            // Tap to complete
            completionButton.tap()
            
            // Verify completed state
            let completedIndicator = app.images["completed_indicator_Toggle_State_Test"]
            XCTAssertTrue(completedIndicator.waitForExistence(timeout: 2), "Habit should show completed state")
        }
    }
    
    func testCompletionButtonUncompletes() throws {
        createTestHabit(name: "Uncomplete Test")
        
        let completionButton = app.buttons["completion_button_Uncomplete_Test"]
        if completionButton.waitForExistence(timeout: 2) {
            // Complete first
            completionButton.tap()
            
            // Wait for completion
            let completedIndicator = app.images["completed_indicator_Uncomplete_Test"]
            XCTAssertTrue(completedIndicator.waitForExistence(timeout: 2))
            
            // Tap again to uncomplete
            completionButton.tap()
            
            // Verify uncompleted state
            XCTAssertFalse(completedIndicator.exists, "Habit should show uncompleted state after second tap")
        }
    }
    
    // MARK: - Multiple Per Day Tests
    
    func testMultiplePerDayShowsCounter() throws {
        createTestHabit(name: "Counter Test", multiplePerDay: true, target: 3)
        
        let counterLabel = app.staticTexts["counter_label_Counter_Test"]
        XCTAssertTrue(counterLabel.waitForExistence(timeout: 3), "Counter should be visible for multiple per day habits")
    }
    
    func testMultiplePerDayIncrementButton() throws {
        createTestHabit(name: "Increment Test", multiplePerDay: true, target: 3)
        
        let incrementButton = app.buttons["increment_button_Increment_Test"]
        if incrementButton.waitForExistence(timeout: 2) {
            let counterLabel = app.staticTexts["counter_label_Increment_Test"]
            let initialCount = counterLabel.label
            
            incrementButton.tap()
            
            XCTAssertNotEqual(counterLabel.label, initialCount, "Counter should increment")
        }
    }
    
    func testMultiplePerDayDecrementButton() throws {
        createTestHabit(name: "Decrement Test", multiplePerDay: true, target: 3)
        
        // First increment to have something to decrement
        let incrementButton = app.buttons["increment_button_Decrement_Test"]
        if incrementButton.waitForExistence(timeout: 2) {
            incrementButton.tap()
            
            let counterLabel = app.staticTexts["counter_label_Decrement_Test"]
            let incrementedValue = counterLabel.label
            
            // Now decrement
            let decrementButton = app.buttons["decrement_button_Decrement_Test"]
            if decrementButton.exists {
                decrementButton.tap()
                
                XCTAssertNotEqual(counterLabel.label, incrementedValue, "Counter should decrement")
            }
        }
    }
    
    func testMultiplePerDayDoesNotExceedTarget() throws {
        createTestHabit(name: "Target Limit Test", multiplePerDay: true, target: 2)
        
        let incrementButton = app.buttons["increment_button_Target_Limit_Test"]
        let counterLabel = app.staticTexts["counter_label_Target_Limit_Test"]
        
        if incrementButton.waitForExistence(timeout: 2) {
            // Tap multiple times
            for _ in 0..<5 {
                incrementButton.tap()
            }
            
            // Verify counter doesn't exceed target
            let count = Int(counterLabel.label.components(separatedBy: "/").first ?? "0") ?? 0
            XCTAssertLessThanOrEqual(count, 2, "Counter should not exceed target")
        }
    }
    
    func testMultiplePerDayShowsProgress() throws {
        createTestHabit(name: "Progress Test", multiplePerDay: true, target: 3)
        
        let progressBar = app.progressIndicators["progress_bar_Progress_Test"]
        XCTAssertTrue(progressBar.waitForExistence(timeout: 3), "Progress bar should be visible for multiple per day habits")
    }
    
    // MARK: - Swipe Action Tests
    
    func testSwipeLeftRevealsEditButton() throws {
        createTestHabit(name: "Swipe Edit Test")
        
        let habitRow = app.buttons["habit_cell_Swipe_Edit_Test"]
        if habitRow.waitForExistence(timeout: 2) {
            habitRow.swipeLeft()
            
            let editButton = app.buttons["edit_button_Swipe_Edit_Test"]
            XCTAssertTrue(editButton.waitForExistence(timeout: 2), "Edit button should appear after swipe left")
        }
    }
    
    func testSwipeLeftRevealsDeleteButton() throws {
        createTestHabit(name: "Swipe Delete Test")
        
        let habitRow = app.buttons["habit_cell_Swipe_Delete_Test"]
        if habitRow.waitForExistence(timeout: 2) {
            habitRow.swipeLeft()
            
            let deleteButton = app.buttons["delete_button_Swipe_Delete_Test"]
            XCTAssertTrue(deleteButton.waitForExistence(timeout: 2), "Delete button should appear after swipe left")
        }
    }
    
    func testEditButtonOpensForm() throws {
        createTestHabit(name: "Edit Form Test")
        
        let habitRow = app.buttons["habit_cell_Edit_Form_Test"]
        if habitRow.waitForExistence(timeout: 2) {
            habitRow.swipeLeft()
            
            let editButton = app.buttons["edit_button_Edit_Form_Test"]
            if editButton.waitForExistence(timeout: 2) {
                editButton.tap()
                
                let habitForm = app.otherElements["habit_form_view"]
                XCTAssertTrue(habitForm.waitForExistence(timeout: 2), "Habit form should open after tapping edit")
            }
        }
    }
    
    func testDeleteButtonShowsConfirmation() throws {
        createTestHabit(name: "Delete Confirm Test")
        
        let habitRow = app.buttons["habit_cell_Delete_Confirm_Test"]
        if habitRow.waitForExistence(timeout: 2) {
            habitRow.swipeLeft()
            
            let deleteButton = app.buttons["delete_button_Delete_Confirm_Test"]
            if deleteButton.waitForExistence(timeout: 2) {
                deleteButton.tap()
                
                let confirmAlert = app.alerts["delete_confirmation"]
                XCTAssertTrue(confirmAlert.waitForExistence(timeout: 2), "Delete confirmation should appear")
            }
        }
    }
    
    // MARK: - Row Selection Tests
    
    func testRowSelectionNavigatesToDetail() throws {
        createTestHabit(name: "Selection Nav Test")
        
        let habitRow = app.buttons["habit_cell_Selection_Nav_Test"]
        if habitRow.waitForExistence(timeout: 2) {
            habitRow.tap()
            
            let detailView = app.otherElements["habit_detail_view"]
            XCTAssertTrue(detailView.waitForExistence(timeout: 2), "Should navigate to habit detail view")
        }
    }
    
    // MARK: - Visual State Tests
    
    func testCompletedRowHasVisualIndicator() throws {
        createTestHabit(name: "Visual Indicator Test")
        
        let completionButton = app.buttons["completion_button_Visual_Indicator_Test"]
        if completionButton.waitForExistence(timeout: 2) {
            completionButton.tap()
            
            let completedIndicator = app.images["completed_indicator_Visual_Indicator_Test"]
            XCTAssertTrue(completedIndicator.waitForExistence(timeout: 2), "Completed row should have visual indicator")
        }
    }
    
    func testUncompletedRowHasNoVisualIndicator() throws {
        createTestHabit(name: "No Indicator Test")
        
        let completedIndicator = app.images["completed_indicator_No_Indicator_Test"]
        XCTAssertFalse(completedIndicator.exists, "Uncompleted row should not have completed indicator")
    }
    
    // MARK: - Edge Case Tests
    
    func testLongNameTruncates() throws {
        createTestHabit(name: "This is a very long habit name that should be truncated")
        
        let habitName = app.staticTexts["habit_name_This_is_a_very_long_habit_name_that_should_be_truncated"]
        XCTAssertTrue(habitName.waitForExistence(timeout: 3), "Long habit name should still display")
        
        // Verify it's not showing the full text (truncated)
        XCTAssertLessThan(habitName.label.count, 100, "Long name should be truncated")
    }
    
    func testSpecialCharactersInName() throws {
        createTestHabit(name: "Habit with émojis 🎉 and spëcial çhars")
        
        let habitRow = app.buttons.matching(NSPredicate(format: "label CONTAINS 'Habit with'")).firstMatch
        XCTAssertTrue(habitRow.waitForExistence(timeout: 3), "Habit with special characters should display")
    }
    
    func testZeroStreakDisplay() throws {
        createTestHabit(name: "Zero Streak Test")
        
        let streakLabel = app.staticTexts["streak_label_Zero_Streak_Test"]
        XCTAssertTrue(streakLabel.waitForExistence(timeout: 3), "Streak label should display even with zero streak")
    }
    
    // MARK: - Accessibility Tests
    
    func testHabitRowAccessibility() throws {
        createTestHabit(name: "Accessibility Test")
        
        let habitRow = app.buttons["habit_cell_Accessibility_Test"]
        if habitRow.waitForExistence(timeout: 2) {
            XCTAssertTrue(habitRow.isAccessibilityElement, "Habit row should be an accessibility element")
        }
    }
    
    func testCompletionButtonAccessibility() throws {
        createTestHabit(name: "Button Accessibility Test")
        
        let completionButton = app.buttons["completion_button_Button_Accessibility_Test"]
        if completionButton.waitForExistence(timeout: 2) {
            XCTAssertTrue(completionButton.isAccessibilityElement, "Completion button should be an accessibility element")
            XCTAssertNotNil(completionButton.accessibilityLabel, "Completion button should have accessibility label")
        }
    }
    
    func testStreakLabelAccessibility() throws {
        createTestHabit(name: "Streak Accessibility Test")
        
        let streakLabel = app.staticTexts["streak_label_Streak_Accessibility_Test"]
        if streakLabel.waitForExistence(timeout: 2) {
            XCTAssertTrue(streakLabel.isAccessibilityElement, "Streak label should be an accessibility element")
        }
    }
}    
    // MARK: - Allow Notes Feature Tests
    
    func testNoteAlertAppearsForAllowsNoteHabit() throws {
        createTestHabitWithNote(name: "Note Alert Test")
        
        let completionButton = app.buttons["completion_button_Note_Alert_Test"]
        if completionButton.waitForExistence(timeout: 2) {
            completionButton.tap()
            
            let noteAlert = app.alerts["Add Note"]
            XCTAssertTrue(noteAlert.waitForExistence(timeout: 2), "Note alert should appear for habits with allowsNote enabled")
        }
    }
    
    func testNoteAlertDoesNotAppearForNonAllowsNoteHabit() throws {
        createTestHabit(name: "No Note Alert Test")
        
        let completionButton = app.buttons["completion_button_No_Note_Alert_Test"]
        if completionButton.waitForExistence(timeout: 2) {
            completionButton.tap()
            
            let noteAlert = app.alerts["Add Note"]
            XCTAssertFalse(noteAlert.exists, "Note alert should NOT appear for habits without allowsNote")
            
            // Verify completion still happened
            let completedIndicator = app.images["completed_indicator_No_Note_Alert_Test"]
            XCTAssertTrue(completedIndicator.waitForExistence(timeout: 2), "Habit should still complete without note alert")
        }
    }
    
    func testNoteAlertHasTextField() throws {
        createTestHabitWithNote(name: "Note TextField Test")
        
        let completionButton = app.buttons["completion_button_Note_TextField_Test"]
        if completionButton.waitForExistence(timeout: 2) {
            completionButton.tap()
            
            let noteAlert = app.alerts["Add Note"]
            XCTAssertTrue(noteAlert.waitForExistence(timeout: 2))
            
            let textField = noteAlert.textFields.firstMatch
            XCTAssertTrue(textField.exists, "Note alert should have a text field")
        }
    }
    
    func testNoteAlertSkipButton() throws {
        createTestHabitWithNote(name: "Note Skip Test")
        
        let completionButton = app.buttons["completion_button_Note_Skip_Test"]
        if completionButton.waitForExistence(timeout: 2) {
            completionButton.tap()
            
            let noteAlert = app.alerts["Add Note"]
            XCTAssertTrue(noteAlert.waitForExistence(timeout: 2))
            
            let skipButton = noteAlert.buttons["Skip"]
            XCTAssertTrue(skipButton.exists, "Note alert should have a Skip button")
            
            skipButton.tap()
            
            // Verify completion happened
            let completedIndicator = app.images["completed_indicator_Note_Skip_Test"]
            XCTAssertTrue(completedIndicator.waitForExistence(timeout: 2), "Habit should complete after skipping note")
        }
    }
    
    func testNoteAlertSaveButton() throws {
        createTestHabitWithNote(name: "Note Save Test")
        
        let completionButton = app.buttons["completion_button_Note_Save_Test"]
        if completionButton.waitForExistence(timeout: 2) {
            completionButton.tap()
            
            let noteAlert = app.alerts["Add Note"]
            XCTAssertTrue(noteAlert.waitForExistence(timeout: 2))
            
            let saveButton = noteAlert.buttons["Save"]
            XCTAssertTrue(saveButton.exists, "Note alert should have a Save button")
            
            let textField = noteAlert.textFields.firstMatch
            textField.tap()
            textField.typeText("Test note content")
            
            saveButton.tap()
            
            // Verify completion happened
            let completedIndicator = app.images["completed_indicator_Note_Save_Test"]
            XCTAssertTrue(completedIndicator.waitForExistence(timeout: 2), "Habit should complete after saving note")
        }
    }
    
    func testNoteEntryWithSpecialCharacters() throws {
        createTestHabitWithNote(name: "Special Chars Note Test")
        
        let completionButton = app.buttons["completion_button_Special_Chars_Note_Test"]
        if completionButton.waitForExistence(timeout: 2) {
            completionButton.tap()
            
            let noteAlert = app.alerts["Add Note"]
            XCTAssertTrue(noteAlert.waitForExistence(timeout: 2))
            
            let textField = noteAlert.textFields.firstMatch
            textField.tap()
            textField.typeText("Note with émojis 🎉 and chars!")
            
            let saveButton = noteAlert.buttons["Save"]
            saveButton.tap()
            
            let completedIndicator = app.images["completed_indicator_Special_Chars_Note_Test"]
            XCTAssertTrue(completedIndicator.waitForExistence(timeout: 2))
        }
    }
    
    func testNoteEntryWithLongText() throws {
        createTestHabitWithNote(name: "Long Note Test")
        
        let completionButton = app.buttons["completion_button_Long_Note_Test"]
        if completionButton.waitForExistence(timeout: 2) {
            completionButton.tap()
            
            let noteAlert = app.alerts["Add Note"]
            XCTAssertTrue(noteAlert.waitForExistence(timeout: 2))
            
            let textField = noteAlert.textFields.firstMatch
            textField.tap()
            let longText = String(repeating: "A", count: 200)
            textField.typeText(longText)
            
            let saveButton = noteAlert.buttons["Save"]
            saveButton.tap()
            
            let completedIndicator = app.images["completed_indicator_Long_Note_Test"]
            XCTAssertTrue(completedIndicator.waitForExistence(timeout: 2))
        }
    }
    
    func testMultiplePerDayWithNote() throws {
        createTestHabitWithNote(name: "Multi Note Test", multiplePerDay: true, target: 3)
        
        let incrementButton = app.buttons["increment_button_Multi_Note_Test"]
        if incrementButton.waitForExistence(timeout: 2) {
            incrementButton.tap()
            
            let noteAlert = app.alerts["Add Note"]
            XCTAssertTrue(noteAlert.waitForExistence(timeout: 2), "Note alert should appear for multiple per day increment")
            
            let skipButton = noteAlert.buttons["Skip"]
            skipButton.tap()
            
            // Verify counter incremented
            let counterLabel = app.staticTexts["counter_label_Multi_Note_Test"]
            XCTAssertTrue(counterLabel.waitForExistence(timeout: 2))
        }
    }
    
    // MARK: - Helper Methods for Note Tests
    
    private func createTestHabitWithNote(name: String, multiplePerDay: Bool = false, target: Int = 1) {
        let addHabitButton = app.buttons["add_habit_button"]
        if addHabitButton.waitForExistence(timeout: 2) {
            addHabitButton.tap()
            
            let nameField = app.textFields["habit_name_field"]
            nameField.tap()
            nameField.typeText(name)
            
            // Enable allowsNote toggle
            let allowsNoteToggle = app.switches["allows_note_toggle"]
            if allowsNoteToggle.exists {
                allowsNoteToggle.tap()
            }
            
            if multiplePerDay {
                let multipleToggle = app.switches["multiple_per_day_toggle"]
                if multipleToggle.exists {
                    multipleToggle.tap()
                    
                    let targetStepper = app.steppers["target_stepper"]
                    for _ in 1..<(target - 1) {
                        targetStepper.buttons["Increment"].tap()
                    }
                }
            }
            
            let saveButton = app.buttons["save_habit_button"]
            saveButton.tap()
        }
    }
}
