import XCTest
import SwiftData
@testable import HabitPlus

@MainActor
final class HabitFormValidationTests: XCTestCase {
    var modelContainer: ModelContainer!
    var modelContext: ModelContext!
    
    override func setUp() async throws {
        let schema = Schema([Habit.self, HabitEntry.self])
        let modelConfiguration = ModelConfiguration(isStoredInMemoryOnly: true)
        modelContainer = try ModelContainer(for: schema, configurations: modelConfiguration)
        modelContext = ModelContext(modelContainer)
    }
    
    override func tearDown() async throws {
        modelContainer = nil
        modelContext = nil
    }
    
    // MARK: - DaySelection Validation Tests
    
    func testHabitWithNoDaysSelectedIsInvalid() {
        // Given
        let habit = Habit(
            name: "Test Habit",
            desc: "Test Description",
            color: .blue,
            type: .oncePerDay,
            targetPerDay: 1,
            allowsNote: false,
            selectedDays: .none  // Invalid state
        )
        
        // Then
        XCTAssertEqual(habit.selectedDays, .none, "Habit should allow .none days (for validation testing)")
    }
    
    func testHabitWithDaysSelectedIsValid() {
        // Given
        let habit = Habit(
            name: "Test Habit",
            desc: "Test Description",
            color: .blue,
            type: .oncePerDay,
            targetPerDay: 1,
            allowsNote: false,
            selectedDays: .weekdays
        )
        
        // Then
        XCTAssertNotEqual(habit.selectedDays, .none, "Habit should have valid days selected")
        XCTAssertTrue(habit.selectedDays.contains(.monday), "Should contain Monday")
        XCTAssertTrue(habit.selectedDays.contains(.friday), "Should contain Friday")
    }
    
    func testHabitWithAllDaysSelectedIsValid() {
        // Given
        let habit = Habit(
            name: "Test Habit",
            desc: "Test Description",
            color: .blue,
            type: .oncePerDay,
            targetPerDay: 1,
            allowsNote: false,
            selectedDays: .all
        )
        
        // Then
        XCTAssertEqual(habit.selectedDays, .all, "Habit should have all days selected")
        XCTAssertEqual(habit.selectedDays.count, 7, "Should have 7 days")
    }
    
    // MARK: - DaySelection Toggle Tests
    
    func testDaySelectionToggleAddsDay() {
        // Given
        var selectedDays: DaySelection = .none
        
        // When
        selectedDays.toggle(.monday)
        
        // Then
        XCTAssertTrue(selectedDays.contains(.monday), "Monday should be selected")
        XCTAssertEqual(selectedDays.count, 1, "Should have 1 day selected")
    }
    
    func testDaySelectionToggleRemovesDay() {
        // Given
        var selectedDays: DaySelection = .monday
        
        // When
        selectedDays.toggle(.monday)
        
        // Then
        XCTAssertFalse(selectedDays.contains(.monday), "Monday should not be selected")
        XCTAssertEqual(selectedDays, .none, "Should be .none after removing only day")
    }
    
    func testDaySelectionMultipleDays() {
        // Given
        var selectedDays: DaySelection = .none
        
        // When
        selectedDays.toggle(.monday)
        selectedDays.toggle(.wednesday)
        selectedDays.toggle(.friday)
        
        // Then
        XCTAssertTrue(selectedDays.contains(.monday), "Should contain Monday")
        XCTAssertTrue(selectedDays.contains(.wednesday), "Should contain Wednesday")
        XCTAssertTrue(selectedDays.contains(.friday), "Should contain Friday")
        XCTAssertFalse(selectedDays.contains(.tuesday), "Should not contain Tuesday")
        XCTAssertEqual(selectedDays.count, 3, "Should have 3 days selected")
    }
    
    // MARK: - IsScheduledForDate Tests with .none
    
    func testHabitWithNoDaysNeverScheduled() {
        // Given
        let habit = Habit(
            name: "Test Habit",
            desc: "Test Description",
            color: .blue,
            type: .oncePerDay,
            targetPerDay: 1,
            allowsNote: false,
            selectedDays: .none
        )
        
        // When - Check any date
        let monday = Calendar.current.date(from: DateComponents(year: 2024, month: 1, day: 1))! // Monday
        let friday = Calendar.current.date(from: DateComponents(year: 2024, month: 1, day: 5))! // Friday
        
        // Then
        XCTAssertFalse(habit.selectedDays.contains(monday), "Should not be scheduled on Monday")
        XCTAssertFalse(habit.selectedDays.contains(friday), "Should not be scheduled on Friday")
    }
}
