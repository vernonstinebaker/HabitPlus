import XCTest
import SwiftData
@testable import HabitPlus

@MainActor
final class HabitArchiveTests: XCTestCase {
    var modelContainer: ModelContainer!
    var modelContext: ModelContext!
    
    override func setUp() {
        super.setUp()
        let schema = Schema([Habit.self])
        let configuration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)
        modelContainer = try! ModelContainer(for: schema, configurations: [configuration])
        modelContext = ModelContext(modelContainer)
    }
    
    override func tearDown() {
        modelContainer = nil
        modelContext = nil
        super.tearDown()
    }
    
    // MARK: - Archive Tests
    
    func testHabitCreatedNotArchived() {
        // Given - Create a habit
        let habit = Habit(
            name: "Test Habit",
            desc: "Test Description",
            color: .blue,
            type: .oncePerDay,
            targetPerDay: 1,
            allowsNote: false,
            selectedDays: .all,
            isArchived: false,
            creationDate: Date()
        )
        
        // Then - Should not be archived by default
        XCTAssertFalse(habit.isArchived)
    }
    
    func testArchiveHabit() {
        // Given - Create a habit
        let habit = Habit(
            name: "Archive Test",
            desc: "Test",
            color: .blue,
            type: .oncePerDay,
            targetPerDay: 1,
            allowsNote: false,
            selectedDays: .all,
            isArchived: false,
            creationDate: Date()
        )
        modelContext.insert(habit)
        
        // When - Archive the habit
        habit.isArchived = true
        
        // Then - Should be archived
        XCTAssertTrue(habit.isArchived)
    }
    
    func testUnarchiveHabit() {
        // Given - Create an archived habit
        let habit = Habit(
            name: "Unarchive Test",
            desc: "Test",
            color: .blue,
            type: .oncePerDay,
            targetPerDay: 1,
            allowsNote: false,
            selectedDays: .all,
            isArchived: true,
            creationDate: Date()
        )
        modelContext.insert(habit)
        
        // When - Unarchive the habit
        habit.isArchived = false
        
        // Then - Should not be archived
        XCTAssertFalse(habit.isArchived)
    }
    
    func testArchivePreservesData() throws {
        // Given - Create a habit with completions
        let habit = Habit(
            name: "Data Preservation Test",
            desc: "Test",
            color: .blue,
            type: .oncePerDay,
            targetPerDay: 1,
            allowsNote: false,
            selectedDays: .all,
            isArchived: false,
            creationDate: Date()
        )
        modelContext.insert(habit)
        
        // Add some completions
        habit.addCompletion(date: Date())
        habit.addCompletion(date: Calendar.current.date(byAdding: .day, value: -1, to: Date())!)
        try modelContext.save()
        
        let completionCountBefore = habit.completion.count
        let streakBefore = habit.currentStreak
        
        // When - Archive the habit
        habit.isArchived = true
        try modelContext.save()
        
        // Then - Data should be preserved
        XCTAssertEqual(habit.completion.count, completionCountBefore)
        XCTAssertEqual(habit.currentStreak, streakBefore)
    }
    
    func testFilterArchivedHabits() throws {
        // Given - Create active and archived habits
        let activeHabit = Habit(
            name: "Active Habit",
            desc: "Test",
            color: .blue,
            type: .oncePerDay,
            targetPerDay: 1,
            allowsNote: false,
            selectedDays: .all,
            isArchived: false,
            creationDate: Date()
        )
        
        let archivedHabit = Habit(
            name: "Archived Habit",
            desc: "Test",
            color: .red,
            type: .oncePerDay,
            targetPerDay: 1,
            allowsNote: false,
            selectedDays: .all,
            isArchived: true,
            creationDate: Date()
        )
        
        modelContext.insert(activeHabit)
        modelContext.insert(archivedHabit)
        try modelContext.save()
        
        // When - Fetch all habits
        let allHabits = try modelContext.fetch(FetchDescriptor<Habit>())
        
        // Then - Should have both
        XCTAssertEqual(allHabits.count, 2)
        
        // Filter active
        let activeHabits = allHabits.filter { !$0.isArchived }
        XCTAssertEqual(activeHabits.count, 1)
        XCTAssertEqual(activeHabits.first?.name, "Active Habit")
        
        // Filter archived
        let archivedHabits = allHabits.filter { $0.isArchived }
        XCTAssertEqual(archivedHabits.count, 1)
        XCTAssertEqual(archivedHabits.first?.name, "Archived Habit")
    }
}
