import SwiftUI
import SwiftData

@Model
final class Habit {
    var name: String
    var desc: String
    var color: String
    var type: HabitType
    var targetPerDay: Int
    var allowsNote: Bool
    @Relationship(deleteRule: .cascade) var completions: [HabitCompletion]
    var totalCompletions: Int {
        completions.reduce(0) { $0 + $1.count }
    }

    var currentStreak: Int {
        calculateStreak(for: Date())
    }

    var longestStreak: Int {
        calculateLongestStreak()
    }

    var lastCompletionDate: Date?
    var deletionDate: Date?

    private func calculateStreak(for date: Date) -> Int {
        let calendar = Calendar.current
        var streak = 0
        var currentDate = date
        
        while true {
            if let lastDate = lastCompletionDate,
               calendar.isDate(lastDate, inSameDayAs: currentDate) {
                streak += 1
                currentDate = calendar.date(byAdding: .day, value: -1, to: currentDate)!
            } else {
                break
            }
        }
        return streak
    }

    private func calculateLongestStreak() -> Int {
        let calendar = Calendar.current
        var longest = 0
        var current = 0
        var currentDate = Date()
        
        while true {
            if let lastDate = lastCompletionDate,
               calendar.isDate(lastDate, inSameDayAs: currentDate) {
                current += 1
                currentDate = calendar.date(byAdding: .day, value: -1, to: currentDate)!
            } else {
                longest = max(longest, current)
                current = 0
                if currentDate < calendar.startOfDay(for: Date(timeIntervalSince1970: 0)) {
                    break
                }
                currentDate = calendar.date(byAdding: .day, value: -1, to: currentDate)!
            }
        }
        return longest
    }
    
    init(name: String, desc: String, color: Color, type: HabitType, targetPerDay: Int, allowsNote: Bool) {
        self.name = name
        self.desc = desc
        self.color = color.toHex() ?? "#000000"
        self.type = type
        self.targetPerDay = targetPerDay
        self.allowsNote = allowsNote
        self.completions = []
    }
    
    func updateCompletionForDate(_ date: Date, count: Int) {
        guard deletionDate == nil || date < deletionDate! else { return }
        
        let calendar = Calendar.current
        let startOfDay = calendar.startOfDay(for: date)
        
        print("Habit: Updating completion for \(name) on \(startOfDay). New count: \(count)")
        
        if let existingCompletion = completions.first(where: { calendar.isDate($0.date, inSameDayAs: startOfDay) }) {
            totalCompletions += count - existingCompletion.count
            existingCompletion.count = count
            if count == 0 {
                completions.removeAll(where: { $0.id == existingCompletion.id })
            }
        } else if count > 0 {
            let newCompletion = HabitCompletion(habit: self, date: startOfDay, count: count)
            completions.append(newCompletion)
            totalCompletions += count
        }
        
        updateStreak(for: date, count: count)
        
        print("Habit: After update for \(name), total completions: \(totalCompletions)")
    }
    
    private func updateStreak(for date: Date, count: Int) {
        let calendar = Calendar.current
        let targetMet = count >= targetPerDay
        
        if targetMet {
            if let lastDate = lastCompletionDate,
               calendar.isDate(lastDate, inSameDayAs: calendar.date(byAdding: .day, value: -1, to: date)!) {
                currentStreak += 1
            } else {
                currentStreak = 1
            }
            lastCompletionDate = date
            longestStreak = max(longestStreak, currentStreak)
        } else {
            currentStreak = 0
        }
    }
    
    func completionCountForDate(_ date: Date) -> Int {
        guard deletionDate == nil || date < deletionDate! else { return 0 }
        
        let calendar = Calendar.current
        return completions.first(where: { calendar.isDate($0.date, inSameDayAs: date) })?.count ?? 0
    }
}

enum HabitType: String, Codable {
    case oneAndDone
    case multiplePerDay
}

@Model
final class HabitCompletion {
    @Relationship(deleteRule: .cascade, inverse: \Habit.completions) var habit: Habit?
    var date: Date
    var count: Int
    
    init(habit: Habit, date: Date, count: Int) {
        self.habit = habit
        self.date = date
        self.count = count
    }
}

