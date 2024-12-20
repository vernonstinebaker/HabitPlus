import SwiftUI
import SwiftData

@Model
final class Habit {
    // MARK: - Properties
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
    
    // MARK: - Computed Properties
    var colorValue: Color {
        get { Color(hex: color) }
        set { color = newValue.toHex() ?? "#000000" }
    }
    
    // MARK: - Initialization
    init(name: String, desc: String, color: Color, type: HabitType, targetPerDay: Int, allowsNote: Bool) {
        self.name = name
        self.desc = desc
        self.color = color.toHex() ?? "#000000"
        self.type = type
        self.targetPerDay = targetPerDay
        self.allowsNote = allowsNote
        self.completions = []
    }
    
    // MARK: - Public Methods
    func updateCompletionForDate(_ date: Date, count: Int) {
        guard isValidForDate(date) else { return }
        
        let calendar = Calendar.current
        let startOfDay = calendar.startOfDay(for: date)
        
        if let existingCompletion = findCompletion(for: startOfDay) {
            handleExistingCompletion(existingCompletion, newCount: count)
        } else if count > 0 {
            createNewCompletion(date: startOfDay, count: count)
        }
        
        updateStreak(for: date, count: count)
    }
    
    func completionCountForDate(_ date: Date) -> Int {
        guard isValidForDate(date) else { return 0 }
        return findCompletion(for: Calendar.current.startOfDay(for: date))?.count ?? 0
    }
    
    // MARK: - Private Methods
    private func isValidForDate(_ date: Date) -> Bool {
        deletionDate == nil || date < deletionDate!
    }
    
    private func findCompletion(for date: Date) -> HabitCompletion? {
        completions.first { completion in
            Calendar.current.isDate(completion.date, inSameDayAs: date)
        }
    }
    
    private func handleExistingCompletion(_ completion: HabitCompletion, newCount: Int) {
        let countDiff = newCount - completion.count
        totalCompletions += countDiff
        
        if newCount == 0 {
            completions.removeAll { completion in
                completion.id == completion.id
            }
        } else {
            completion.count = newCount
        }
    }
    
    private func createNewCompletion(date: Date, count: Int) {
        let newCompletion = HabitCompletion(habit: self, date: date, count: count)
        completions.append(newCompletion)
        totalCompletions += count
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
}

// MARK: - Supporting Types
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
