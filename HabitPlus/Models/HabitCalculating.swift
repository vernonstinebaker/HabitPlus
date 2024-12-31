import Foundation

protocol HabitCalculating {
    func getLongestStreak(for habit: Habit) -> (start: Date, end: Date, length: Int)?
    func getCurrentStreak(for habit: Habit) -> (start: Date, end: Date, length: Int)?
    func getCompletedDaysForMonth(for habit: Habit, year: Int, month: Int) -> [Date]
    func getCompletedDaysForYear(for habit: Habit, year: Int) -> [Date]
    func getCompletionPercentage(for habit: Habit, date: Date) -> Double
    func isCompleted(_ habit: Habit, for date: Date) -> Bool
}
