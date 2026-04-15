import XCTest
import SwiftData
@testable import HabitPlus

@MainActor
final class HabitDataPersistenceTests: XCTestCase {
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
    }
    
    func testHCompletionPersistence() throws {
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
    }
    
    func testHabitUpdatePersistence() throws {
        let habit = Habit(
            name: "Original",
            desc: "Original",
            color: .red,
            type: .oncePerDay,
            targetPerDay: 1
        )
        
        modelContext.insert(habit)
        try modelContext.save()
        
        habit.name = "Updated"
        habit.desc = "Updated"
        
        try modelContext.save()
        
        let updated = try modelContainer.mainContext.fetch(Habit.fetchRequest()).first!
        XCTAssertEqual(updated.name, "Updated")
    }
    
    func testMultipleHabitsPersistence() throws {
        let habit1 = Habit(
            name: "Habit 1",
            desc: "First",
            color: .blue,
            type: .oncePerDay,
            targetPerDay: 1
        )
        
        let habit2 = Habit(
            name: "Habit 2",
            desc: "Second",
            color: .green,
            type: .multipleTimesPerDay(count: 3),
            targetPerDay: 3
        )
        
        modelContext.insert(habit1)
        modelContext.insert(habit2)
        try modelContext.save()
        
        let saved = try modelContainer.mainContext.fetch(Habit.fetchRequest())
        XCTAssertEqual(saved.count, 2)
    }
    
    func testHabitArchivePersistence() throws {
        let habit = Habit(
            name: "Archived",
            desc: "Should be archived",
            color: .gray,
            type: .oncePerDay,
            targetPerDay: 1,
            isArchived: true
        )
        
        modelContext.insert(habit)
        try modelContext.save()
        
        let saved = try modelContainer.mainContext.fetch(Habit.fetchRequest()).first!
        XCTAssertTrue(saved.isArchived)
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
        habit.addCompletion(date: today, note: "Great day!")
        
        modelContext.insert(habit)
        try modelContext.save()
        
        let saved = try modelContainer.mainContext.fetch(Habit.fetchRequest()).first!
        XCTAssertEqual(saved.completion.count, 1)
        XCTAssertEqual(saved.completion.first?.note, "Great day!")
    }
    
    func testMultipleCompletionsPersistence() throws {
        let habit = Habit(
            name: "Multi Habit",
            desc: "Multiple times",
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
        
        let saved = try modelContainer.mainContext.fetch(Habit.fetchRequest()).first!
        XCTAssertEqual(saved.completion.count, 2)
    }
}

private extension Calendar {
    func date(from components: DateComponents) -> Date {
        self.date(from: components)!
    }
}