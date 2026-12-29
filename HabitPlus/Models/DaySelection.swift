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
        case 1: .sunday
        case 2: .monday
        case 3: .tuesday
        case 4: .wednesday
        case 5: .thursday
        case 6: .friday
        case 7: .saturday
        default: []
        }
    }

    /// Get the weekday component (1-7) for this DaySelection
    var weekday: Int? {
        switch self {
        case .sunday: 1
        case .monday: 2
        case .tuesday: 3
        case .wednesday: 4
        case .thursday: 5
        case .friday: 6
        case .saturday: 7
        default: nil
        }
    }

    /// Get display name for the day
    var displayName: String {
        switch self {
        case .sunday: "Sun"
        case .monday: "Mon"
        case .tuesday: "Tue"
        case .wednesday: "Wed"
        case .thursday: "Thu"
        case .friday: "Fri"
        case .saturday: "Sat"
        default: ""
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
