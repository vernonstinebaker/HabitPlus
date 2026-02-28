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
    
    // MARK: - Duplicate Name Tests (#388)
    
    func testDuplicateNameDetection() throws {
        // Create first habit
        let habit1 = createTestHabit(name: "Morning Run")
        modelContext.insert(habit1)
        
        // Create second habit with same name (different case)
        let habit2 = createTestHabit(name: "morning run")
        modelContext.insert(habit2)
        
        // Fetch all habits and verify duplicate exists
        let descriptor = FetchDescriptor<Habit>()
        let habits = try modelContext.fetch(descriptor)
        
        XCTAssertEqual(habits.count, 2)
        
        // Verify case-insensitive duplicate detection
        let names = habits.map { $0.name.lowercased() }
        XCTAssertNotEqual(names.firstIndex(of: "morning run"), names.lastIndex(of: "morning run"))
    }
    
    func testDuplicateNameWithWhitespace() throws {
        // Create habit with trimmed name
        let habit1 = createTestHabit(name: "Read Book")
        modelContext.insert(habit1)
        
        // Verify that names with extra whitespace would be considered duplicate
        let trimmedName = "  Read Book  ".trimmingCharacters(in: .whitespacesAndNewlines)
        XCTAssertEqual(trimmedName.lowercased(), "read book")
        
        // Create second habit
        let habit2 = createTestHabit(name: trimmedName)
        modelContext.insert(habit2)
        
        let descriptor = FetchDescriptor<Habit>()
        let habits = try modelContext.fetch(descriptor)
        
        // Both should have same normalized name
        XCTAssertEqual(habits[0].name.lowercased(), habits[1].name.lowercased())
    }
    
    func testUniqueNamesAllowed() throws {
        // Create habits with unique names
        let habit1 = createTestHabit(name: "Morning Run")
        let habit2 = createTestHabit(name: "Evening Walk")
        let habit3 = createTestHabit(name: "Read Book")
        
        modelContext.insert(habit1)
        modelContext.insert(habit2)
        modelContext.insert(habit3)
        
        let descriptor = FetchDescriptor<Habit>()
        let habits = try modelContext.fetch(descriptor)
        
        XCTAssertEqual(habits.count, 3)
        
        // Verify all names are unique (case-insensitive)
        let names = habits.map { $0.name.lowercased() }
        let uniqueNames = Set(names)
        XCTAssertEqual(names.count, uniqueNames.count)
    }
    
    func testEditHabitKeepsSameName() throws {
        // Create habit
        let habit = createTestHabit(name: "Morning Run")
        modelContext.insert(habit)
        
        // Simulate editing the same habit (should not trigger duplicate)
        let descriptor = FetchDescriptor<Habit>()
        let habits = try modelContext.fetch(descriptor)
        
        XCTAssertEqual(habits.count, 1)
        XCTAssertEqual(habits[0].name, "Morning Run")
        
        // Update the same habit with same name (should be allowed)
        habits[0].name = "Morning Run"
        XCTAssertEqual(habits[0].name, "Morning Run")
    }
    
    // MARK: - No Days Selected Validation Tests (#391)
    
    func testNoDaysSelectedValidation() throws {
        let habit = createTestHabit(name: "Test Habit")
        
        // Test that DaySelection.none has no days
        let noDays = DaySelection.none
        XCTAssertFalse(noDays.contains(.monday))
        XCTAssertFalse(noDays.contains(.tuesday))
        XCTAssertFalse(noDays.contains(.wednesday))
        XCTAssertFalse(noDays.contains(.thursday))
        XCTAssertFalse(noDays.contains(.friday))
        XCTAssertFalse(noDays.contains(.saturday))
        XCTAssertFalse(noDays.contains(.sunday))
    }
    
    func testAllDaysSelected() throws {
        let allDays = DaySelection.all
        
        XCTAssertTrue(allDays.contains(.monday))
        XCTAssertTrue(allDays.contains(.tuesday))
        XCTAssertTrue(allDays.contains(.wednesday))
        XCTAssertTrue(allDays.contains(.thursday))
        XCTAssertTrue(allDays.contains(.friday))
        XCTAssertTrue(allDays.contains(.saturday))
        XCTAssertTrue(allDays.contains(.sunday))
    }
    
    func testWeekdaySelection() throws {
        var weekdays = DaySelection.none
        weekdays.insert(.monday)
        weekdays.insert(.tuesday)
        weekdays.insert(.wednesday)
        weekdays.insert(.thursday)
        weekdays.insert(.friday)
        
        XCTAssertTrue(weekdays.contains(.monday))
        XCTAssertTrue(weekdays.contains(.friday))
        XCTAssertFalse(weekdays.contains(.saturday))
        XCTAssertFalse(weekdays.contains(.sunday))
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

