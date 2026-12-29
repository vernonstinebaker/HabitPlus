import Foundation
@testable import HabitPlus
import SwiftData
import SwiftUI
import Testing

@Suite("HabitRowViewModel Tests")
@MainActor
struct HabitRowViewModelTests {
    private let modelContainer: ModelContainer
    private let modelContext: ModelContext
    private let errorHandler = ErrorHandler()
    private let dateUtils = DateUtils.shared

    init() throws {
        let schema = Schema([Habit.self, HabitEntry.self])
        let configuration = ModelConfiguration(isStoredInMemoryOnly: true)
        modelContainer = try ModelContainer(for: schema, configurations: configuration)
        modelContext = ModelContext(modelContainer)
    }

    @Test("Initialization sets state cleanly")
    func initialization() {
        let habit = makeHabit()
        let date = Date()
        let viewModel = makeViewModel(habit: habit, date: date)

        #expect(viewModel.habit == habit)
        #expect(viewModel.date == date)
        #expect(viewModel.completedCount == 0)
        #expect(!viewModel.isCompletedForToday)
        #expect(!viewModel.isFutureDate)
    }

    @Test("Toggles once-per-day completion")
    func toggleCompletion() {
        let viewModel = makeViewModel(habit: makeHabit(), date: Date())
        viewModel.toggleCompletion()
        #expect(viewModel.completedCount == 1)
        #expect(viewModel.isCompletedForToday)

        viewModel.toggleCompletion()
        #expect(viewModel.completedCount == 0)
        #expect(!viewModel.isCompletedForToday)
    }

    @Test("Increments and decrements multi-per-day completions within bounds")
    func incrementAndDecrement() {
        let habit = makeHabit(type: .multipleTimesPerDay(count: 3))
        let viewModel = makeViewModel(habit: habit, date: Date())

        viewModel.incrementCompletion()
        viewModel.incrementCompletion()
        viewModel.incrementCompletion()
        viewModel.incrementCompletion() // capped at 3
        #expect(viewModel.completedCount == 3)

        viewModel.decrementCompletion()
        #expect(viewModel.completedCount == 2)
        viewModel.decrementCompletion()
        viewModel.decrementCompletion()
        viewModel.decrementCompletion() // floored at 0
        #expect(viewModel.completedCount == 0)
    }

    @Test("Deletes only target habit")
    func deleteHabit() throws {
        let first = makeHabit(name: "Habit 1")
        _ = makeHabit(name: "Habit 2")
        let viewModel = makeViewModel(habit: first, date: Date())

        viewModel.deleteHabit()
        let remaining = try modelContext.fetch(FetchDescriptor<Habit>())
        #expect(remaining.map(\.name) == ["Habit 2"])
    }

    @Test("Detects future and past dates accurately")
    func futureAndPastDates() throws {
        let habit = makeHabit()
        let tomorrow = try #require(Calendar.current.date(byAdding: .day, value: 1, to: Date()))
        let yesterday = try #require(Calendar.current.date(byAdding: .day, value: -1, to: Date()))

        #expect(makeViewModel(habit: habit, date: tomorrow).isFutureDate)
        #expect(!makeViewModel(habit: habit, date: yesterday).isFutureDate)
    }

    @Test("updateState syncs after external entry mutations")
    func updateStateSyncs() {
        let habit = makeHabit()
        let date = Date()
        let viewModel = makeViewModel(habit: habit, date: date)

        habit.completion.append(HabitEntry(date: date))
        viewModel.updateState()
        #expect(viewModel.completedCount == 1)
        #expect(viewModel.isCompletedForToday)

        habit.completion.removeAll()
        viewModel.updateState()
        #expect(viewModel.completedCount == 0)
        #expect(!viewModel.isCompletedForToday)
    }

    @Test("Allows switching active date and recomputes counts")
    func dateSyncUpdatesCounts() throws {
        let habit = makeHabit()
        let today = Date()
        let yesterday = try #require(Calendar.current.date(byAdding: .day, value: -1, to: today))
        habit.addCompletion(date: yesterday)

        let viewModel = makeViewModel(habit: habit, date: today)
        #expect(viewModel.completedCount == 0)

        viewModel.updateDate(yesterday)
        #expect(viewModel.completedCount == 1)
        #expect(viewModel.isCompletedForToday)
    }

    private func makeViewModel(habit: Habit, date: Date) -> HabitRowViewModel {
        HabitRowViewModel(
            habit: habit,
            date: date,
            modelContext: modelContext,
            errorHandler: errorHandler,
            dateUtils: dateUtils
        )
    }

    private func makeHabit(
        name: String = "Test Habit",
        type: HabitType = .oncePerDay
    ) -> Habit {
        let habit = Habit(
            name: name,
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
