import SwiftData
import SwiftUI

@Observable @MainActor
final class CalendarViewModel {
    var selectedDate: Date
    var selectedStartDate: Date?
    var showingAddHabit = false

    private let errorHandler: ErrorHandler
    var dateUtils: DateUtils

    init(
        selectedDate: Date = Date(),
        errorHandler: ErrorHandler,
        dateUtils: DateUtils
    ) {
        self.selectedDate = dateUtils.startOfDay(for: selectedDate)
        self.errorHandler = errorHandler
        self.dateUtils = dateUtils
    }

    func handleLongPress(_ date: Date) {
        selectedStartDate = date
        selectedDate = date
        showingAddHabit = true
    }

    func selectToday() {
        selectedDate = dateUtils.startOfDay(for: Date())
    }

    func filteredHabits(for habits: [Habit]) -> [Habit] {
        let startOfSelectedDay = dateUtils.startOfDay(for: selectedDate)
        return habits.filter { habit in
            let startOfCreationDay = dateUtils.startOfDay(for: habit.creationDate)
            return startOfSelectedDay >= startOfCreationDay
                && habit.selectedDays.contains(selectedDate)
                && !habit.isArchived
        }
    }
}
