import Foundation
@testable import HabitPlus
import SwiftData
import SwiftUI
import Testing

@Suite("Habit Completion Utils Tests")
@MainActor
struct HabitCompletionUtilsTests {
    private let modelContainer: ModelContainer
    private let modelContext: ModelContext
    private let dateUtils = DateUtils.shared

    init() throws {
        let schema = Schema([Habit.self, HabitEntry.self])
        let configuration = ModelConfiguration(isStoredInMemoryOnly: true)
        modelContainer = try ModelContainer(for: schema, configurations: configuration)
        modelContext = ModelContext(modelContainer)
    }

    @Test("toggleCompletion adds when absent and removes when present")
    func toggleCompletion() {
        let habit = makeHabit()
        let date = Date()

        HabitCompletionUtils.toggleCompletion(for: habit, on: date)
        #expect(habit.completion.count == 1)

        HabitCompletionUtils.toggleCompletion(for: habit, on: date)
        #expect(habit.completion.isEmpty)
    }

    @Test("incrementCompletion respects habit type and caps at target")
    func incrementCompletion() {
        let single = makeHabit(type: .oncePerDay)
        HabitCompletionUtils.incrementCompletion(for: single, on: Date())
        #expect(single.completion.isEmpty)

        let multi = makeHabit(type: .multipleTimesPerDay(count: 2))
        let today = Date()
        HabitCompletionUtils.incrementCompletion(for: multi, on: today)
        HabitCompletionUtils.incrementCompletion(for: multi, on: today)
        HabitCompletionUtils.incrementCompletion(for: multi, on: today)
        #expect(multi.completion.count == 2)
    }

    @Test("decrementCompletion removes only for multi-per-day habits")
    func decrementCompletion() {
        let today = Date()
        let multi = makeHabit(type: .multipleTimesPerDay(count: 3))
        HabitCompletionUtils.decrementCompletion(for: multi, on: today)
        #expect(multi.completion.isEmpty)

        multi.completion.append(HabitEntry(date: today))
        HabitCompletionUtils.decrementCompletion(for: multi, on: today)
        #expect(multi.completion.isEmpty)

        let single = makeHabit(type: .oncePerDay)
        single.completion.append(HabitEntry(date: today))
        HabitCompletionUtils.decrementCompletion(for: single, on: today)
        #expect(single.completion.count == 1)
    }

    @Test("getMaxSequence computes longest consecutive day run")
    func maxSequence() throws {
        #expect(HabitCompletionUtils.getMaxSequence(from: [], dateUtils: dateUtils) == 0)

        let jan1 = try #require(dateUtils.dateFromComponents(year: 2024, month: 1, day: 1))
        #expect(HabitCompletionUtils.getMaxSequence(from: [jan1], dateUtils: dateUtils) == 1)

        let consecutive = try [1, 2, 3]
            .map { try #require(dateUtils.dateFromComponents(year: 2024, month: 1, day: $0)) }
        #expect(HabitCompletionUtils.getMaxSequence(from: consecutive, dateUtils: dateUtils) == 3)

        let withGap = try [1, 2, 4, 5, 6].map {
            try #require(dateUtils.dateFromComponents(year: 2024, month: 1, day: $0))
        }
        #expect(HabitCompletionUtils.getMaxSequence(from: withGap, dateUtils: dateUtils) == 3)
    }

    private func makeHabit(type: HabitType = .oncePerDay) -> Habit {
        let habit = Habit(
            name: "Test Habit",
            desc: "Test Description",
            color: .blue,
            type: type,
            targetPerDay: 1,
            allowsNote: false
        )
        modelContext.insert(habit)
        return habit
    }
}
