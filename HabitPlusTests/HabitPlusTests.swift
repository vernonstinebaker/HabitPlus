import XCTest
import SwiftUI
import SwiftData
@testable import HabitPlus

final class HabitTests: XCTestCase {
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
    
    // MARK: - Basic Tests
    func testHabitInitialization() throws {
        // Given test data
        let name = "Test Habit"
        let desc = "Test Description"
        let color = Color.blue
        let type = HabitType.oncePerDay
        let targetPerDay = 1
        let allowsNote = false
        
        // When
        let habit = createTestHabit(
            name: name,
            desc: desc,
            color: color,
            type: type,
            targetPerDay: targetPerDay,
            allowsNote: allowsNote
        )
        
        // Then - verify initial state
        XCTAssertEqual(habit.name, name)
        XCTAssertEqual(habit.desc, desc)
        XCTAssertEqual(habit.color, color.toHex() ?? "#000000")
        XCTAssertEqual(habit.type, type)
        XCTAssertEqual(habit.targetPerDay, targetPerDay)
        XCTAssertEqual(habit.allowsNote, allowsNote)
        XCTAssertTrue(habit.completions.isEmpty)
        XCTAssertEqual(habit.currentStreak, 0)
        XCTAssertEqual(habit.longestStreak, 0)
        XCTAssertNil(habit.deletionDate)
    }
    
    // MARK: - Completion Tests
    func testSingleCompletion() throws {
        // Given
        let calendar = Calendar.current
        let today = Date()
        let past = calendar.date(byAdding: .day, value: -30, to: today)!
        let habit = createTestHabit(creationDate: past)
        
        // When
        try habit.updateCompletionForDate(today, count: 1)
        
        // Then - verify single completion
        XCTAssertEqual(habit.completionCountForDate(today), 1)
        XCTAssertEqual(habit.currentStreak, 1)
        XCTAssertEqual(habit.longestStreak, 1)
    }
    
    func testMultipleDayStreakInOrder() throws {
        // Given
        let calendar = Calendar.current
        let today = Date()
        let yesterday = calendar.date(byAdding: .day, value: -1, to: today)!
        let past = calendar.date(byAdding: .day, value: -30, to: today)!
        let habit = createTestHabit(creationDate: past)
        
        // When - complete in chronological order
        try habit.updateCompletionForDate(yesterday, count: 1)
        try habit.updateCompletionForDate(today, count: 1)
        
        // Then - verify two day streak
        XCTAssertEqual(habit.currentStreak, 2)
        XCTAssertEqual(habit.longestStreak, 2)
    }
    
    func testStreakWithGap() throws {
        // Given
        let calendar = Calendar.current
        let today = Date()
        let twoDaysAgo = calendar.date(byAdding: .day, value: -2, to: today)!
        let past = calendar.date(byAdding: .day, value: -30, to: today)!
        let habit = createTestHabit(creationDate: past)
        
        // When - complete with a gap
        try habit.updateCompletionForDate(twoDaysAgo, count: 1)
        try habit.updateCompletionForDate(today, count: 1)
        
        // Then - streak should only count today
        XCTAssertEqual(habit.currentStreak, 1)
        XCTAssertEqual(habit.longestStreak, 1)
    }
    
    func testBreakingStreak() throws {
        // Given
        let calendar = Calendar.current
        let today = Date()
        let yesterday = calendar.date(byAdding: .day, value: -1, to: today)!
        let past = calendar.date(byAdding: .day, value: -30, to: today)!
        let habit = createTestHabit(creationDate: past)
        
        // When - establish streak
        try habit.updateCompletionForDate(yesterday, count: 1)
        try habit.updateCompletionForDate(today, count: 1)
        
        // Then - verify streak established
        XCTAssertEqual(habit.currentStreak, 2)
        XCTAssertEqual(habit.longestStreak, 2)
        
        // When - break streak
        try habit.updateCompletionForDate(today, count: 0)
        
        // Then - verify streak broken but longest remains
        XCTAssertEqual(habit.currentStreak, 1)
        XCTAssertEqual(habit.longestStreak, 2)
    }
    
    func testMultipleTargetStreak() throws {
        // Given
        let calendar = Calendar.current
        let today = Date()
        let past = calendar.date(byAdding: .day, value: -30, to: today)!
        let habit = createTestHabit(
            type: .multiplePerDay,
            targetPerDay: 3,
            creationDate: past
        )
        
        // When - partial completion
        try habit.updateCompletionForDate(today, count: 2)
        
        // Then - no streak for partial completion
        XCTAssertEqual(habit.currentStreak, 0)
        
        // When - complete target
        try habit.updateCompletionForDate(today, count: 3)
        
        // Then - streak starts
        XCTAssertEqual(habit.currentStreak, 1)
    }
    
    func testLongStreakWithBreak() throws {
        // Given
        let calendar = Calendar.current
        let today = Date()
        let habit = createTestHabit(creationDate: calendar.date(byAdding: .day, value: -50, to: today)!)
        
        // Create first streak of 40 days
        // Start from 47 days ago (to account for the break) and complete for 40 days
        var currentDate = calendar.date(byAdding: .day, value: -47, to: today)!
        for _ in 0..<40 {
            try habit.updateCompletionForDate(currentDate, count: 1)
            currentDate = calendar.date(byAdding: .day, value: 1, to: currentDate)!
        }
        
        // Verify first streak
        XCTAssertEqual(habit.longestStreak, 40)
        
        // Skip a day to break the streak
        currentDate = calendar.date(byAdding: .day, value: 1, to: currentDate)!
        
        // Create new streak of 7 days leading to today
        currentDate = calendar.date(byAdding: .day, value: -6, to: today)!
        for _ in 0..<7 {
            try habit.updateCompletionForDate(currentDate, count: 1)
            currentDate = calendar.date(byAdding: .day, value: 1, to: currentDate)!
        }
        
        // Verify final state
        XCTAssertEqual(habit.currentStreak, 7)     // Current streak should be 7 days
        XCTAssertEqual(habit.longestStreak, 40)    // Longest streak should still be 40 days
    }
    
    // MARK: - Error Tests
    func testCompletionBeforeCreationDate() throws {
        // Given
        let calendar = Calendar.current
        let today = Date()
        let habit = createTestHabit(creationDate: today)
        let yesterday = calendar.date(byAdding: .day, value: -1, to: today)!
        
        // When/Then - should throw dateBeforeCreation error
        XCTAssertThrowsError(try habit.updateCompletionForDate(yesterday, count: 1)) { error in
            XCTAssertEqual(error as? HabitError, .dateBeforeCreation)
        }
    }
    
    func testCompletionAfterDeletion() throws {
        // Given
        let calendar = Calendar.current
        let today = Date()
        let tomorrow = calendar.date(byAdding: .day, value: 1, to: today)!
        let habit = createTestHabit(creationDate: calendar.date(byAdding: .day, value: -10, to: today)!)
        
        // When - delete habit
        habit.deletionDate = today
        
        // Then - should throw habitInactive error
        XCTAssertThrowsError(try habit.updateCompletionForDate(tomorrow, count: 1)) { error in
            XCTAssertEqual(error as? HabitError, .habitInactive)
        }
    }
    
    func testDeletionDatePreservesCompletions() throws {
        // Given
        let calendar = Calendar.current
        let today = Date()
        let tomorrow = calendar.date(byAdding: .day, value: 1, to: today)!
        let yesterday = calendar.date(byAdding: .day, value: -1, to: today)!
        let habit = createTestHabit(creationDate: calendar.date(byAdding: .day, value: -10, to: today)!)
        
        // When - complete habit and then delete
        try habit.updateCompletionForDate(yesterday, count: 1)
        try habit.updateCompletionForDate(today, count: 1)
        habit.deletionDate = tomorrow
        
        // Then - completions should still be accessible
        XCTAssertEqual(habit.completionCountForDate(yesterday), 1)
        XCTAssertEqual(habit.completionCountForDate(today), 1)
        XCTAssertEqual(habit.currentStreak, 2)
    }
    
    func testTargetValidation() throws {
        // Given
        let today = Date()
        let habit = createTestHabit(type: .multiplePerDay, targetPerDay: 3)
        
        // When/Then - verify partial completion doesn't count for streak
        try habit.updateCompletionForDate(today, count: 2)
        XCTAssertEqual(habit.currentStreak, 0)
        
        // When/Then - verify meeting target counts for streak
        try habit.updateCompletionForDate(today, count: 3)
        XCTAssertEqual(habit.currentStreak, 1)
        
        // When/Then - verify exceeding target still counts
        try habit.updateCompletionForDate(today, count: 4)
        XCTAssertEqual(habit.currentStreak, 1)
    }
    
    // MARK: - Helper Methods
    private func createTestHabit(
        name: String = "Test Habit",
        desc: String = "Test Description",
        color: Color = .blue,
        type: HabitType = .oncePerDay,
        targetPerDay: Int = 1,
        allowsNote: Bool = false,
        creationDate: Date = Date(timeIntervalSinceNow: -86400 * 30)  // 30 days ago by default
    ) -> Habit {
        let habit = Habit(
            name: name,
            desc: desc,
            color: color,
            type: type,
            targetPerDay: targetPerDay,
            allowsNote: allowsNote
        )
        habit.creationDate = creationDate
        return habit
    }
}

