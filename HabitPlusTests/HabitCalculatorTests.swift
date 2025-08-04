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
    
    // MARK: - Current Streak Tests
    
    func testCurrentStreak_WithTodayAndYesterday() throws {
        let habit = createTestHabit()
        let today = Date()
        let yesterday = Calendar.current.date(byAdding: .day, value: -1, to: today)!
        
        habit.addCompletion(date: yesterday)
        habit.addCompletion(date: today)
        
        let streak = HabitCalculator.getCurrentStreak(for: habit)
        XCTAssertEqual(streak, 2)
    }
    
    func testCurrentStreak_OnlyToday() throws {
        let habit = createTestHabit()
        let today = Date()
        
        habit.addCompletion(date: today)
        
        let streak = HabitCalculator.getCurrentStreak(for: habit)
        XCTAssertEqual(streak, 1)
    }
    
    func testCurrentStreak_OnlyYesterday() throws {
        let habit = createTestHabit()
        let today = Date()
        let yesterday = Calendar.current.date(byAdding: .day, value: -1, to: today)!
        
        habit.addCompletion(date: yesterday)
        
        let streak = HabitCalculator.getCurrentStreak(for: habit)
        XCTAssertEqual(streak, 1)
    }
    
    func testCurrentStreak_WithGap() throws {
        let habit = createTestHabit()
        let today = Date()
        let twoDaysAgo = Calendar.current.date(byAdding: .day, value: -2, to: today)!
        
        habit.addCompletion(date: twoDaysAgo)
        habit.addCompletion(date: today)
        
        let streak = HabitCalculator.getCurrentStreak(for: habit)
        XCTAssertEqual(streak, 1, "Streak should be 1 because there is a gap.")
    }
    
    func testCurrentStreak_Empty() throws {
        let habit = createTestHabit()
        let streak = HabitCalculator.getCurrentStreak(for: habit)
        XCTAssertEqual(streak, 0)
    }
    
    func testCurrentStreak_MultiCompletion_Full() throws {
        let habit = createTestHabit(type: .multipleTimesPerDay(count: 3))
        let today = Date()
        let yesterday = Calendar.current.date(byAdding: .day, value: -1, to: today)!
        
        // 3/3 completions for yesterday and today
        for _ in 0..<3 {
            habit.addCompletion(date: yesterday)
            habit.addCompletion(date: today)
        }
        
        let streak = HabitCalculator.getCurrentStreak(for: habit)
        XCTAssertEqual(streak, 2)
    }
    
    func testCurrentStreak_MultiCompletion_Partial() throws {
        let habit = createTestHabit(type: .multipleTimesPerDay(count: 3))
        let today = Date()
        let yesterday = Calendar.current.date(byAdding: .day, value: -1, to: today)!
        
        // 3/3 for yesterday, but only 2/3 for today
        for _ in 0..<3 {
            habit.addCompletion(date: yesterday)
        }
        for _ in 0..<2 {
            habit.addCompletion(date: today)
        }
        
        let streak = HabitCalculator.getCurrentStreak(for: habit)
        XCTAssertEqual(streak, 1, "Current streak should only count fully completed days.")
    }
    
    // MARK: - Longest Streak Tests
    
    func testLongestStreak_SingleBlock() throws {
        let habit = createTestHabit()
        var date = Date()
        for _ in 0..<10 {
            habit.addCompletion(date: date)
            date = Calendar.current.date(byAdding: .day, value: -1, to: date)!
        }
        
        let streak = HabitCalculator.getLongestStreak(for: habit)
        XCTAssertEqual(streak, 10)
    }
    
    func testLongestStreak_TwoBlocks() throws {
        let habit = createTestHabit()
        var date = Date()
        
        // Create a streak of 5
        for _ in 0..<5 {
            habit.addCompletion(date: date)
            date = Calendar.current.date(byAdding: .day, value: -1, to: date)!
        }
        
        // Create a gap
        date = Calendar.current.date(byAdding: .day, value: -5, to: date)!
        
        // Create a streak of 10
        for _ in 0..<10 {
            habit.addCompletion(date: date)
            date = Calendar.current.date(byAdding: .day, value: -1, to: date)!
        }
        
        let streak = HabitCalculator.getLongestStreak(for: habit)
        XCTAssertEqual(streak, 10)
    }
    
    func testLongestStreak_Empty() throws {
        let habit = createTestHabit()
        let streak = HabitCalculator.getLongestStreak(for: habit)
        XCTAssertEqual(streak, 0)
    }
    
    func testLongestStreak_MultiCompletion_Full() throws {
        let habit = createTestHabit(type: .multipleTimesPerDay(count: 2))
        var date = Date()
        
        // Create a streak of 7 fully completed days
        for _ in 0..<7 {
            habit.addCompletion(date: date)
            habit.addCompletion(date: date)
            date = Calendar.current.date(byAdding: .day, value: -1, to: date)!
        }
        
        let streak = HabitCalculator.getLongestStreak(for: habit)
        XCTAssertEqual(streak, 7)
    }
    
    func testLongestStreak_MultiCompletion_WithPartials() throws {
        let habit = createTestHabit(type: .multipleTimesPerDay(count: 3))
        var date = Date()
        
        // 5 day streak
        for _ in 0..<5 {
            habit.addCompletion(date: date); habit.addCompletion(date: date); habit.addCompletion(date: date)
            date = Calendar.current.date(byAdding: .day, value: -1, to: date)!
        }
        
        // Gap with partial completion
        habit.addCompletion(date: date)
        date = Calendar.current.date(byAdding: .day, value: -1, to: date)!
        
        // 3 day streak
        for _ in 0..<3 {
            habit.addCompletion(date: date); habit.addCompletion(date: date); habit.addCompletion(date: date)
            date = Calendar.current.date(byAdding: .day, value: -1, to: date)!
        }
        
        let streak = HabitCalculator.getLongestStreak(for: habit)
        XCTAssertEqual(streak, 5, "Longest streak should not include days with partial completions.")
    }
    
    // MARK: - Days Completed Tests
    
    func testCompletedDaysForMonth_OncePerDay() throws {
        let habit = createTestHabit()
        let (year, month) = (2025, 1)
        
        // Add 5 completions in January 2025
        for day in 1...5 {
            let date = dateFrom(year: year, month: month, day: day)
            habit.addCompletion(date: date)
        }
        // Add one completion in another month
        habit.addCompletion(date: dateFrom(year: 2025, month: 2, day: 1))
        
        let completedDays = HabitCalculator.getCompletedDaysForMonth(for: habit, year: year, month: month)
        XCTAssertEqual(completedDays.count, 5)
    }
    
    func testCompletedDaysForMonth_MultiCompletion() throws {
        let habit = createTestHabit(type: .multipleTimesPerDay(count: 3))
        let (year, month) = (2025, 1)
        
        // Day 1: 3/3 completions
        let day1 = dateFrom(year: year, month: month, day: 1)
        habit.addCompletion(date: day1); habit.addCompletion(date: day1); habit.addCompletion(date: day1)
        
        // Day 2: 2/3 completions (partial)
        let day2 = dateFrom(year: year, month: month, day: 2)
        habit.addCompletion(date: day2); habit.addCompletion(date: day2)
        
        // Day 3: 3/3 completions
        let day3 = dateFrom(year: year, month: month, day: 3)
        habit.addCompletion(date: day3); habit.addCompletion(date: day3); habit.addCompletion(date: day3)
        
        let completedDays = HabitCalculator.getCompletedDaysForMonth(for: habit, year: year, month: month)
        XCTAssertEqual(completedDays.count, 2, "Should only count days where the target was met.")
    }
    
    // MARK: - Test Helper
    
    private func createTestHabit(
        name: String = "Test Habit",
        desc: String = "Test Description",
        color: Color = .blue,
        type: HabitType = .oncePerDay,
        allowsNote: Bool = false
    ) -> Habit {
        let habit = Habit(
            name: name,
            desc: desc,
            color: color,
            type: type,
            targetPerDay: {
                if case .multipleTimesPerDay(let count) = type {
                    return count
                }
                return 1
            }(),
            allowsNote: allowsNote
        )
        return habit
    }
    
    private func dateFrom(year: Int, month: Int, day: Int) -> Date {
        return Calendar.current.date(from: DateComponents(year: year, month: month, day: day))!
    }
}
