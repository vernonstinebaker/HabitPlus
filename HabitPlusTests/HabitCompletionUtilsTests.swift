import XCTest
import SwiftUI
import SwiftData
@testable import HabitPlus

final class HabitCompletionUtilsTests: XCTestCase {
    var modelContainer: ModelContainer!
    var modelContext: ModelContext!
    var dateUtils: DateUtils!

    override func setUp() async throws {
        let schema = Schema([Habit.self, HabitEntry.self])
        let modelConfiguration = ModelConfiguration(isStoredInMemoryOnly: true)
        modelContainer = try ModelContainer(for: schema, configurations: modelConfiguration)
        modelContext = ModelContext(modelContainer)
        dateUtils = DateUtils.shared
    }

    override func tearDown() async throws {
        modelContainer = nil
        modelContext = nil
        dateUtils = nil
    }

    // MARK: - Toggle Completion Tests

    func testToggleCompletion_AddsEntryWhenNoneExist() {
        let habit = createTestHabit()
        let date = Date()
        
        HabitCompletionUtils.toggleCompletion(for: habit, on: date)
        
        XCTAssertEqual(habit.completion.count, 1)
        XCTAssertTrue(habit.completion.first?.completed ?? false)
    }

    func testToggleCompletion_RemovesEntryWhenOneExists() {
        let habit = createTestHabit()
        let date = Date()
        habit.completion.append(HabitEntry(date: date, completed: true))
        
        HabitCompletionUtils.toggleCompletion(for: habit, on: date)
        
        XCTAssertEqual(habit.completion.count, 0)
    }

    // MARK: - Increment Completion Tests

    func testIncrementCompletion_AddsEntryForMultipleTimesHabit() {
        let habit = createTestHabit(type: .multipleTimesPerDay(count: 3))
        let date = Date()
        
        HabitCompletionUtils.incrementCompletion(for: habit, on: date)
        
        XCTAssertEqual(habit.completion.count, 1)
    }

    func testIncrementCompletion_DoesNotAddEntryForSingleDayHabit() {
        let habit = createTestHabit(type: .oncePerDay)
        let date = Date()
        
        HabitCompletionUtils.incrementCompletion(for: habit, on: date)
        
        XCTAssertEqual(habit.completion.count, 0)
    }

    func testIncrementCompletion_DoesNotExceedTarget() {
        let habit = createTestHabit(type: .multipleTimesPerDay(count: 2))
        let date = Date()
        
        HabitCompletionUtils.incrementCompletion(for: habit, on: date)
        HabitCompletionUtils.incrementCompletion(for: habit, on: date)
        // This one should not be added
        HabitCompletionUtils.incrementCompletion(for: habit, on: date)
        
        XCTAssertEqual(habit.completion.count, 2)
    }

    // MARK: - Decrement Completion Tests

    func testDecrementCompletion_RemovesEntryForMultipleTimesHabit() {
        let habit = createTestHabit(type: .multipleTimesPerDay(count: 3))
        let date = Date()
        habit.completion.append(HabitEntry(date: date, completed: true))
        
        HabitCompletionUtils.decrementCompletion(for: habit, on: date)
        
        XCTAssertEqual(habit.completion.count, 0)
    }

    func testDecrementCompletion_DoesNothingForSingleDayHabit() {
        let habit = createTestHabit(type: .oncePerDay)
        let date = Date()
        habit.completion.append(HabitEntry(date: date, completed: true))
        
        HabitCompletionUtils.decrementCompletion(for: habit, on: date)
        
        XCTAssertEqual(habit.completion.count, 1)
    }

    func testDecrementCompletion_DoesNothingWhenNoEntriesExist() {
        let habit = createTestHabit(type: .multipleTimesPerDay(count: 3))
        let date = Date()
        
        HabitCompletionUtils.decrementCompletion(for: habit, on: date)
        
        XCTAssertEqual(habit.completion.count, 0)
    }
    
    // MARK: - Max Sequence Tests
    
    func testGetMaxSequence_WithConsecutiveDates() {
        let dates = [
            dateUtils.calendar.date(from: DateComponents(year: 2024, month: 1, day: 1))!,
            dateUtils.calendar.date(from: DateComponents(year: 2024, month: 1, day: 2))!,
            dateUtils.calendar.date(from: DateComponents(year: 2024, month: 1, day: 3))!
        ]
        
        let maxSequence = HabitCompletionUtils.getMaxSequence(from: dates, dateUtils: dateUtils)
        XCTAssertEqual(maxSequence, 3)
    }
    
    func testGetMaxSequence_WithGaps() {
        let dates = [
            dateUtils.calendar.date(from: DateComponents(year: 2024, month: 1, day: 1))!,
            dateUtils.calendar.date(from: DateComponents(year: 2024, month: 1, day: 2))!,
            dateUtils.calendar.date(from: DateComponents(year: 2024, month: 1, day: 4))!,
            dateUtils.calendar.date(from: DateComponents(year: 2024, month: 1, day: 5))!,
            dateUtils.calendar.date(from: DateComponents(year: 2024, month: 1, day: 6))!
        ]
        
        let maxSequence = HabitCompletionUtils.getMaxSequence(from: dates, dateUtils: dateUtils)
        XCTAssertEqual(maxSequence, 3)
    }
    
    func testGetMaxSequence_WithEmptyList() {
        let dates: [Date] = []
        let maxSequence = HabitCompletionUtils.getMaxSequence(from: dates, dateUtils: dateUtils)
        XCTAssertEqual(maxSequence, 0)
    }
    
    func testGetMaxSequence_WithSingleDate() {
        let dates = [dateUtils.calendar.date(from: DateComponents(year: 2024, month: 1, day: 1))!]
        let maxSequence = HabitCompletionUtils.getMaxSequence(from: dates, dateUtils: dateUtils)
        XCTAssertEqual(maxSequence, 1)
    }

    // MARK: - Helper
    
    private func createTestHabit(
        name: String = "Test Habit",
        desc: String = "Test Description",
        color: Color = .blue,
        type: HabitType = .oncePerDay,
        allowsNote: Bool = false,
        creationDate: Date = Date()
    ) -> Habit {
        var target: Int = 1
        if case let .multipleTimesPerDay(count) = type {
            target = count
        }
        
        let habit = Habit(
            name: name,
            desc: desc,
            color: color,
            type: type,
            targetPerDay: target,
            allowsNote: allowsNote
        )
        habit.creationDate = creationDate
        modelContext.insert(habit)
        return habit
    }
}
