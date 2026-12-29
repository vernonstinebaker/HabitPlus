import Foundation
@testable import HabitPlus
import SwiftData
import Testing

@Suite("Habit Archive Tests")
@MainActor
struct HabitArchiveTests {
    private let modelContainer: ModelContainer
    private let modelContext: ModelContext

    init() throws {
        let schema = Schema([Habit.self, HabitEntry.self])
        let configuration = ModelConfiguration(isStoredInMemoryOnly: true)
        modelContainer = try ModelContainer(for: schema, configurations: configuration)
        modelContext = ModelContext(modelContainer)
    }

    @Test("Habits default to unarchived and toggle cleanly")
    func archiveAndUnarchive() {
        let habit = Habit(
            name: "Archive Test",
            desc: "Test",
            color: .blue,
            type: .oncePerDay,
            targetPerDay: 1,
            allowsNote: false
        )
        #expect(!habit.isArchived)

        modelContext.insert(habit)
        habit.isArchived = true
        #expect(habit.isArchived)

        habit.isArchived = false
        #expect(!habit.isArchived)
    }

    @Test("Archiving preserves completion history and streaks")
    func archivePreservesData() throws {
        let habit = Habit(
            name: "Data Preservation Test",
            desc: "Test",
            color: .blue,
            type: .oncePerDay,
            targetPerDay: 1,
            allowsNote: false
        )
        modelContext.insert(habit)
        habit.addCompletion(date: Date())
        let yesterday = try #require(Calendar.current.date(byAdding: .day, value: -1, to: Date()))
        habit.addCompletion(date: yesterday)
        try modelContext.save()

        let countBefore = habit.completion.count
        let streakBefore = habit.currentStreak

        habit.isArchived = true
        try modelContext.save()

        #expect(habit.completion.count == countBefore)
        #expect(habit.currentStreak == streakBefore)
    }

    @Test("Filters active and archived habits independently")
    func filterArchivedHabits() throws {
        let active = Habit(
            name: "Active Habit",
            desc: "Test",
            color: .blue,
            type: .oncePerDay,
            targetPerDay: 1,
            allowsNote: false,
            isArchived: false
        )
        let archived = Habit(
            name: "Archived Habit",
            desc: "Test",
            color: .red,
            type: .oncePerDay,
            targetPerDay: 1,
            allowsNote: false,
            isArchived: true
        )
        modelContext.insert(active)
        modelContext.insert(archived)
        try modelContext.save()

        let all = try modelContext.fetch(FetchDescriptor<Habit>())
        #expect(all.count == 2)
        #expect(all.filter { !$0.isArchived }.map(\.name) == ["Active Habit"])
        #expect(all.filter(\.isArchived).map(\.name) == ["Archived Habit"])
    }
}
