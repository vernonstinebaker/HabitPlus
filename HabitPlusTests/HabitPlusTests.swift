// Your imports remain the same
import XCTest
import SwiftUI
import SwiftData
@testable import HabitPlus

final class HabitTests: XCTestCase {
    // MARK: - Test Properties
    var modelContainer: ModelContainer!
    var modelContext: ModelContext!
    
    // MARK: - Setup and Teardown remain the same
    override func setUp() async throws {
        let schema = Schema([Habit.self])
        let modelConfiguration = ModelConfiguration(isStoredInMemoryOnly: true)
        modelContainer = try ModelContainer(for: schema, configurations: modelConfiguration)
        modelContext = ModelContext(modelContainer)
    }
    
    override func tearDown() async throws {
        modelContainer = nil
        modelContext = nil
    }
    
    // MARK: - Basic Tests
    func testHabitInitialization() throws {
        // Given test data
        let name = "Test Habit"
        let desc = "Test Description"
        let color = Color.blue
        let type = HabitType.oncePerDay
        let allowsNote = false
        
        // When
        let habit = createTestHabit(
            name: name,
            desc: desc,
            color: color,
            type: type,
            allowsNote: allowsNote
        )
        
        // Then - verify initial state
        XCTAssertEqual(habit.name, name)
        XCTAssertEqual(habit.desc, desc)
        XCTAssertEqual(habit.color, color.toHex() ?? "#000000")
        XCTAssertEqual(habit.type, type)
        XCTAssertEqual(habit.allowsNote, allowsNote)
        XCTAssertTrue(habit.history.isEmpty)
    }
    
    // MARK: - Entry Management Tests
    func testAddEntry() throws {
        // Given
        let habit = createTestHabit()
        let today = Date()
        
        // When
        habit.addEntry(date: today, completed: true)
        
        // Then
        let calendar = Calendar.current
        let entry = habit.history.first
        XCTAssertNotNil(entry)
        XCTAssertEqual(calendar.isDate(entry?.date ?? Date(), inSameDayAs: today), true)
        XCTAssertTrue(entry?.completed ?? false)
    }
    
    func testReplaceExistingEntry() throws {
        // Given
        let habit = createTestHabit()
        let today = Date()
        
        // When - add two entries for the same day
        habit.addEntry(date: today, completed: true)
        habit.addEntry(date: today, completed: false)
        
        // Then - should only have one entry and it should be false
        XCTAssertEqual(habit.history.count, 1)
        XCTAssertFalse(habit.history[0].completed)
    }
    
    func testHabitTypeMultipleTimesPerDay() throws {
        // Given
        let habit = createTestHabit(
            type: .multipleTimesPerDay(count: 2)
        )
        
        // When/Then - verify type
        if case let .multipleTimesPerDay(count) = habit.type {
            XCTAssertEqual(count, 2)
        } else {
            XCTFail("Expected multipleTimesPerDay type")
        }
    }
    
    // MARK: - Helper Methods
    private func createTestHabit(
        name: String = "Test Habit",
        desc: String = "Test Description",
        color: Color = .blue,
        type: HabitType = .oncePerDay,
        allowsNote: Bool = false,
        creationDate: Date = Date(timeIntervalSinceNow: -86400 * 30)  // 30 days ago by default
    ) -> Habit {
        let habit = Habit(
            name: name,
            desc: desc,
            color: color,
            type: type,
            targetPerDay: 1,
            allowsNote: allowsNote
        )
        habit.creationDate = creationDate
        return habit
    }
}

