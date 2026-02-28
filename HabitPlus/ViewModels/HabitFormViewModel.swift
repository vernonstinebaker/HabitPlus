import SwiftUI
import SwiftData

@Observable @MainActor
class HabitFormViewModel {
    var name: String = ""
    var desc: String = ""
    var selectedColor: Color = .blue
    var selectedDays: DaySelection = .all
    var isMultiplePerDay: Bool = false
    var targetCount: Int = 3
    var allowsNote: Bool = false
    var hasReminder: Bool = false
    var reminderTime: Date = Calendar.current.date(bySettingHour: 9, minute: 0, second: 0, of: Date())!
    var isArchived: Bool = false
    
    private(set) var isEditing: Bool = false
    private var existingHabit: Habit?
    private var startDate: Date?
    
    var isValid: Bool {
        !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            && selectedDays != .none
    }
    
    init(startDate: Date? = nil) {
        self.startDate = startDate
    }
    
    init(habit: Habit) {
        self.existingHabit = habit
        self.isEditing = true
        self.name = habit.name
        self.desc = habit.desc
        self.selectedColor = Color(hex: habit.color)
        self.selectedDays = habit.selectedDays
        self.allowsNote = habit.allowsNote
        self.hasReminder = habit.reminderTime != nil
        self.isArchived = habit.isArchived
        
        if let time = habit.reminderTime {
            self.reminderTime = time
        }
        
        switch habit.type {
        case .oncePerDay:
            self.isMultiplePerDay = false
            self.targetCount = 3
        case .multipleTimesPerDay(let count):
            self.isMultiplePerDay = true
            self.targetCount = count
        }
    }
    
    func save(modelContext: ModelContext) {
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedDesc = desc.trimmingCharacters(in: .whitespacesAndNewlines)
        let habitType: HabitType = isMultiplePerDay ? .multipleTimesPerDay(count: targetCount) : .oncePerDay
        let finalReminderTime: Date? = hasReminder ? reminderTime : nil
        
        if let habit = existingHabit {
            habit.name = trimmedName
            habit.desc = trimmedDesc
            habit.color = selectedColor.toHex() ?? "#000000"
            habit.selectedDays = selectedDays
            habit.type = habitType
            habit.allowsNote = allowsNote
            habit.reminderTime = finalReminderTime
            habit.isArchived = isArchived
        } else {
            let creationDate = startDate ?? Date()
            let newHabit = Habit(
                name: trimmedName,
                desc: trimmedDesc,
                color: selectedColor,
                type: habitType,
                targetPerDay: isMultiplePerDay ? targetCount : 1,
                allowsNote: allowsNote,
                selectedDays: selectedDays,
                reminderTime: finalReminderTime,
                isArchived: isArchived,
                creationDate: creationDate
            )
            modelContext.insert(newHabit)
        }
    }
}
