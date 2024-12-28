import XCTest
import SwiftUI
import SwiftData
@testable import HabitPlus

final class HabitCalculatorTests: XCTestCase {
    // MARK: - Test Properties
    var modelContainer: ModelContainer!
    var modelContext: ModelContext!
    
    // MARK: - Setup and Teardown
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
    
    // MARK: - Streak Tests
    func testCurrentStreak() throws {
        // Given
        let habit = createTestHabit()
        let calendar = Calendar.current
        let today = Date()
        let yesterday = calendar.date(byAdding: .day, value: -1, to: today)!
        
        // When
        habit.addEntry(date: yesterday, completed: true)
        habit.addEntry(date: today, completed: true)
        
        // Then
        let streak = HabitCalculator.getCurrentStreak(for: habit)
        XCTAssertEqual(streak?.length, 2)
    }
    
    func testLongStreakWithBreaks() throws {
        // Given
        let habit = createTestHabit()
        let calendar = Calendar.current
        let now = Date()
        
        // Create first streak (30 days)
        var date = calendar.date(byAdding: .month, value: -6, to: now)! // Start 6 months ago
        for _ in 0..<30 {
            habit.addEntry(date: date, completed: true)
            date = calendar.date(byAdding: .day, value: 1, to: date)!
        }
        
        // Skip some days to break the streak
        date = calendar.date(byAdding: .day, value: 10, to: date)!
        
        // Create second streak (45 days)
        for _ in 0..<45 {
            habit.addEntry(date: date, completed: true)
            date = calendar.date(byAdding: .day, value: 1, to: date)!
        }
        
        // Then
        let longestStreak = HabitCalculator.getLongestStreak(for: habit)
        XCTAssertEqual(longestStreak?.length, 45) // Second streak should be longest
        
        let currentStreak = HabitCalculator.getCurrentStreak(for: habit)
        XCTAssertLessThan(currentStreak?.length ?? 0, 45) // Current streak should be less than longest
    }
    
    // MARK: - Calendar Tests
    func testGetCompletedDaysForMonth() throws {\
