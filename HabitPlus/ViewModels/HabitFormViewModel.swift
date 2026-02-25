import SwiftUI
import SwiftData

@Observable @MainActor
class HabitFormViewModel {
    var name = ""
    var desc = ""
    var color = Color.blue
    var isMultiplePerDay = false
    var targetCount = 1
    var allowsNote = false
    var hasSpecificDays = false
    var selectedDays: DaySelection = .all
    
    private var habit: Habit?
    private var startDate: Date?
    var isEditing: Bool { habit != nil }
    var isValid: Bool { !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
        
    init(startDate: Date? = nil) {
        self.startDate = startDate
    }
    
    init(habit: Habit) {
        self.habit = habit
        self.name = habit.name
        self.desc = habit.desc
        self.color = Color(hex: habit.color)
        if case let .multipleTimesPerDay(count) = habit.type {
            self.isMultiplePerDay = true
            self.targetCount = count
        }
        self.allowsNote = habit.allowsNote
        self.selectedDays = habit.selectedDays
        self.hasSpecificDays = habit.selectedDays != .all
    }
    
    func save(modelContext: ModelContext) {
        let type: HabitType = isMultiplePerDay ? .multipleTimesPerDay(count: targetCount) : .oncePerDay
        
        // If no specific days selected, default to all days
        let daysToSave = hasSpecificDays ? selectedDays : .all
        
        if let existingHabit = habit {
            existingHabit.name = name.trimmingCharacters(in: .whitespacesAndNewlines)
            existingHabit.desc = desc.trimmingCharacters(in: .whitespacesAndNewlines)
            existingHabit.color = color.toHex() ?? "#000000"
            existingHabit.type = type
            existingHabit.allowsNote = allowsNote
            existingHabit.selectedDays = daysToSave
        } else {
            let newHabit = Habit(
                name: name.trimmingCharacters(in: .whitespacesAndNewlines),
                desc: desc.trimmingCharacters(in: .whitespacesAndNewlines),
                color: color,
                type: type,
                targetPerDay: targetCount,
                allowsNote: allowsNote,
                selectedDays: daysToSave
            )
            if let startDate = startDate {
                newHabit.creationDate = startDate
            }
            modelContext.insert(newHabit)
        }
    }
}