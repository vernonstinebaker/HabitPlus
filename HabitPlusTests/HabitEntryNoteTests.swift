import XCTest
import SwiftData
@testable import HabitPlus

@MainActor
final class HabitEntryNoteTests: XCTestCase {
    var modelContainer: ModelContainer!
    var modelContext: ModelContext!
    
    override func setUp() async throws {
        let schema = Schema([Habit.self, HabitEntry.self])
        let modelConfiguration = ModelConfiguration(isStoredInMemoryOnly: true)
        modelContainer = try ModelContainer(for: schema, configurations: modelConfiguration)
        modelContext = ModelContext(modelContainer)
    }
    
    override func tearDown() async throws {
        modelContainer = nil
        modelContext = nil
    }
    
    // MARK: - HabitEntry Note Tests
    
    func testHabitEntryInitializationWithNote() {
        let date = Date()
        let note = "Great workout today!"
        let entry = HabitEntry(date: date, completed: true, note: note)
        
        XCTAssertEqual(entry.date, date)
        XCTAssertTrue(entry.completed)
        XCTAssertEqual(entry.note, note)
    }
    
    func testHabitEntryInitializationWithoutNote() {
        let date = Date()
        let entry = HabitEntry(date: date, completed: true)
        
        XCTAssertEqual(entry.date, date)
        XCTAssertTrue(entry.completed)
        XCTAssertNil(entry.note)
    }
    
    func testHabitEntryInitializationWithNilNote() {
        let date = Date()
        let entry = HabitEntry(date: date, completed: true, note: nil)
        
        XCTAssertEqual(entry.date, date)
        XCTAssertTrue(entry.completed)
        XCTAssertNil(entry.note)
    }
    
    func testHabitEntryInitializationWithEmptyNote() {
        let date = Date()
        let entry = HabitEntry(date: date, completed: true, note: "")
        
        XCTAssertEqual(entry.date, date)
        XCTAssertTrue(entry.completed)
        XCTAssertEqual(entry.note, "")
    }
    
    // MARK: - Habit AddCompletion with Note Tests
    
    func testAddCompletionWithNote() {
        let habit = createTestHabit(allowsNote: true)
        let date = Date()
        let note = "Completed with a note"
        
        habit.addCompletion(date: date, note: note)
        
        XCTAssertEqual(habit.completion.count, 1)
        XCTAssertEqual(habit.completion.first?.note, note)
        XCTAssertTrue(habit.completion.first?.completed ?? false)
    }
    
    func testAddCompletionWithoutNote() {
        let habit = createTestHabit(allowsNote: false)
        let date = Date()
        
        habit.addCompletion(date: date)
        
        XCTAssertEqual(habit.completion.count, 1)
        XCTAssertNil(habit.completion.first?.note)
        XCTAssertTrue(habit.completion.first?.completed ?? false)
    }
    
    func testAddCompletionWithNilNote() {
        let habit = createTestHabit(allowsNote: true)
        let date = Date()
        
        habit.addCompletion(date: date, note: nil)
        
        XCTAssertEqual(habit.completion.count, 1)
        XCTAssertNil(habit.completion.first?.note)
    }
    
    func testAddCompletionWithEmptyStringNote() {
        let habit = createTestHabit(allowsNote: true)
        let date = Date()
        
        habit.addCompletion(date: date, note: "")
        
        XCTAssertEqual(habit.completion.count, 1)
        XCTAssertEqual(habit.completion.first?.note, "")
    }
    
    func testAddMultipleCompletionsWithNotes() {
        let habit = createTestHabit(type: .multipleTimesPerDay(count: 3), allowsNote: true)
        let date = Date()
        
        habit.addCompletion(date: date, note: "First completion")
        habit.addCompletion(date: date, note: "Second completion")
        habit.addCompletion(date: date, note: "Third completion")
        
        XCTAssertEqual(habit.completion.count, 3)
        XCTAssertEqual(habit.completion[0].note, "First completion")
        XCTAssertEqual(habit.completion[1].note, "Second completion")
        XCTAssertEqual(habit.completion[2].note, "Third completion")
    }
    
    func testAddCompletionWithLongNote() {
        let habit = createTestHabit(allowsNote: true)
        let date = Date()
        let longNote = String(repeating: "A", count: 1000)
        
        habit.addCompletion(date: date, note: longNote)
        
        XCTAssertEqual(habit.completion.count, 1)
        XCTAssertEqual(habit.completion.first?.note?.count, 1000)
    }
    
    func testAddCompletionWithSpecialCharactersInNote() {
        let habit = createTestHabit(allowsNote: true)
        let date = Date()
        let specialNote = "Note with émojis 🎉 and spëcial çhars! @#$%"
        
        habit.addCompletion(date: date, note: specialNote)
        
        XCTAssertEqual(habit.completion.count, 1)
        XCTAssertEqual(habit.completion.first?.note, specialNote)
    }
    
    func testNotePersistsInSwiftData() throws {
        let habit = createTestHabit(allowsNote: true)
        let date = Date()
        let note = "Test persistence"
        
        habit.addCompletion(date: date, note: note)
        try modelContext.save()
        
        // Fetch habit from database
        let fetchDescriptor = FetchDescriptor<Habit>()
        let habits = try modelContext.fetch(fetchDescriptor)
        
        XCTAssertEqual(habits.count, 1)
        XCTAssertEqual(habits.first?.completion.first?.note, note)
    }
    
    func testOncePerDayDoesNotDuplicateCompletion() {
        let habit = createTestHabit(type: .oncePerDay, allowsNote: true)
        let date = Date()
        
        habit.addCompletion(date: date, note: "First")
        habit.addCompletion(date: date, note: "Second")
        
        XCTAssertEqual(habit.completion.count, 1)
        XCTAssertEqual(habit.completion.first?.note, "First")
    }
    
    func testMultiplePerDayRespectsTargetWithNotes() {
        let habit = createTestHabit(type: .multipleTimesPerDay(count: 2), allowsNote: true)
        let date = Date()
        
        habit.addCompletion(date: date, note: "First")
        habit.addCompletion(date: date, note: "Second")
        habit.addCompletion(date: date, note: "Third - should not be added")
        
        XCTAssertEqual(habit.completion.count, 2)
    }
    
    func testAllowsNotePropertyExists() {
        let habitWithNote = createTestHabit(allowsNote: true)
        let habitWithoutNote = createTestHabit(allowsNote: false)
        
        XCTAssertTrue(habitWithNote.allowsNote)
        XCTAssertFalse(habitWithoutNote.allowsNote)
    }
    
    // MARK: - Helper Methods
    
    private func createTestHabit(
        name: String = "Test Habit",
        type: HabitType = .oncePerDay,
        allowsNote: Bool = false
    ) -> Habit {
        let habit = Habit(
            name: name,
            desc: "Test Description",
            color: .blue,
            type: type,
            targetPerDay: 1,
            allowsNote: allowsNote
        )
        modelContext.insert(habit)
        return habit
    }
}
