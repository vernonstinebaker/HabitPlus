import SwiftUI
import SwiftData

class HabitFormViewModel: ObservableObject {
    @Published var name = ""
    @Published var desc = ""
    @Published var color = Color.blue
    @Published var isMultiplePerDay = false
    @Published var targetCount = 1
    @Published var allowsNote = false
    
    private var habit: Habit?
    private var startDate: Date?
    var isEditing: Bool { habit != nil }
    var isValid: Bool { !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
    
    private let errorHandler: ErrorHandler
    
    init(startDate: Date? = nil, errorHandler: ErrorHandler) {
        self.startDate = startDate
        self.errorHandler = errorHandler
    }
    
    init(habit: Habit, errorHandler: ErrorHandler) {
        self.habit = habit
        self.name = habit.name
        self.desc = habit.desc
        self.color = Color(hex: habit.color)
        if case let .multipleTimesPerDay(count) = habit.type {
            self.isMultiplePerDay = true
            self.targetCount = count
        }
        self.allowsNote = habit.allowsNote
        self.errorHandler = errorHandler
    }
    
    func save(modelContext: ModelContext) {
        let type: HabitType = isMultiplePerDay ? .multipleTimesPerDay(count: targetCount) : .oncePerDay
        
        if let existingHabit = habit {
            existingHabit.name = name.trimmingCharacters(in: .whitespacesAndNewlines)
            existingHabit.desc = desc.trimmingCharacters(in: .whitespacesAndNewlines)
            existingHabit.color = color.toHex() ?? "#000000"
            existingHabit.type = type
            existingHabit.allowsNote = allowsNote
        } else {
            let newHabit = Habit(
                name: name.trimmingCharacters(in: .whitespacesAndNewlines),
                desc: desc.trimmingCharacters(in: .whitespacesAndNewlines),
                color: color,
                type: type,
                targetPerDay: targetCount,
                allowsNote: allowsNote
            )
            if let startDate = startDate {
                newHabit.creationDate = startDate
            }
            modelContext.insert(newHabit)
        }
    }
}
