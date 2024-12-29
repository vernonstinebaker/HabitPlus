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
    
    init(name: String, desc: String, color: Color, type: HabitType, targetPerDay: Int, allowsNote: Bool, creationDate: Date = Date()) {
        self.name = name
        self.desc = desc
        self.color = color.toHex() ?? "#000000"
        self.type = type
        self.allowsNote = allowsNote
        self.history = []
        self.creationDate = creationDate
    }
    
    func addEntry(date: Date, completed: Bool) {
        let calendar = Calendar.current
        let startOfDay = calendar.startOfDay(for: date)
        
        if case .oncePerDay = type {
            history.removeAll { entry in
                calendar.isDate(entry.date, inSameDayAs: startOfDay)
            }
        } else if let entry = history.first(where: { entry in
            calendar.isDate(entry.date, inSameDayAs: startOfDay)
        }) {
            entry.completed = completed
        }
        
        let entry = HabitEntry(date: startOfDay, completed: completed)
        history.append(entry)
    }
}

enum HabitType: Codable, Hashable {
    case oncePerDay
    case multipleTimesPerDay(count: Int)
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
