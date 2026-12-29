import Foundation
import SwiftData
import SwiftUI

@Model
final class Habit {
    var name: String
    var desc: String
    var color: String
    var type: HabitType
    var allowsNote: Bool
    var completion: [HabitEntry]
    var creationDate: Date

    /// Store as Int for SwiftData compatibility, default to all days (127 = 0b1111111)
    var selectedDaysRaw: Int

    /// Optional reminder time for notifications (stored as seconds from midnight, -1 means no reminder)
    var reminderTimeRaw: Int

    /// Archiving - archived habits don't appear in daily list but data is preserved
    var isArchived: Bool

    var selectedDays: DaySelection {
        get { DaySelection(rawValue: selectedDaysRaw) }
        set { selectedDaysRaw = newValue.rawValue }
    }

    var reminderTime: Date? {
        get {
            guard reminderTimeRaw >= 0 else { return nil }
            let hours = reminderTimeRaw / 3600
            let minutes = (reminderTimeRaw % 3600) / 60
            var components = DateComponents()
            components.hour = hours
            components.minute = minutes
            return Calendar.current.date(from: components)
        }
        set {
            if let date = newValue {
                let components = Calendar.current.dateComponents([.hour, .minute], from: date)
                reminderTimeRaw = (components.hour ?? 0) * 3600 + (components.minute ?? 0) * 60
            } else {
                reminderTimeRaw = -1
            }
        }
    }

    var completed: Bool {
        HabitCalculator.isCompleted(self, for: Date())
    }

    var currentStreak: Int {
        HabitCalculator.getCurrentStreak(for: self)
    }

    var longestStreak: Int {
        HabitCalculator.getLongestStreak(for: self)
    }

    var isScheduledForToday: Bool {
        selectedDays.contains(Date())
    }

    init(
        name: String,
        desc: String,
        color: Color,
        type: HabitType,
        targetPerDay _: Int,
        allowsNote: Bool,
        selectedDays: DaySelection = .all,
        reminderTime: Date? = nil,
        isArchived: Bool = false,
        creationDate: Date = Date()
    ) {
        self.name = name
        self.desc = desc
        self.color = color.toHex() ?? "#000000"
        self.type = type
        self.allowsNote = allowsNote
        completion = []
        selectedDaysRaw = selectedDays.rawValue
        self.creationDate = creationDate
        self.isArchived = isArchived

        if let date = reminderTime {
            let components = Calendar.current.dateComponents([.hour, .minute], from: date)
            reminderTimeRaw = (components.hour ?? 0) * 3600 + (components.minute ?? 0) * 60
        } else {
            reminderTimeRaw = -1
        }
    }

    func addCompletion(date: Date, note: String? = nil) {
        let startOfDay = DateUtils.shared.startOfDay(for: date)

        let todayCompletions = completion.filter { entry in
            DateUtils.shared.isDate(entry.date, inSameDayAs: startOfDay)
        }

        switch type {
        case .oncePerDay:
            if todayCompletions.isEmpty {
                let entry = HabitEntry(date: startOfDay, note: note)
                completion.append(entry)
            }

        case let .multipleTimesPerDay(targetCount):
            if todayCompletions.count < targetCount {
                let entry = HabitEntry(date: startOfDay, note: note)
                completion.append(entry)
            }
        }
    }

    func removeCompletion(date: Date) {
        let startOfDay = DateUtils.shared.startOfDay(for: date)

        if case .oncePerDay = type {
            removeCompletionsForDay(startOfDay)
        } else if case .multipleTimesPerDay = type {
            let entriesForDay = completion.filter { entry in
                DateUtils.shared.isDate(entry.date, inSameDayAs: startOfDay)
            }

            if let lastEntry = entriesForDay.last {
                completion.removeAll { entry in
                    entry === lastEntry
                }
            }
        }
    }

    private func removeCompletionsForDay(_ date: Date) {
        completion.removeAll { entry in
            DateUtils.shared.isDate(entry.date, inSameDayAs: date)
        }
    }
}
