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
    
    func testLongStreakWithMultipleBreaks() throws {
        // Given
        let habit = createTestHabit()
        let calendar = Calendar.current
        var date = calendar.date(byAdding: .month, value: -12, to: Date())! // Start a year ago
        
        // Create first streak (30 days)
        for _ in 0..<30 {
            habit.addEntry(date: date, completed: true)
            date = calendar.date(byAdding: .day, value: 1, to: date)!
        }
        
        // Skip 60 days
        date = calendar.date(byAdding: .day, value: 60, to: date)!
        
        // Create second streak (45 days)
        for _ in 0..<45 {
            habit.addEntry(date: date, completed: true)
            date = calendar.date(byAdding: .day, value: 1, to: date)!
        }
        
        // Skip 30 days
        date = calendar.date(byAdding: .day, value: 30, to: date)!
        
        // Create third streak (20 days)
        for _ in 0..<20 {
            habit.addEntry(date: date, completed: true)
            date = calendar.date(byAdding: .day, value: 1, to: date)!
        }
        
        // Then
        let longestStreak = HabitCalculator.getLongestStreak(for: habit)
        XCTAssertEqual(longestStreak?.length, 45) // Second streak should be longest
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

