// Your imports remain the same
import SwiftUI
import SwiftData
import Foundation

@Model
final class Habit {
    // Properties remain the same
    var name: String
    var desc: String
    var color: String
    var type: HabitType
    var allowsNote: Bool
    var history: [HabitEntry]
    var creationDate: Date
    
    // Computed properties remain the same
    var currentStreak: Int {
        HabitCalculator.getCurrentStreak(for: self)?.length ?? 0
    }
    
    var longestStreak: Int {
        HabitCalculator.getLongestStreak(for: self)?.length ?? 0
    }
    
    // Init remains the same
    init(
        name: String,
        desc: String,
        color: Color,
        type: HabitType,
        targetPerDay: Int,
        allowsNote: Bool
    ) {
        self.name = name
        self.desc = desc
        self.color = color.toHex() ?? "#000000"
        self.type = type
        self.allowsNote = allowsNote
        self.history = []
        self.creationDate = Date()
    }
    
    // Update addEntry to handle multiple completions per day
    func addEntry(date: Date, completed: Bool) {
        let calendar = Calendar.current
        let startOfDay = calendar.startOfDay(for: date)
        
        if case .oncePerDay = type {
            // For once per day, replace existing entries
            history.removeAll { entry in
                calendar.isDate(entry.date, inSameDayAs: startOfDay)
            }
        } else if let entry = history.first(where: { calendar.isDate($0.date, inSameDayAs: startOfDay) }) {
            // For multiple per day, update last entry's completion status
            entry.completed = completed
        }
        
        // Add new entry
        let entry = HabitEntry(date: startOfDay, completed: completed)
        history.append(entry)
    }
}

// HabitType enum remains the same
enum HabitType: Codable, Hashable {
    case oncePerDay
    case multipleTimesPerDay(count: Int)
    
    static func == (lhs: HabitType, rhs: HabitType) -> Bool {
        switch (lhs, rhs) {
        case (.oncePerDay, .oncePerDay):
            return true
        case let (.multipleTimesPerDay(count1), .multipleTimesPerDay(count2)):
            return count1 == count2
        default:
            return false
        }
    }
    
    func hash(into hasher: inout Hasher) {
        switch self {
        case .oncePerDay:
            hasher.combine(0)
        case .multipleTimesPerDay(let count):
            hasher.combine(1)
            hasher.combine(count)
        }
    }
}

// HabitEntry model remains the same
@Model
final class HabitEntry {
    var date: Date
    var completed: Bool
    
    init(date: Date, completed: Bool) {
        self.date = date
        self.completed = completed
    }
}

// End of file. No additional code.
