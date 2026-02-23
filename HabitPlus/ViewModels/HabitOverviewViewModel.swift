import SwiftUI
import SwiftData

@Observable @MainActor
final class HabitOverviewViewModel {
    var selectedYear: Int
    var habit: Habit
    
    private let errorHandler: ErrorHandler
    private let dateUtils: DateUtils
    
    init(habit: Habit, errorHandler: ErrorHandler, dateUtils: DateUtils) {
        self.habit = habit
        self.selectedYear = dateUtils.calendar.component(.year, from: Date())
        self.errorHandler = errorHandler
        self.dateUtils = dateUtils
    }
    
    func navigateYear(forward: Bool) {
        selectedYear = dateUtils.navigateYear(forward: forward, from: selectedYear)
    }
    
    func getStreakInfo() -> (currentStreak: Int, longestStreak: Int) {
        let currentStreak = habit.currentStreak
        let longestStreak = habit.longestStreak
        return (currentStreak, longestStreak)
    }
}
