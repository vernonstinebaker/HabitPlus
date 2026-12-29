import Foundation
@testable import HabitPlus
import SwiftData
import SwiftUI
import Testing

@Suite("MonthDetailViewModel Tests")
@MainActor
struct MonthDetailViewModelTests {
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

    @Test("Navigates forward, backward, and across year boundaries")
    func monthNavigation() {
        let habit = makeHabit()
        let viewModel = MonthDetailViewModel(
            habit: habit,
            year: 2025,
            month: 1,
            errorHandler: errorHandler,
            dateUtils: dateUtils
        )

        viewModel.navigateMonth(forward: true)
        #expect(viewModel.selectedYear == 2025)
        #expect(viewModel.selectedMonth == 2)

        viewModel.navigateMonth(forward: false)
        viewModel.navigateMonth(forward: false)
        #expect(viewModel.selectedYear == 2024)
        #expect(viewModel.selectedMonth == 12)

        viewModel.navigateMonth(forward: true)
        #expect(viewModel.selectedYear == 2025)
        #expect(viewModel.selectedMonth == 1)
    }

    @Test("Toggles once-per-day and cycles multi-per-day completions")
    func toggleCompletion() {
        let once = makeHabit(type: .oncePerDay)
        let onceVM = MonthDetailViewModel(
            habit: once,
            year: 2025,
            month: 1,
            errorHandler: errorHandler,
            dateUtils: dateUtils
        )
        onceVM.toggleCompletion(for: 15)
        #expect(once.completion.count == 1)
        onceVM.toggleCompletion(for: 15)
        #expect(once.completion.isEmpty)

        let multi = makeHabit(type: .multipleTimesPerDay(count: 3))
        let multiVM = MonthDetailViewModel(
            habit: multi,
            year: 2025,
            month: 1,
            errorHandler: errorHandler,
            dateUtils: dateUtils
        )
        multiVM.toggleCompletion(for: 15)
        multiVM.toggleCompletion(for: 15)
        multiVM.toggleCompletion(for: 15)
        #expect(multi.completion.count == 3)
        multiVM.toggleCompletion(for: 15)
        #expect(multi.completion.isEmpty)
    }

    @Test("Ignores toggles on future dates")
    func ignoresFutureDates() {
        let habit = makeHabit()
        let viewModel = MonthDetailViewModel(
            habit: habit,
            year: 2099,
            month: 1,
            errorHandler: errorHandler,
            dateUtils: dateUtils
        )
        viewModel.toggleCompletion(for: 1)
        #expect(habit.completion.isEmpty)
    }

    @Test("Computes monthly stats and cross-month max streak accurately")
    func monthlyStatistics() throws {
        let habit = makeHabit(type: .multipleTimesPerDay(count: 2))
        let viewModel = MonthDetailViewModel(
            habit: habit,
            year: 2025,
            month: 1,
            errorHandler: errorHandler,
            dateUtils: dateUtils
        )

        for day in 1 ... 5 {
            let date = try dateFrom(year: 2025, month: 1, day: day)
            habit.addCompletion(date: date)
            habit.addCompletion(date: date)
        }
        try habit.addCompletion(date: dateFrom(year: 2025, month: 1, day: 10)) // partial
        let dec31 = try dateFrom(year: 2024, month: 12, day: 31)
        habit.addCompletion(date: dec31)
        habit.addCompletion(date: dec31)

        #expect(viewModel.getCompletedDays().count == 5)
        #expect(viewModel.maxStreak == 6)
        #expect(viewModel.currentStreak == 0)
    }

    @Test("Surfaces non-empty completion notes for the selected month in chronological order")
    func notesForSelectedMonth() throws {
        let habit = makeHabit(allowsNote: true)
        let jan2 = try dateFrom(year: 2025, month: 1, day: 2)
        let jan10 = try dateFrom(year: 2025, month: 1, day: 10)
        let feb1 = try dateFrom(year: 2025, month: 2, day: 1)

        habit.addCompletion(date: jan10, note: "Later note")
        habit.addCompletion(date: jan2, note: "Earlier note")
        try habit.addCompletion(date: dateFrom(year: 2025, month: 1, day: 5), note: "   ")
        habit.addCompletion(date: feb1, note: "Next month note")

        let viewModel = MonthDetailViewModel(
            habit: habit,
            year: 2025,
            month: 1,
            errorHandler: errorHandler,
            dateUtils: dateUtils
        )
        #expect(viewModel.notesForMonth().map(\.note) == ["Earlier note", "Later note"])
    }

    private func makeHabit(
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

    private func dateFrom(year: Int, month: Int, day: Int) throws -> Date {
        try #require(Calendar.current.date(from: DateComponents(year: year, month: month, day: day)))
    }
}
