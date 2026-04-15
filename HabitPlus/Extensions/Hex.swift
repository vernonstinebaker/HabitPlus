import Foundation

/// Bitmask-based day selection for non-consecutive day habits
public struct DaySelection: OptionSet, Codable, Hashable {
    public let rawValue: Int

    public static let sunday = DaySelection(rawValue: 1 << 0)
    public static let monday = DaySelection(rawValue: 1 << 1)
    public static let tuesday = DaySelection(rawValue: 1 << 2)
    public static let wednesday = DaySelection(rawValue: 1 << 3)
    public static let thursday = DaySelection(rawValue: 1 << 4)
    public static let friday = DaySelection(rawValue: 1 << 5)
    public static let saturday = DaySelection(rawValue: 1 << 6)

    public static let all: DaySelection = [.sunday, .monday, .tuesday, .wednesday, .thursday, .friday, .saturday]
    public static let weekdays: DaySelection = [.monday, .tuesday, .wednesday, .thursday, .friday]
    public static let weekends: DaySelection = [.saturday, .sunday]
    public static let none: DaySelection = []

    /// Number of selected days
    public var count: Int {
        selectedDays.count
    }

    /// Check if a specific date is selected
    public func isSelected(_ date: Date) -> Bool {
        let weekday = Calendar.current.component(.weekday, from: date)
        let daySelection = DaySelection.from(weekday: weekday)
        return contains(daySelection)
    }

    /// Create DaySelection from weekday component (1=Sunday, 7=Saturday)
    public static func from(weekday: Int) -> DaySelection {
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
    public var weekday: Int? {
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

    public init(rawValue: Int) {
        self.rawValue = rawValue
        self.selectedDays = Self.all.filter { rawValue & $0.rawValue != 0 }
    }

    private let selectedDays: Set<DaySelection>
}

extension Array where Element == DaySelection {
    var rawValue: Int {
        reduce(0) { $0 | $1.rawValue }
    }
}

extension Date {
    public var day: Int {
        Calendar.current.component(.day, from: self)
    }
    public var month: Int {
        Calendar.current.component(.month, from: self)
    }
    public var year: Int {
        Calendar.current.component(.year, from: self)
    }
}

extension Calendar {
    func daysInMonth(for date: Date) -> [Date] {
        let range = range(of: .day, in: .month, for: date)!
        let comps = dateComponents([.year, .month], from: date)
        return range.compactMap { day in
            var c = comps
            c.day = day
            return date(from: c)
        }
    }
}

extension DateFormatter {
    var monthYearFormatter: DateFormatter {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMMM yyyy"
        return formatter
    }
}
