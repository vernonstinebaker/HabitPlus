// Your imports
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
    
    // MARK: - Basic Streak Tests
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
    
    // MARK: - Streak Edge Cases
    func testEmptyHabitStreak() throws {
        // Given
        let habit = createTestHabit()
        
        // Then
        XCTAssertNil(HabitCalculator.getCurrentStreak(for: habit))
        XCTAssertNil(HabitCalculator.getLongestStreak(for: habit))
    }
    
    func testStreakWithSingleDayGap() throws {
        // Given
        let habit = createTestHabit()
        let calendar = Calendar.current
        let today = Date()
        let threeDaysAgo = calendar.date(byAdding: .day, value: -3, to: today)!
        
        // When - create streak with one day gap
        habit.addEntry(date: threeDaysAgo, completed: true)
        habit.addEntry(date: today, completed: true)
        
        // Then - should not count as streak
        let currentStreak = HabitCalculator.getCurrentStreak(for: habit)
        XCTAssertEqual(currentStreak?.length, 1)
    }
    
    // MARK: - Calendar Boundary Tests
    func testCompletedDaysForMonthBoundaries() throws {
        // Given
        let habit = createTestHabit()
        let calendar = Calendar.current
        let now = Date()
        let currentYear = calendar.component(.year, from: now)
        
        // Test previous month
        let previousMonth = calendar.date(byAdding: .month, value: -1, to: now)!
        let prevYear = calendar.component(.year, from: previousMonth)
        let prevMonth = calendar.component(.month, from: previousMonth)
        
        habit.addEntry(date: previousMonth, completed: true)
        
        // When/Then - should not appear in current month
        let currentMonthDays = HabitCalculator.getCompletedDaysForMonth(
            for: habit,
            year: currentYear,
            month: calendar.component(.month, from: now)
        )
        XCTAssertEqual(currentMonthDays.count, 0)
        
        // When/Then - should appear in previous month
        let previousMonthDays = HabitCalculator.getCompletedDaysForMonth(
            for: habit,
            year: prevYear,
            month: prevMonth
        )
        XCTAssertEqual(previousMonthDays.count, 1)
    }
    
    func testCompletedDaysForYearBoundaries() throws {
        // Given
        let habit = createTestHabit()
        let calendar = Calendar.current
        let now = Date()
        let currentYear = calendar.component(.year, from: now)
        
        // Test previous year
        let previousYear = calendar.date(byAdding: .year, value: -1, to: now)!
        let prevYear = calendar.component(.year, from: previousYear)
        
        habit.addEntry(date: previousYear, completed: true)
        
        // When/Then - should not appear in current year
        let currentYearDays = HabitCalculator.getCompletedDaysForYear(
            for: habit,
            year: currentYear
        )
        XCTAssertEqual(currentYearDays.count, 0)
        
        // When/Then - should appear in previous year
        let previousYearDays = HabitCalculator.getCompletedDaysForYear(
            for: habit,
            year: prevYear
        )
        XCTAssertEqual(previousYearDays.count, 1)
    }
    
    // MARK: - Completion Percentage Tests
    func testCompletionPercentageForSinglePerDay() throws {
        // Given
        let habit = createTestHabit(type: .oncePerDay)
        let today = Date()
        
        // When - not completed
        var percentage = HabitCalculator.getCompletionPercentage(for: habit, date: today)
        XCTAssertEqual(percentage, 0.0)
        
        // When - completed
        habit.addEntry(date: today, completed: true)
        percentage = HabitCalculator.getCompletionPercentage(for: habit, date: today)
        XCTAssertEqual(percentage, 1.0)
    }
    
    func testCompletionPercentageForMultiplePerDay() throws {
        // Given
        let habit = createTestHabit(type: .multipleTimesPerDay(count: 3))
        let today = Date()
        
        // When - no completions
        var percentage = HabitCalculator.getCompletionPercentage(for: habit, date: today)
        XCTAssertEqual(percentage, 0.0)
        
        // When - one completion (33%)
        habit.addEntry(date: today, completed: true)
        percentage = HabitCalculator.getCompletionPercentage(for: habit, date: today)
        XCTAssertEqual(percentage, 1.0/3.0, accuracy: 0.01)
        
        // When - two completions (66%)
        habit.addEntry(date: today, completed: true)
        percentage = HabitCalculator.getCompletionPercentage(for: habit, date: today)
        XCTAssertEqual(percentage, 2.0/3.0, accuracy: 0.01)
        
        // When - fully completed (100%)
        habit.addEntry(date: today, completed: true)
        percentage = HabitCalculator.getCompletionPercentage(for: habit, date: today)
        XCTAssertEqual(percentage, 1.0)
    }
    
    func testCompletionPercentageForDifferentDays() throws {
        // Given
        let habit = createTestHabit(type: .multipleTimesPerDay(count: 2))
        let calendar = Calendar.current
        let today = Date()
        let yesterday = calendar.date(byAdding: .day, value: -1, to: today)!
        
        // When - complete different days
        habit.addEntry(date: yesterday, completed: true) // 50% for yesterday
        habit.addEntry(date: today, completed: true)    // 50% for today
        habit.addEntry(date: today, completed: true)    // 100% for today
        
        // Then
        XCTAssertEqual(HabitCalculator.getCompletionPercentage(for: habit, date: yesterday), 0.5)
        XCTAssertEqual(HabitCalculator.getCompletionPercentage(for: habit, date: today), 1.0)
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

// End of file. No additional code.
