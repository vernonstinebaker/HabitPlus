import Foundation
@testable import HabitPlus
import SwiftData
import SwiftUI
import Testing

@Suite("Habit Model Tests")
@MainActor
struct HabitTests {
    private let modelContainer: ModelContainer
    private let modelContext: ModelContext

    init() throws {
        let schema = Schema([Habit.self, HabitEntry.self])
        let configuration = ModelConfiguration(isStoredInMemoryOnly: true)
        modelContainer = try ModelContainer(for: schema, configurations: configuration)
        modelContext = ModelContext(modelContainer)
    }

    @Test("Initializes habit with expected defaults")
    func initialization() {
        let habit = makeHabit(name: "Test Habit", desc: "Test Description", color: .blue, type: .oncePerDay)
        #expect(habit.name == "Test Habit")
        #expect(habit.desc == "Test Description")
        #expect(habit.color == (Color.blue.toHex() ?? "#000000"))
        #expect(habit.type == .oncePerDay)
        #expect(!habit.allowsNote)
        #expect(habit.completion.isEmpty)
    }

    @Test("Adds and removes once-per-day completion")
    func addAndRemoveSingleCompletion() {
        let habit = makeHabit()
        let today = Date()

        habit.addCompletion(date: today)
        #expect(HabitCalculator.isCompleted(habit, for: today))

        habit.removeCompletion(date: today)
        #expect(!HabitCalculator.isCompleted(habit, for: today))
        #expect(habit.completion.isEmpty)
    }

    @Test("Tracks multi-per-day completion progress up to target")
    func multipleCompletionsPerDay() {
        let habit = makeHabit(type: .multipleTimesPerDay(count: 3))
        let today = Date()

        #expect(!HabitCalculator.isCompleted(habit, for: today))
        habit.addCompletion(date: today)
        #expect(!HabitCalculator.isCompleted(habit, for: today))
        #expect(habit.completion.count == 1)

        habit.addCompletion(date: today)
        habit.addCompletion(date: today)
        #expect(HabitCalculator.isCompleted(habit, for: today))
        #expect(habit.completion.count == 3)

        habit.removeCompletion(date: today)
        #expect(!HabitCalculator.isCompleted(habit, for: today))
        #expect(habit.completion.count == 2)
    }

    @Test("Stores reminder time round-trip and clears when nil")
    func reminderTimeRoundTrip() throws {
        let reminder = try #require(Calendar.current.date(bySettingHour: 20, minute: 45, second: 0, of: Date()))
        let habit = makeHabit()
        habit.reminderTime = reminder

        let fetched = try #require(habit.reminderTime)
        #expect(Calendar.current.component(.hour, from: fetched) == 20)
        #expect(Calendar.current.component(.minute, from: fetched) == 45)

        habit.reminderTime = nil
        #expect(habit.reminderTime == nil)
    }

    private func makeHabit(
        name: String = "Test Habit",
        desc: String = "Test Description",
        color: Color = .blue,
        type: HabitType = .oncePerDay,
        allowsNote: Bool = false
    ) -> Habit {
        let habit = Habit(
            name: name,
            desc: desc,
            color: color,
            type: type,
            targetPerDay: 1,
            allowsNote: allowsNote,
            creationDate: Date(timeIntervalSinceNow: -86400 * 30)
        )
        modelContext.insert(habit)
        return habit
    }
}
