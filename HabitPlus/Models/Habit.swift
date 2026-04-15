import SwiftUI
import SwiftData
import Foundation

/// Bitmask-based day selection for non-consecutive day habits
struct DaySelection: OptionSet, Codable {
    let rawValue: Int
    
    static let sunday = DaySelection(rawValue: 1 << 0)
    static let monday = DaySelection(rawValue: 1 << 1)
    static let tuesday = DaySelection(rawValue: 1 << 2)
    static let wednesday = DaySelection(rawValue: 1 << 3)
    static let thursday = DaySelection(rawValue: 1 << 4)
    static let friday = DaySelection(rawValue: 1 << 5)
    static let saturday = DaySelection(rawValue: 1 << 6)
    
    static let all: DaySelection = [.sunday, .monday, .tuesday, .wednesday, .thursday, .friday, .saturday]
    static let weekdays: DaySelection = [.monday, .tuesday, .wednesday, .thursday, .friday]
    static let weekends: DaySelection = [.saturday, .sunday]
    static let none: DaySelection = []
    
    /// Number of selected days
    var count: Int {
        selectedDays.count
    }
    
    /// Check if a specific date is selected
    func contains(_ date: Date) -> Bool {
        let weekday = Calendar.current.component(.weekday, from: date)
        let daySelection = DaySelection.from(weekday: weekday)
        return contains(daySelection)
    }
    
    /// Create DaySelection from weekday component (1=Sunday, 7=Saturday)
    static func from(weekday: Int) -> DaySelection {
        switch weekday {
        case 1: return .sunday
        case 2: return .monday
        case 3: return .tuesday
        case 4: return .wednesday
        case 5: return .thursday
        case 6: return .friday
        case 7: return .saturday
        default: return []
        }
    }
    
    /// Get the weekday component (1-7) for this DaySelection
    var weekday: Int? {
        switch self {
        case .sunday: return 1
        case .monday: return 2
        case .tuesday: return 3
        case .wednesday: return 4
        case .thursday: return 5
        case .friday: return 6
        case .saturday: return 7
        default: return nil
        }
    }
    
    /// Get display name for the day
    var displayName: String {
        switch self {
        case .sunday: return "Sun"
        case .monday: return "Mon"
        case .tuesday: return "Tue"
        case .wednesday: return "Wed"
        case .thursday: return "Thu"
        case .friday: return "Fri"
        case .saturday: return "Sat"
        default: return ""
        }
    }
    
    /// Get all selected days as array
    var selectedDays: [DaySelection] {
        DaySelection.allCases.filter { contains($0) }
    }
    
    /// All possible day values for iteration
    static let allCases: [DaySelection] = [.sunday, .monday, .tuesday, .wednesday, .thursday, .friday, .saturday]
}

// MARK: - DaySelection Extensions for UI

extension DaySelection {
    mutating func toggle(_ day: DaySelection) {
        if contains(day) {
            remove(day)
        } else {
            insert(day)
        }
    }
}

@Observable
final class Habit {
    let id: UUID
    var name: String
    var desc: String
    var color: String
    var type: HabitType
    var allowsNote: Bool
    var completion: [HabitEntry]
    var creationDate: Date
    
    // Store as Int for SwiftData compatibility, default to all days (127 = 0b1111111)
    var selectedDaysRaw: Int
    
    // Optional reminder time for notifications (stored as seconds from midnight, -1 means no reminder)
    var reminderTimeRaw: Int
    
    // Archiving - archived habits don't appear in daily list but data is preserved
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
        targetPerDay: Int,
        allowsNote: Bool,
        selectedDays: DaySelection = .all,
        reminderTime: Date? = nil,
        isArchived: Bool = false,
        creationDate: Date = Date()
    ) {
        self.id = UUID()
        self.name = name
        self.desc = desc
        self.color = color.toHex() ?? "#000000"
        self.type = type
        self.allowsNote = allowsNote
        self.completion = []
        self.selectedDaysRaw = selectedDays.rawValue
        self.creationDate = creationDate
        self.isArchived = isArchived
        
        if let date = reminderTime {
            let components = Calendar.current.dateComponents([.hour, .minute], from: date)
            self.reminderTimeRaw = (components.hour ?? 0) * 3600 + (components.minute ?? 0) * 60
        } else {
            self.reminderTimeRaw = -1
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
            
        case .multipleTimesPerDay(let targetCount):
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
