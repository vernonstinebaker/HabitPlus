import Foundation
@testable import HabitPlus
import SwiftData
import SwiftUI
import Testing

@Suite("MonthGridViewModel Tests")
@MainActor
struct MonthGridViewModelTests {
    private let modelContainer: ModelContainer
    private let modelContext: ModelContext
    private let errorHandler = ErrorHandler()
    private let dateUtils: DateUtils

    init() throws {
        let schema = Schema([Habit.self, HabitEntry.self])
        let configuration = ModelConfiguration(isStoredInMemoryOnly: true)
        modelContainer = try ModelContainer(for: schema, configurations: configuration)
        modelContext = ModelContext(modelContainer)

        var calendar = Calendar(identifier: .gregorian)
        calendar.firstWeekday = 1
        dateUtils = DateUtils(calendar: calendar)
    }

    @Test("Formats month name")
    func monthName() {
        let viewModel = MonthGridViewModel(
            habit: makeHabit(),
            year: 2023,
            month: 12,
            errorHandler: errorHandler,
            dateUtils: dateUtils
        )
        #expect(viewModel.monthName == "December")
    }

    @Test("Maps grid positions to calendar days accurately")
    func gridPositions() {
        let viewModel = MonthGridViewModel(
            habit: makeHabit(),
            year: 2023,
            month: 12,
            errorHandler: errorHandler,
            dateUtils: dateUtils
        )
        #expect(viewModel.dayForWeekAndWeekday(week: 0, weekday: 5) == 1)
        #expect(viewModel.dayForWeekAndWeekday(week: 5, weekday: 0) == 31)
        #expect(viewModel.dayForWeekAndWeekday(week: 2, weekday: 3) == 13)
        #expect(viewModel.dayForWeekAndWeekday(week: 0, weekday: 0) == nil)
    }

    @Test("Handles leap year February day counts")
    func leapYearDaysInMonth() {
        let habit = makeHabit()
        let nonLeap = MonthGridViewModel(
            habit: habit, year: 2023, month: 2, errorHandler: errorHandler, dateUtils: dateUtils
        )
        let leap = MonthGridViewModel(
            habit: habit, year: 2024, month: 2, errorHandler: errorHandler, dateUtils: dateUtils
        )
        #expect(nonLeap.daysInMonth == 28)
        #expect(leap.daysInMonth == 29)
    }

    @Test("Reports completion percentage per day")
    func completionPercentage() throws {
        let habit = makeHabit()
        let viewModel = MonthGridViewModel(
            habit: habit, year: 2023, month: 12, errorHandler: errorHandler, dateUtils: dateUtils
        )
        let dec1 = try #require(dateUtils.dateFromComponents(year: 2023, month: 12, day: 1))
        habit.addCompletion(date: dec1)

        #expect(viewModel.completionPercentage(for: 1) == 1.0)
        #expect(viewModel.completionPercentage(for: 2) == 0.0)
    }

    private func makeHabit() -> Habit {
        let habit = Habit(
            name: "Test Habit",
            desc: "Test Description",
            color: .blue,
            type: .oncePerDay,
            targetPerDay: 1,
            allowsNote: false,
            creationDate: Date(timeIntervalSinceNow: -86400 * 30)
        )
        modelContext.insert(habit)
        return habit
    }
}
