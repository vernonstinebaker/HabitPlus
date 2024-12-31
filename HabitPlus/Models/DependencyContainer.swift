import SwiftUI
import SwiftData

final class DependencyContainer {
    static let shared = DependencyContainer()
    
    private init() {}
    
    // MARK: - HabitCalculator
    static let habitCalculator = HabitCalculator()
    
    // MARK: - ViewModels
    @MainActor
    func makeCalendarViewModel() -> CalendarViewModel {
        CalendarViewModel()
    }
    
    @MainActor
    func makeHabitFormViewModel(startDate: Date? = nil) -> HabitFormViewModel {
        HabitFormViewModel(startDate: startDate)
    }
    
    @MainActor
    func makeHabitFormViewModel(habit: Habit) -> HabitFormViewModel {
        HabitFormViewModel(habit: habit)
    }
    
    @MainActor
    func makeHabitOverviewViewModel(habit: Habit) -> HabitOverviewViewModel {
        HabitOverviewViewModel(habit: habit)
    }
    
    @MainActor
    func makeHabitRowViewModel(habit: Habit, date: Date, modelContext: ModelContext) -> HabitRowViewModel {
        HabitRowViewModel(habit: habit, date: date, modelContext: modelContext)
    }
    
    @MainActor
    func makeMonthDetailViewModel(habit: Habit, year: Int, month: Int) -> MonthDetailViewModel {
        MonthDetailViewModel(habit: habit, year: year, month: month)
    }
    
    @MainActor
    func makeMonthGridViewModel(habit: Habit, year: Int, month: Int) -> MonthGridViewModel {
        MonthGridViewModel(habit: habit, year: year, month: month)
    }
}
