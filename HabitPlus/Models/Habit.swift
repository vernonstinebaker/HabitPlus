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
    var completion: [HabitEntry]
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
