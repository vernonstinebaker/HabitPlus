import SwiftUI
import SwiftData

enum HabitType: String, Codable, CaseIterable {
    case oncePerDay = "Once Per Day"
    case multiplePerDay = "Multiple Per Day"
}

@Model
final class HabitCompletion {
    // Make habit optional with a default value for deletion
    @Relationship(deleteRule: .nullify, inverse: \Habit.completions)
    var habit: Habit?
    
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
    // Properties remain the same
    var name: String
    var desc: String
    var color: String
    var type: HabitType
    var targetPerDay: Int
    var allowsNote: Bool
    var creationDate: Date
    
    @Relationship(deleteRule: .cascade) var completions: [HabitCompletion]
    @Attribute(.ephemeral) var currentStreak: Int = 0
    var longestStreak: Int = 0
    var lastCompletionDate: Date?
    var deletionDate: Date?
    
    // Add computed property for active status
    var isActive: Bool {
        deletionDate == nil
    }
    
    var totalCompletions: Int {
        completions.reduce(0) { sum, completion in sum + completion.count }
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
        self.targetPerDay = targetPerDay
        self.allowsNote = allowsNote
        self.completions = []
        self.creationDate = Date()
    }
    
    func updateCompletionForDate(_ date: Date, count: Int) throws {
        let calendar = Calendar.current
        let startOfDay = calendar.startOfDay(for: date)
        
        // Add validation
        guard date >= calendar.startOfDay(for: creationDate) else {
            throw HabitError.dateBeforeCreation
        }
        
        guard deletionDate == nil || date < deletionDate! else {
            throw HabitError.habitInactive
        }
        
        // Find existing completion
        if let existingCompletion = completions.first(where: {
            calendar.isDate($0.date, inSameDayAs: startOfDay)
        }) {
            if count == 0 {
                // Set habit to nil before removing
                existingCompletion.habit = nil
                completions.removeAll(where: { $0.id == existingCompletion.id })
            } else {
                existingCompletion.count = count
            }
        } else if count > 0 {
            let newCompletion = HabitCompletion(habit: self, date: startOfDay, count: count)
            completions.append(newCompletion)
        }
        
        updateStreak(for: date, count: count)
    }
    
    private func updateStreak(for date: Date, count: Int) {
        let calendar = Calendar.current
        let targetMet = count >= targetPerDay
        
        if targetMet {
            if let lastDate = lastCompletionDate,
               let previousDay = calendar.date(byAdding: .day, value: -1, to: date),
               calendar.isDate(lastDate, inSameDayAs: previousDay) {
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
        let calendar = Calendar.current
        guard date >= calendar.startOfDay(for: creationDate),
              deletionDate == nil || date < deletionDate! else {
            return 0
        }
        
        return completions.first(where: {
            calendar.isDate($0.date, inSameDayAs: date)
        })?.count ?? 0
    }
}

// Custom error handling
enum HabitError: LocalizedError {
    case dateBeforeCreation
    case habitInactive
    
    var errorDescription: String? {
        switch self {
        case .dateBeforeCreation:
            "Cannot update completion before habit creation date"
        case .habitInactive:
            "Cannot update completion for inactive habit"
        }
    }
}

