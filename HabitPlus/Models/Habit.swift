import SwiftUI
import SwiftData

enum HabitType: String, Codable, CaseIterable {
    case oncePerDay = "Once Per Day"
    case multiplePerDay = "Multiple Per Day"
}

@Model
final class HabitCompletion {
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
        // Convert dates to start of day for comparison
        let calendar = Calendar.current
        let startOfDay = calendar.startOfDay(for: date)
        let startOfCreation = calendar.startOfDay(for: creationDate)
        
        // Validate date is not before creation
        guard startOfDay >= startOfCreation else {
            throw HabitError.dateBeforeCreation
        }
        
        guard deletionDate == nil || startOfDay < deletionDate! else {
            throw HabitError.habitInactive
        }
        
        // Update or remove completion
        if let existingCompletion = completions.first(where: {
            calendar.isDate($0.date, inSameDayAs: startOfDay)
        }) {
            if count == 0 {
                existingCompletion.habit = nil
                completions.removeAll(where: { $0.id == existingCompletion.id })
            } else {
                existingCompletion.count = count
            }
        } else if count > 0 {
            let newCompletion = HabitCompletion(habit: self, date: startOfDay, count: count)
            completions.append(newCompletion)
        }
        
        updateStreak()
    }
    
    private func updateStreak() {
        let calendar = Calendar.current
        // Remove unused today variable
        
        // Get valid completions where target was met
        let completedDates = completions
            .filter { $0.count >= targetPerDay }
            .map { calendar.startOfDay(for: $0.date) }
            .sorted(by: >)
        
        guard !completedDates.isEmpty else {
            currentStreak = 0
            return
        }
        
        // Change var to let since it's not mutated
        let currentDate = completedDates[0]
        var streak = 1
        var previousDate = calendar.date(byAdding: .day, value: -1, to: currentDate)!
        
        // Loop through remaining dates checking for consecutive days
        for date in completedDates.dropFirst() {
            if calendar.isDate(date, inSameDayAs: previousDate) {
                streak += 1
                previousDate = calendar.date(byAdding: .day, value: -1, to: date)!
            } else {
                break
            }
        }
        
        currentStreak = streak
        longestStreak = max(longestStreak, streak)
        lastCompletionDate = completedDates.first
    }
    
    func completionCountForDate(_ date: Date) -> Int {
        let calendar = Calendar.current
        let startOfDay = calendar.startOfDay(for: date)
        let startOfCreation = calendar.startOfDay(for: creationDate)
        
        guard startOfDay >= startOfCreation,
              deletionDate == nil || startOfDay < deletionDate! else {
            return 0
        }
        
        return completions.first(where: {
            calendar.isDate($0.date, inSameDayAs: startOfDay)
        })?.count ?? 0
    }
}

// Error handling remains the same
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

// End of file. No additional code.
