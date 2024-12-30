import XCTest
import SwiftUI
import SwiftData
@testable import HabitPlus

final class HabitTests: XCTestCase {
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
    
    func testHabitInitialization() throws {
        let name = "Test Habit"
        let desc = "Test Description"
        let color = Color.blue
        let type = HabitType.oncePerDay
        let allowsNote = false
        
        let habit = createTestHabit(
            name: name,
            desc: desc,
            color: color,
            type: type,
            allowsNote: allowsNote
        )
        
        XCTAssertEqual(habit.name, name)
        XCTAssertEqual(habit.desc, desc)
        XCTAssertEqual(habit.color, color.toHex() ?? "#000000")
        XCTAssertEqual(habit.type, type)
        XCTAssertEqual(habit.allowsNote, allowsNote)
        XCTAssertTrue(habit.completion.isEmpty)
    }
    
    func testAddAndRemoveSingleCompletion() throws {
        let habit = createTestHabit()
        let today = Date()
        
        habit.addCompletion(date: today)
        XCTAssertTrue(HabitCalculator.isCompleted(habit, for: today))
        
        habit.removeCompletion(date: today)
        XCTAssertFalse(HabitCalculator.isCompleted(habit, for: today))
        XCTAssertTrue(habit.completion.isEmpty)
    }
    
    func testMultipleCompletionsPerDay() throws {
        let habit = createTestHabit(type: .multipleTimesPerDay(count: 3))
        let today = Date()
        
        XCTAssertFalse(HabitCalculator.isCompleted(habit, for: today))
        
        habit.addCompletion(date: today)
        XCTAssertFalse(HabitCalculator.isCompleted(habit, for: today))
        XCTAssertEqual(habit.completion.count, 1)
        
        habit.addCompletion(date: today)
        XCTAssertFalse(HabitCalculator.isCompleted(habit, for: today))
        XCTAssertEqual(habit.completion.count, 2)
        
        habit.addCompletion(date: today)
        XCTAssertTrue(HabitCalculator.isCompleted(habit, for: today))
        XCTAssertEqual(habit.completion.count, 3)
        
        habit.removeCompletion(date: today)
        XCTAssertFalse(HabitCalculator.isCompleted(habit, for: today))
        XCTAssertEqual(habit.completion.count, 2)
    }
    
    func testHabitTypeMultipleTimesPerDay() throws {
        let habit = createTestHabit(
            type: .multipleTimesPerDay(count: 2)
        )
        
        if case let .multipleTimesPerDay(count) = habit.type {
            XCTAssertEqual(count, 2)
        } else {
            XCTFail("Expected multipleTimesPerDay type")
        }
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

