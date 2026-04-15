@testable import HabitPlus
import SwiftData
import XCTest

@MainActor
final class HabitDuplicateNameTests: XCTestCase {
    var modelContainer: ModelContainer!
    var modelContext: ModelContext!

    override func setUpWithError() throws {
        try super.setUpWithError()
        let schema = Schema([Habit.self])
        let configuration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)
        modelContainer = try ModelContainer(for: schema, configurations: [configuration])
        modelContext = ModelContext(modelContainer)
    }

    override func tearDown() {
        modelContainer = nil
        modelContext = nil
        super.tearDown()
    }

    // MARK: - Duplicate Name Detection Tests

    func testDuplicateNameDetection_SameName() throws {
        // Given - Create first habit
        let habit1 = Habit(
            name: "Morning Exercise",
            desc: "Running",
            color: .blue,
            type: .oncePerDay,
            targetPerDay: 1,
            allowsNote: false,
            selectedDays: .all,
            creationDate: Date()
        )
        modelContext.insert(habit1)
        try modelContext.save()

        // When - Check for duplicate with same name
        let trimmedName = "Morning Exercise"
        let habits = try modelContext.fetch(FetchDescriptor<Habit>())
        let isDuplicate = habits.contains { existing in
            existing.name.lowercased() == trimmedName.lowercased()
        }

        // Then
        XCTAssertTrue(isDuplicate, "Should detect duplicate name")
    }

    func testDuplicateNameDetection_DifferentName() throws {
        // Given - Create first habit
        let habit1 = Habit(
            name: "Morning Exercise",
            desc: "Running",
            color: .blue,
            type: .oncePerDay,
            targetPerDay: 1,
            allowsNote: false,
            selectedDays: .all,
            creationDate: Date()
        )
        modelContext.insert(habit1)
        try modelContext.save()

        // When - Check for duplicate with different name
        let trimmedName = "Evening Exercise"
        let habits = try modelContext.fetch(FetchDescriptor<Habit>())
        let isDuplicate = habits.contains { existing in
            existing.name.lowercased() == trimmedName.lowercased()
        }

        // Then
        XCTAssertFalse(isDuplicate, "Should not detect duplicate for different name")
    }

    func testDuplicateNameDetection_CaseInsensitive() throws {
        // Given - Create habit with lowercase name
        let habit1 = Habit(
            name: "morning exercise",
            desc: "Running",
            color: .blue,
            type: .oncePerDay,
            targetPerDay: 1,
            allowsNote: false,
            selectedDays: .all,
            creationDate: Date()
        )
        modelContext.insert(habit1)
        try modelContext.save()

        // When - Check for duplicate with uppercase name
        let trimmedName = "MORNING EXERCISE"
        let habits = try modelContext.fetch(FetchDescriptor<Habit>())
        let isDuplicate = habits.contains { existing in
            existing.name.lowercased() == trimmedName.lowercased()
        }

        // Then
        XCTAssertTrue(isDuplicate, "Should detect duplicate regardless of case")
    }

    func testDuplicateNameDetection_WhitespaceTrimming() throws {
        // Given - Create habit
        let habit1 = Habit(
            name: "Morning Exercise",
            desc: "Running",
            color: .blue,
            type: .oncePerDay,
            targetPerDay: 1,
            allowsNote: false,
            selectedDays: .all,
            creationDate: Date()
        )
        modelContext.insert(habit1)
        try modelContext.save()

        // When - Check for duplicate with whitespace
        let nameWithWhitespace = "  Morning Exercise  "
        let trimmedName = nameWithWhitespace.trimmingCharacters(in: .whitespacesAndNewlines)
        let habits = try modelContext.fetch(FetchDescriptor<Habit>())
        let isDuplicate = habits.contains { existing in
            existing.name.lowercased() == trimmedName.lowercased()
        }

        // Then
        XCTAssertTrue(isDuplicate, "Should detect duplicate after trimming whitespace")
    }

    func testDuplicateNameDetection_EditModeExcludesSelf() throws {
        // Given - Create habit
        let habit1 = Habit(
            name: "Morning Exercise",
            desc: "Running",
            color: .blue,
            type: .oncePerDay,
            targetPerDay: 1,
            allowsNote: false,
            selectedDays: .all,
            creationDate: Date()
        )
        modelContext.insert(habit1)
        try modelContext.save()

        // When - Check if habit1 is duplicate of itself (editing scenario)
        let trimmedName = "Morning Exercise"
        let habits = try modelContext.fetch(FetchDescriptor<Habit>())
        let isDuplicate = habits.contains { existing in
            existing.name.lowercased() == trimmedName.lowercased() && existing !== habit1
        }

        // Then - Should NOT be considered a duplicate when comparing to self
        XCTAssertFalse(isDuplicate, "Should not detect duplicate when editing the same habit")
    }

    func testDuplicateNameDetection_MultipleHabits() throws {
        // Given - Create multiple habits
        let habits = [
            Habit(
                name: "Exercise", desc: "Running", color: .blue,
                type: .oncePerDay, targetPerDay: 1, allowsNote: false,
                selectedDays: .all, creationDate: Date()),
            Habit(
                name: "Reading", desc: "Reading", color: .green,
                type: .oncePerDay, targetPerDay: 1, allowsNote: false,
                selectedDays: .all, creationDate: Date()),
            Habit(
                name: "Meditation", desc: "Meditation", color: .purple,
                type: .oncePerDay, targetPerDay: 1, allowsNote: false,
                selectedDays: .all, creationDate: Date())
        ]

        for habit in habits {
            modelContext.insert(habit)
        }
        try modelContext.save()

        // When - Check for existing name
        let trimmedName = "Reading"
        let allHabits = try modelContext.fetch(FetchDescriptor<Habit>())
        let isDuplicate = allHabits.contains { existing in
            existing.name.lowercased() == trimmedName.lowercased()
        }

        // Then
        XCTAssertTrue(isDuplicate, "Should detect duplicate among multiple habits")
    }
}
