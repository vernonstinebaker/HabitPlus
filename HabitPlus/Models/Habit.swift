import SwiftUI
import SwiftData
import Foundation

/// Represents a streak period with start and end dates
@Model
final class StreakPeriod {
    var startDate: Date
    var endDate: Date
    var length: Int
    
    init(startDate: Date, endDate: Date, length: Int) {
        self.startDate = startDate
        self.endDate = endDate
        self.length = length
    }
}

/// A model representing a trackable habit with completion history and various metrics.
@Model
final class Habit {
    // MARK: - Properties
    
    /// The name of the habit
    var name: String
    /// Detailed description of the habit
    var desc: String
    /// Color representation in hex format
    var color: String
    /// Type of the habit (once per day or multiple times)
    var type: HabitType
    /// Whether the habit allows additional notes
    var allowsNote: Bool
    /// Array of completion entries
    var completion: [HabitEntry]
    /// Date when the habit was created
    var creationDate: Date
    
    var completed: Bool {
        HabitCalculator.isCompleted(self, for: Date())
    }
    
    var currentStreak: Int {
        HabitCalculator.getCurrentStreak(for: self)?.length ?? 0
    }
    
    var longestStreak: Int {
        HabitCalculator.getLongestStreak(for: self)?.length ?? 0
    }
    
    init(
        name: String,
        desc: String,
        color: Color,
        type: HabitType,
        targetPerDay: Int,
        allowsNote: Bool,
        creationDate: Date = Date()
    ) {
        self.name = name
        self.desc = desc
        self.color = color.toHex() ?? "#000000"
        self.type = type
        self.allowsNote = allowsNote
        self.completion = []
        self.creationDate = creationDate
    }
    
    func addCompletion(date: Date) {
        let calendar = Calendar.current
        let startOfDay = calendar.startOfDay(for: date)
        
        let todayCompletions = completion.filter { entry in
            calendar.isDate(entry.date, inSameDayAs: startOfDay)
        }
        
        switch type {
        case .oncePerDay:
            if todayCompletions.isEmpty {
                let entry = HabitEntry(date: startOfDay, completed: true)
                completion.append(entry)
            }
            
        case .multipleTimesPerDay(let targetCount):
            if todayCompletions.count < targetCount {
                let entry = HabitEntry(date: startOfDay, completed: true)
                completion.append(entry)
            }
        }
    }
    
    func removeCompletion(date: Date) {
        let calendar = Calendar.current
        let startOfDay = calendar.startOfDay(for: date)
        
        if case .oncePerDay = type {
            removeCompletionsForDay(startOfDay)
        } else if case .multipleTimesPerDay = type {
            let entriesForDay = completion.filter { entry in
                calendar.isDate(entry.date, inSameDayAs: startOfDay)
            }
            
            if let lastEntry = entriesForDay.last {
                completion.removeAll { entry in
                    entry === lastEntry
                }
            }
        }
    }
    
    private func removeCompletionsForDay(_ date: Date) {
        let calendar = Calendar.current
        completion.removeAll { entry in
            calendar.isDate(entry.date, inSameDayAs: date)
        }
    }
}
