import SwiftData
import SwiftUI

@Observable @MainActor
final class HabitFormViewModel {
    var name: String = ""
    var desc: String = ""
    var selectedColor: Color = .blue
    var selectedDays: DaySelection = .all
    var isMultiplePerDay: Bool = false
    var targetCount: Int = 3
    var allowsNote: Bool = false
    var hasReminder: Bool = false
    var reminderTime: Date = HabitFormViewModel.defaultReminderTime()
    var isArchived: Bool = false

    private(set) var isEditing: Bool = false
    private let existingHabit: Habit?
    private let startDate: Date?

    var trimmedName: String {
        name.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var isValid: Bool {
        !trimmedName.isEmpty && selectedDays != .none
    }

    func hasDuplicateName(in existingHabits: [Habit]) -> Bool {
        let candidate = trimmedName
        guard !candidate.isEmpty else { return false }

        return existingHabits.contains { habit in
            habit.name.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() == candidate.lowercased()
                && habit !== existingHabit
        }
    }

    func isValid(existingHabits: [Habit]) -> Bool {
        isValid && !hasDuplicateName(in: existingHabits)
    }

    func validationMessage(existingHabits: [Habit]) -> String? {
        if trimmedName.isEmpty {
            return "Please enter a habit name."
        }
        if hasDuplicateName(in: existingHabits) {
            return "A habit with this name already exists."
        }
        if selectedDays == .none {
            return "Please select at least one day."
        }
        return nil
    }

    init(startDate: Date? = nil) {
        existingHabit = nil
        self.startDate = startDate
    }

    init(habit: Habit) {
        existingHabit = habit
        startDate = nil
        isEditing = true
        name = habit.name
        desc = habit.desc
        selectedColor = Color(hex: habit.color)
        selectedDays = habit.selectedDays
        allowsNote = habit.allowsNote
        hasReminder = habit.reminderTime != nil
        isArchived = habit.isArchived

        if let time = habit.reminderTime {
            reminderTime = time
        }

        switch habit.type {
        case .oncePerDay:
            isMultiplePerDay = false
            targetCount = 3
        case let .multipleTimesPerDay(count):
            isMultiplePerDay = true
            targetCount = count
        }
    }

    @discardableResult
    func save(modelContext: ModelContext) -> Habit {
        let cleanedName = trimmedName
        let cleanedDesc = desc.trimmingCharacters(in: .whitespacesAndNewlines)
        let habitType: HabitType = isMultiplePerDay ? .multipleTimesPerDay(count: targetCount) : .oncePerDay
        let finalReminderTime: Date? = hasReminder ? reminderTime : nil

        if let habit = existingHabit {
            habit.name = cleanedName
            habit.desc = cleanedDesc
            habit.color = selectedColor.toHex() ?? "#000000"
            habit.selectedDays = selectedDays
            habit.type = habitType
            habit.allowsNote = allowsNote
            habit.reminderTime = finalReminderTime
            habit.isArchived = isArchived
            return habit
        }

        let newHabit = Habit(
            name: cleanedName,
            desc: cleanedDesc,
            color: selectedColor,
            type: habitType,
            targetPerDay: isMultiplePerDay ? targetCount : 1,
            allowsNote: allowsNote,
            selectedDays: selectedDays,
            reminderTime: finalReminderTime,
            isArchived: isArchived,
            creationDate: startDate ?? Date()
        )
        modelContext.insert(newHabit)
        return newHabit
    }

    private static func defaultReminderTime() -> Date {
        Calendar.current.date(bySettingHour: 9, minute: 0, second: 0, of: Date()) ?? Date()
    }
}
