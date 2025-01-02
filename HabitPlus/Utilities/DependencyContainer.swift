import SwiftUI
import SwiftData

final class DependencyContainer {
    static let shared = DependencyContainer()
    
    private init() {}
    
    // MARK: - Shared Dependencies
    let errorHandler = ErrorHandler()
    let dateUtils = DateUtils.shared
    
    @MainActor
    func makeCalendarViewModel() -> CalendarViewModel {
        CalendarViewModel(errorHandler: errorHandler, dateUtils: dateUtils)
    }
    
    @MainActor
    func makeHabitFormViewModel(startDate: Date? = nil) -> HabitFormViewModel {
        HabitFormViewModel(startDate: startDate, errorHandler: ErrorHandler())
    }

    @MainActor
    func makeHabitFormViewModel(habit: Habit) -> HabitFormViewModel {
        HabitFormViewModel(habit: habit, errorHandler: ErrorHandler())
    }
    
    @MainActor
    func makeHabitOverviewViewModel(habit: Habit) -> HabitOverviewViewModel {
        HabitOverviewViewModel(habit: habit, errorHandler: errorHandler, dateUtils: dateUtils)
    }
    
    @MainActor
    func makeHabitRowViewModel(habit: Habit, date: Date, modelContext: ModelContext) -> HabitRowViewModel {
        HabitRowViewModel(habit: habit, date: date, modelContext: modelContext, errorHandler: errorHandler, dateUtils: dateUtils)
    }
    
    @MainActor
    func makeMonthDetailViewModel(habit: Habit, year: Int, month: Int) -> MonthDetailViewModel {
        MonthDetailViewModel(habit: habit, year: year, month: month, errorHandler: errorHandler, dateUtils: dateUtils)
    }
    
    @MainActor
    func makeMonthGridViewModel(habit: Habit, year: Int, month: Int) -> MonthGridViewModel {
        MonthGridViewModel(habit: habit, year: year, month: month, errorHandler: errorHandler, dateUtils: dateUtils)
    }
}
