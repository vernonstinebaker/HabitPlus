// Your imports remain the same
import SwiftUI
import SwiftData
import Foundation

@Model
final class Habit {
    var name: String
    var desc: String
    var color: String
    var type: HabitType
    var allowsNote: Bool
    var history: [HabitEntry]
    var creationDate: Date
    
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
    
    func addEntry(date: Date, completed: Bool) {
        let calendar = Calendar.current
        let startOfDay = calendar.startOfDay(for: date)
        
        history.removeAll { entry in
            calendar.isDate(entry.date, inSameDayAs: startOfDay)
        }
        
        let entry = HabitEntry(date: startOfDay, completed: completed)
        history.append(entry)
    }
}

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

@Model
final class HabitEntry {
    var date: Date
    var completed: Bool
    
    init(date: Date, completed: Bool) {
        self.date = date
        self.completed = completed
    }
}

