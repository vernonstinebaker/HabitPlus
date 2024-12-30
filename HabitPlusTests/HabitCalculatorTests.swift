import XCTest
import SwiftUI
import SwiftData
@testable import HabitPlus

final class HabitCalculatorTests: XCTestCase {
    var modelContainer: ModelContainer!
    var modelContext: ModelContext!
    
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
    
    func testCurrentStreak() throws {
        let habit = createTestHabit()
        let today = Date()
        let yesterday = Calendar.current.date(byAdding: .day, value: -1, to: today)!
        
        habit.addCompletion(date: yesterday)
        habit.addCompletion(date: today)
        
        let streak = HabitCalculator.getCurrentStreak(for: habit)
        XCTAssertEqual(streak?.length, 2)
    }
    
    func testLongStreakWithBreaks() throws {
        let habit = createTestHabit()
        let now = Date()
        
        var date = Calendar.current.date(byAdding: .month, value: -6, to: now)!
        for _ in 0..<30 {
            habit.addCompletion(date: date)
            date = Calendar.current.date(byAdding: .day, value: 1, to: date)!
        }
        
        date = Calendar.current.date(byAdding: .day, value: 10, to: date)!
        
        for _ in 0..<45 {
            habit.addCompletion(date: date)
            date = Calendar.current.date(byAdding: .day, value: 1, to: date)!
        }
        
        let longestStreak = HabitCalculator.getLongestStreak(for: habit)
        XCTAssertEqual(longestStreak?.length, 45)
        
        let currentStreak = HabitCalculator.getCurrentStreak(for: habit)
        XCTAssertLessThan(currentStreak?.length ?? 0, 45)
    }
    
    func testEmptyHabitStreak() throws {
        let habit = createTestHabit()
        
        XCTAssertNil(HabitCalculator.getCurrentStreak(for: habit))
        XCTAssertNil(HabitCalculator.getLongestStreak(for: habit))
    }
    
    func testStreakWithSingleDayGap() throws {
        let habit = createTestHabit()
        let today = Date()
        let threeDaysAgo = Calendar.current.date(byAdding: .day, value: -3, to: today)!
        
        habit.addCompletion(date: threeDaysAgo)
        habit.addCompletion(date: today)
        
        let currentStreak = HabitCalculator.getCurrentStreak(for: habit)
        XCTAssertEqual(currentStreak?.length, 1)
    }
    
    func testCompletedDaysForMonthBoundaries() throws {
        let habit = createTestHabit()
        let now = Date()
        let currentYear = Calendar.current.component(.year, from: now)
        
        let previousMonth = Calendar.current.date(byAdding: .month, value: -1, to: now)!
        let prevYear = Calendar.current.component(.year, from: previousMonth)
        let prevMonth = Calendar.current.component(.month, from: previousMonth)
        
        habit.addCompletion(date: previousMonth)
        
        let currentMonthDays = HabitCalculator.getCompletedDaysForMonth(
            for: habit,
            year: currentYear,
            month: Calendar.current.component(.month, from: now)
        )
        XCTAssertEqual(currentMonthDays.count, 0)
        
        let previousMonthDays = HabitCalculator.getCompletedDaysForMonth(
            for: habit,
            year: prevYear,
            month: prevMonth
        )
        XCTAssertEqual(previousMonthDays.count, 1)
    }
    
    func testCompletedDaysForYearBoundaries() throws {
        let habit = createTestHabit()
        let now = Date()
        let currentYear = Calendar.current.component(.year, from: now)
        
        let previousYear = Calendar.current.date(byAdding: .year, value: -1, to: now)!
        let prevYear = Calendar.current.component(.year, from: previousYear)
        
        habit.addCompletion(date: previousYear)
        
        let currentYearDays = HabitCalculator.getCompletedDaysForYear(
            for: habit,
            year: currentYear
        )
        XCTAssertEqual(currentYearDays.count, 0)
        
        let previousYearDays = HabitCalculator.getCompletedDaysForYear(
            for: habit,
            year: prevYear
        )
        XCTAssertEqual(previousYearDays.count, 1)
    }
    
    func testCompletionPercentageForSinglePerDay() throws {
        let habit = createTestHabit(type: .oncePerDay)
        let today = Date()
        
        var percentage = HabitCalculator.getCompletionPercentage(for: habit, date: today)
        XCTAssertEqual(percentage, 0.0)
        
        habit.addCompletion(date: today)
        percentage = HabitCalculator.getCompletionPercentage(for: habit, date: today)
        XCTAssertEqual(percentage, 1.0)
    }
    
    func testCompletionPercentageForMultiplePerDay() throws {
        let habit = createTestHabit(type: .multipleTimesPerDay(count: 3))
        let today = Date()
        
        var percentage = HabitCalculator.getCompletionPercentage(for: habit, date: today)
        XCTAssertEqual(percentage, 0.0)
        
        habit.addCompletion(date: today)
        percentage = HabitCalculator.getCompletionPercentage(for: habit, date: today)
        XCTAssertEqual(percentage, 1.0/3.0, accuracy: 0.01)
        
        habit.addCompletion(date: today)
        percentage = HabitCalculator.getCompletionPercentage(for: habit, date: today)
        XCTAssertEqual(percentage, 2.0/3.0, accuracy: 0.01)
        
        habit.addCompletion(date: today)
        percentage = HabitCalculator.getCompletionPercentage(for: habit, date: today)
        XCTAssertEqual(percentage, 1.0)
    }
    
    func testCompletionPercentageForDifferentDays() throws {
        let habit = createTestHabit(type: .multipleTimesPerDay(count: 2))
        let today = Date()
        let yesterday = Calendar.current.date(byAdding: .day, value: -1, to: today)!
        
        habit.addCompletion(date: yesterday)
        habit.addCompletion(date: today)
        habit.addCompletion(date: today)
        
        XCTAssertEqual(HabitCalculator.getCompletionPercentage(for: habit, date: yesterday), 0.5)
        XCTAssertEqual(HabitCalculator.getCompletionPercentage(for: habit, date: today), 1.0)
    }
    
    func testSinglePerDayHabitCompletion() throws {
        let habit = createTestHabit(type: .oncePerDay)
        let today = Date()
        
        XCTAssertFalse(HabitCalculator.isCompleted(habit, for: today))
        
        habit.addCompletion(date: today)
        XCTAssertTrue(HabitCalculator.isCompleted(habit, for: today))
    }
    
    func testMultiplePerDayHabitCompletion() throws {
        let habit = createTestHabit(type: .multipleTimesPerDay(count: 3))
        let today = Date()
        
        XCTAssertFalse(HabitCalculator.isCompleted(habit, for: today))
        
        habit.addCompletion(date: today)
        XCTAssertFalse(HabitCalculator.isCompleted(habit, for: today))
        XCTAssertEqual(HabitCalculator.getCompletionPercentage(for: habit, date: today), 1.0/3.0, accuracy: 0.01)
        
        habit.addCompletion(date: today)
        XCTAssertFalse(HabitCalculator.isCompleted(habit, for: today))
        XCTAssertEqual(HabitCalculator.getCompletionPercentage(for: habit, date: today), 2.0/3.0, accuracy: 0.01)
        
        habit.addCompletion(date: today)
        XCTAssertTrue(HabitCalculator.isCompleted(habit, for: today))
        XCTAssertEqual(HabitCalculator.getCompletionPercentage(for: habit, date: today), 1.0)
        }
    
    private func createTestHabit(
        name: String = "Test Habit",
        desc: String = "Test Description",
        color: Color = .blue,
        type: HabitType = .oncePerDay,
        allowsNote: Bool = false,
        creationDate: Date = Date(timeIntervalSinceNow: -86400 * 30)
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

