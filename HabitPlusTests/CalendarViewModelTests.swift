import Foundation
@testable import HabitPlus
import SwiftData
import SwiftUI
import Testing

@Suite("CalendarViewModel Tests")
@MainActor
struct CalendarViewModelTests {
    private let modelContainer: ModelContainer
    private let modelContext: ModelContext
    private let errorHandler = ErrorHandler()
    private let dateUtils = DateUtils.shared
    private let viewModel: CalendarViewModel

    init() throws {
        let schema = Schema([Habit.self, HabitEntry.self])
        let configuration = ModelConfiguration(isStoredInMemoryOnly: true)
        modelContainer = try ModelContainer(for: schema, configurations: configuration)
        modelContext = ModelContext(modelContainer)
        viewModel = CalendarViewModel(errorHandler: errorHandler, dateUtils: dateUtils)
    }

    @Test("Initialization sets selected date to today")
    func initialization() {
        #expect(Calendar.current.isDateInToday(viewModel.selectedDate))
        #expect(viewModel.selectedStartDate == nil)
        #expect(!viewModel.showingAddHabit)
    }

    @Test("Long press selects date and opens add-habit sheet")
    func handleLongPress() throws {
        let testDate = try #require(dateUtils.dateFromComponents(year: 2025, month: 1, day: 15))
        viewModel.handleLongPress(testDate)

        #expect(viewModel.selectedDate == testDate)
        #expect(viewModel.selectedStartDate == testDate)
        #expect(viewModel.showingAddHabit)
    }

    @Test("filteredHabits returns only habits created on or before selected date and scheduled on that weekday")
    func filteredHabitsByCreationAndWeekday() throws {
        // Use a known Monday (2025-01-06) for deterministic weekday filtering.
        let monday = try #require(dateUtils.dateFromComponents(year: 2025, month: 1, day: 6))
        let sunday = try #require(Calendar.current.date(byAdding: .day, value: -1, to: monday))
        let tuesday = try #require(Calendar.current.date(byAdding: .day, value: 1, to: monday))
        viewModel.selectedDate = monday

        let createdMonday = makeHabit(name: "Created Mon", creationDate: monday, selectedDays: .all)
        let createdSunday = makeHabit(name: "Created Sun", creationDate: sunday, selectedDays: .weekdays)
        let weekendOnly = makeHabit(name: "Weekend Only", creationDate: sunday, selectedDays: .weekends)
        let futureHabit = makeHabit(name: "Created Tue", creationDate: tuesday, selectedDays: .all)

        let filtered = viewModel.filteredHabits(for: [createdMonday, createdSunday, weekendOnly, futureHabit])
        #expect(filtered.count == 2)
        #expect(filtered.contains(createdMonday))
        #expect(filtered.contains(createdSunday))
        #expect(!filtered.contains(weekendOnly))
        #expect(!filtered.contains(futureHabit))
    }

    @Test("filteredHabits returns empty array for empty input")
    func filteredHabitsEmpty() {
        #expect(viewModel.filteredHabits(for: []).isEmpty)
    }

    private func makeHabit(
        name: String,
        creationDate: Date,
        selectedDays: DaySelection = .all
    ) -> Habit {
        let habit = Habit(
            name: name,
            desc: "Test Description",
            color: .blue,
            type: .oncePerDay,
            targetPerDay: 1,
            allowsNote: false,
            selectedDays: selectedDays,
            creationDate: creationDate
        )
        modelContext.insert(habit)
        return habit
    }
}
