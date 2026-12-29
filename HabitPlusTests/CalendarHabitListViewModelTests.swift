import Foundation
@testable import HabitPlus
import SwiftData
import SwiftUI
import Testing

@Suite("CalendarHabitListViewModel Tests")
@MainActor
struct CalendarHabitListViewModelTests {
    private let modelContainer: ModelContainer
    private let modelContext: ModelContext
    private let errorHandler = ErrorHandler()

    init() throws {
        let schema = Schema([Habit.self, HabitEntry.self])
        let configuration = ModelConfiguration(isStoredInMemoryOnly: true)
        modelContainer = try ModelContainer(for: schema, configurations: configuration)
        modelContext = ModelContext(modelContainer)
    }

    @Test("Initialization retains habits, selected date, and error handler")
    func initialization() {
        let habit = Habit(
            name: "Test Habit",
            desc: "Test Description",
            color: .blue,
            type: .oncePerDay,
            targetPerDay: 1,
            allowsNote: false
        )
        modelContext.insert(habit)
        let selectedDate = Date()

        let viewModel = CalendarHabitListViewModel(
            habits: [habit],
            selectedDate: selectedDate,
            errorHandler: errorHandler
        )

        #expect(viewModel.habits.count == 1)
        #expect(viewModel.habits.first == habit)
        #expect(viewModel.selectedDate == selectedDate)
        #expect(viewModel.errorHandler === errorHandler)
    }
}
