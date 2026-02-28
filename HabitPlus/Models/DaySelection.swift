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