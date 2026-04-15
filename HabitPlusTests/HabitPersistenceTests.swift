import XCTest
import SwiftData
@testable import HabitPlus

@MainActor
final class HabitPersistenceTests: XCTestCase {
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
    
    // MARK: - Data Persistence Tests
    
    func testHabitSaveAndRetrieve() throws {
        let habit = Habit(
            name: "Test Habit",
            desc: "Test Description",
            color: .blue,
            type: .oncePerDay,
            targetPerDay: 1,
            allowsNote: true
        )
        
        modelContext.insert(habit)
        try modelContext.save()
        
        let savedHabits = try modelContainer.mainContext.fetch(Habit.fetchRequest())
        XCTAssertEqual(savedHabits.count, 1)
        XCTAssertEqual(savedHabits[0].name, "Test Habit")
        XCTAssertEqual(savedHabits[0].desc, "Test Description")
    }
    
    func testHabitCompletionPersistence() throws {
        let habit = Habit(
            name: "Daily Exercise",
            desc: "Exercise daily",
            color: .green,
            type: .oncePerDay,
            targetPerDay: 1
        )
        
        let today = Date()
        habit.addCompletion(date: today, note: "Morning workout")
        
        modelContext.insert(habit)
        try modelContext.save()
        
        let savedHabit = try modelContainer.mainContext.fetch(Habit.fetchRequest()).first!
        XCTAssertEqual(savedHabit.completion.count, 1)
        XCTAssertEqual(savedHabit.completion.first?.note, "Morning workout")
    }
    
    func testHabitUpdatePersistence() throws {
        let habit = Habit(
            name: "Original Name",
            desc: "Original Description",
            color: .red,
            type: .oncePerDay,
            targetPerDay: 1
        )
        
        modelContext.insert(habit)
        try modelContext.save()
        
        // Update the habit
        habit.name = "Updated Name"
        habit.desc = "Updated Description"
        habit.color = "#00FF00"
        
        try modelContext.save()
        
        let updatedHabit = try modelContainer.mainContext.fetch(Habit.fetchRequest()).first!
        XCTAssertEqual(updatedHabit.name, "Updated Name")
        XCTAssertEqual(updatedHabit.desc, "Updated Description")
        XCTAssertEqual(updatedHabit.color, "#00FF00")
    }
    
    func testMultipleHabitsPersistence() throws {
        let habit1 = Habit(
            name: "Habit 1",
            desc: "First habit",
            color: .blue,
            type: .oncePerDay,
            targetPerDay: 1
        )
        
        let habit2 = Habit(
            name: "Habit 2",
            desc: "Second habit",
            color: .green,
            type: .multipleTimesPerDay(count: 3),
            targetPerDay: 3
        )
        
        modelContext.insert(habit1)
        modelContext.insert(habit2)
        try modelContext.save()
        
        let savedHabits = try modelContainer.mainContext.fetch(Habit.fetchRequest())
        XCTAssertEqual(savedHabits.count, 2)
        
        let names = savedHabits.map { $0.name }.sorted()
        XCTAssertEqual(names, ["Habit 1", "Habit 2"])
    }
    
    func testHabitArchivePersistence() throws {
        let habit = Habit(
            name: "Archived Habit",
            desc: "Should be archived",
            color: .gray,
            type: .oncePerDay,
            targetPerDay: 1,
            isArchived: true
        )
        
        modelContext.insert(habit)
        try modelContext.save()
        
        let savedHabit = try modelContainer.mainContext.fetch(Habit.fetchRequest()).first!
        XCTAssertTrue(savedHabit.isArchived)
    }
    
    func testReminderTimePersistence() throws {
        let habit = Habit(
            name: "Morning Routine",
            desc: "Daily routine",
            color: .orange,
            type: .oncePerDay,
            targetPerDay: 1,
            reminderTime: DateComponents(hour: 7, minute: 0)
        )
        
        modelContext.insert(habit)
        try modelContext.save()
        
        let savedHabit = try modelContainer.mainContext.fetch(Habit.fetchRequest()).first!
        XCTAssertNotNil(savedHabit.reminderTime)
        
        let calendar = Calendar.current
        let savedTime = savedHabit.reminderTime!
        XCTAssertEqual(calendar.component(.hour, from: savedTime), 7)
        XCTAssertEqual(calendar.component(.minute, from: savedTime), 0)
    }
    
    func testDaySelectionPersistence() throws {
        let habit = Habit(
            name: "Weekday Habit",
            desc: "Weekdays only",
            color: .purple,
            type: .oncePerDay,
            targetPerDay: 1,
            selectedDays: .weekdays
        )
        
        modelContext.insert(habit)
        try modelContext.save()
        
        let savedHabit = try modelContainer.mainContext.fetch(Habit.fetchRequest()).first!
        XCTAssertEqual(savedHabit.selectedDays, .weekdays)
        XCTAssertEqual(savedHabit.selectedDays.count, 5)
    }
    
    func testHabitEntryPersistence() throws {
        let habit = Habit(
            name: "Journal",
            desc: "Daily journaling",
            color: .pink,
            type: .oncePerDay,
            targetPerDay: 1
        )
        
        let today = Date()
        let entry = HabitEntry(date: today, note: "Today was great!")
        habit.addCompletion(date: today, note: "Today was great!")
        
        modelContext.insert(habit)
        try modelContext.save()
        
        let savedHabit = try modelContainer.mainContext.fetch(Habit.fetchRequest()).first!
        XCTAssertEqual(savedHabit.completion.count, 1)
        XCTAssertEqual(savedHabit.completion.first?.note, "Today was great!")
        XCTAssertEqual(savedHabit.completion.first?.date, today)
    }
    
    func testMultipleCompletionsPersistence() throws {
        let habit = Habit(
            name: "Multiple Day Habit",
            desc: "Can do multiple times",
            color: .cyan,
            type: .multipleTimesPerDay(count: 2),
            targetPerDay: 2
        )
        
        let today = Date()
        for _ in 0..<2 {
            habit.addCompletion(date: today)
        }
        
        modelContext.insert(habit)
        try modelContext.save()
        
        let savedHabit = try modelContainer.mainContext.fetch(Habit.fetchRequest()).first!
        XCTAssertEqual(savedHabit.completion.count, 2)
    }
    
    func testHabitDeletionPersistence() throws {
        let habit = Habit(
            name: "To Be Deleted",
            desc: "Will be removed",
            color: .black,
            type: .oncePerDay,
            targetPerDay: 1
        )
        
        modelContext.insert(habit)
        try modelContext.save()
        
        // Delete the habit
        modelContext.delete(habit)
        try modelContext.save()
        
        let savedHabits = try modelContainer.mainContext.fetch(Habit.fetchRequest())
        XCTAssertTrue(savedHabits.isEmpty)
    }
}

// MARK: - Test Helper Extensions

private extension Calendar {
    func date(from components: DateComponents) -> Date {
        self.date(from: components)!
    }
}