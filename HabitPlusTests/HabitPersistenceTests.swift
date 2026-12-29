import Foundation
@testable import HabitPlus
import SwiftData
import SwiftUI
import Testing

@Suite("Habit Persistence Tests")
@MainActor
struct HabitPersistenceTests {
    private let modelContainer: ModelContainer
    private let modelContext: ModelContext

    init() throws {
        let schema = Schema([Habit.self, HabitEntry.self])
        let configuration = ModelConfiguration(isStoredInMemoryOnly: true)
        modelContainer = try ModelContainer(for: schema, configurations: configuration)
        modelContext = ModelContext(modelContainer)
    }

    @Test("Saves, fetches, updates, and deletes habits with SwiftData")
    func crudLifecycle() throws {
        let habit = Habit(
            name: "Morning Walk",
            desc: "20 minutes outside",
            color: .green,
            type: .oncePerDay,
            targetPerDay: 1,
            allowsNote: true,
            selectedDays: .weekdays
        )
        modelContext.insert(habit)
        try modelContext.save()

        let fetched = try modelContext.fetch(FetchDescriptor<Habit>())
        #expect(fetched.count == 1)
        let saved = try #require(fetched.first)
        #expect(saved.name == "Morning Walk")
        #expect(saved.selectedDays == .weekdays)
        #expect(saved.allowsNote)

        saved.name = "Evening Walk"
        saved.isArchived = true
        try modelContext.save()

        let updated = try #require(try modelContext.fetch(FetchDescriptor<Habit>()).first)
        #expect(updated.name == "Evening Walk")
        #expect(updated.isArchived)

        modelContext.delete(updated)
        try modelContext.save()
        #expect(try modelContext.fetch(FetchDescriptor<Habit>()).isEmpty)
    }

    @Test("Persists reminder time and completion entries")
    func reminderAndCompletionPersistence() throws {
        let reminder = try #require(Calendar.current.date(bySettingHour: 7, minute: 30, second: 0, of: Date()))
        let habit = Habit(
            name: "Hydrate",
            desc: "Drink water",
            color: .blue,
            type: .multipleTimesPerDay(count: 3),
            targetPerDay: 3,
            allowsNote: true,
            reminderTime: reminder
        )
        habit.addCompletion(date: Date(), note: "Glass 1")
        habit.addCompletion(date: Date(), note: "Glass 2")

        modelContext.insert(habit)
        try modelContext.save()

        let saved = try #require(try modelContext.fetch(FetchDescriptor<Habit>()).first)
        #expect(saved.completion.count == 2)
        let savedReminder = try #require(saved.reminderTime)
        #expect(Calendar.current.component(.hour, from: savedReminder) == 7)
        #expect(Calendar.current.component(.minute, from: savedReminder) == 30)
    }
}
