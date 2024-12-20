import SwiftUI
import SwiftData

enum HabitType: String, Codable {
    case oncePerDay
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

@Model
final class Habit {
    var name: String
    var desc: String
    var color: String
    var type: HabitType
    var targetPerDay: Int
    var allowsNote: Bool
    @Relationship(deleteRule: .cascade) var completions: [HabitCompletion]
    var totalCompletions: Int = 0
    var currentStreak: Int = 0
    var longestStreak: Int = 0
    var lastCompletionDate: Date?
    var deletionDate: Date?
    var creationDate: Date
    
    init(name: String, desc: String, color: Color, type: HabitType, targetPerDay: Int, allowsNote: Bool) {
        self.name = name
        self.desc = desc
        self.color = color.toHex() ?? "#000000"
        self.type = type
        self.targetPerDay = targetPerDay
        self.allowsNote = allowsNote
        self.completions = []
        self.creationDate = Date()
    }
    
    func updateCompletionForDate(_ date: Date, count: Int) {
        // Don't allow completions before creation date
        guard date >= Calendar.current.startOfDay(for: creationDate) else { return }
        guard deletionDate == nil || date < deletionDate! else { return }
        
        let calendar = Calendar.current
        let startOfDay = calendar.startOfDay(for: date)
        
        if let existingCompletion = completions.first(where: { completion in
            calendar.isDate(completion.date, inSameDayAs: startOfDay)
        }) {
            totalCompletions += count - existingCompletion.count
            existingCompletion.count = count
            if count == 0 {
                completions.removeAll(where: { completion in
                    completion.id == existingCompletion.id
                })
            }
        } else if count > 0 {
            let newCompletion = HabitCompletion(habit: self, date: startOfDay, count: count)
            completions.append(newCompletion)
            totalCompletions += count
        }
        
        updateStreak(for: date, count: count)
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
        // Don't show completions before creation date
        guard date >= Calendar.current.startOfDay(for: creationDate) else { return 0 }
        guard deletionDate == nil || date < deletionDate! else { return 0 }
        
        let calendar = Calendar.current
        return completions.first(where: { completion in
            calendar.isDate(completion.date, inSameDayAs: date)
        })?.count ?? 0
    }
}
