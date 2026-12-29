import Foundation

final class DateUtils: Sendable {
    static let shared = DateUtils()
    let calendar: Calendar

    init(calendar: Calendar = .current) {
        self.calendar = calendar
    }

    var shortWeekdaySymbols: [String] {
        rotatedSymbols(calendar.shortWeekdaySymbols)
    }

    var veryShortWeekdaySymbols: [String] {
        rotatedSymbols(calendar.veryShortWeekdaySymbols)
    }

    func daysInMonth(for date: Date) -> Int {
        calendar.range(of: .day, in: .month, for: date)?.count ?? 0
    }

    /// Leading empty cells before the 1st of the month, honoring `calendar.firstWeekday`.
    func firstWeekdayOffset(for date: Date) -> Int {
        let firstWeekdayOfMonth = calendar.component(.weekday, from: date)
        return (firstWeekdayOfMonth - calendar.firstWeekday + 7) % 7
    }

    private var effectiveLocale: Locale {
        guard let locale = calendar.locale, !locale.identifier.isEmpty else {
            return .current
        }
        return locale
    }

    func monthYearString(for date: Date) -> String {
        let formatter = DateFormatter()
        formatter.calendar = calendar
        formatter.timeZone = calendar.timeZone
        formatter.locale = effectiveLocale
        formatter.setLocalizedDateFormatFromTemplate("MMMMyyyy")
        return formatter.string(from: date)
    }

    func monthNameString(for date: Date) -> String {
        let formatter = DateFormatter()
        formatter.calendar = calendar
        formatter.timeZone = calendar.timeZone
        formatter.locale = effectiveLocale
        formatter.setLocalizedDateFormatFromTemplate("MMMM")
        return formatter.string(from: date)
    }

    func datesInMonth(for date: Date) -> [Date] {
        let monthStart = startOfMonth(for: date)
        guard let range = calendar.range(of: .day, in: .month, for: monthStart) else {
            return []
        }

        let offset = firstWeekdayOffset(for: monthStart)
        var dates = Array(repeating: Date.distantPast, count: offset)
        for day in range {
            if let dayDate = calendar.date(byAdding: .day, value: day - 1, to: monthStart) {
                dates.append(dayDate)
            }
        }
        return dates
    }

    func isFutureDate(_ date: Date, asOf referenceDate: Date = Date()) -> Bool {
        startOfDay(for: date) > startOfDay(for: referenceDate)
    }

    func isFutureMonth(_ date: Date, asOf referenceDate: Date = Date()) -> Bool {
        let currentMonth = calendar.component(.month, from: referenceDate)
        let currentYear = calendar.component(.year, from: referenceDate)
        let targetMonth = calendar.component(.month, from: date)
        let targetYear = calendar.component(.year, from: date)

        return targetYear > currentYear || (targetYear == currentYear && targetMonth > currentMonth)
    }

    func dayForWeekAndWeekday(week: Int, weekday: Int, year: Int, month: Int) -> Int? {
        guard let firstDayOfMonth = dateFromComponents(year: year, month: month, day: 1) else {
            return nil
        }

        let offset = firstWeekdayOffset(for: firstDayOfMonth)
        let day = week * 7 + weekday - offset + 1

        if day > 0, day <= daysInMonth(for: firstDayOfMonth) {
            return day
        }
        return nil
    }

    func navigateYear(forward: Bool, from year: Int) -> Int {
        year + (forward ? 1 : -1)
    }

    func dateFromComponents(year: Int, month: Int, day: Int = 1) -> Date? {
        calendar.date(from: DateComponents(year: year, month: month, day: day))
    }

    func startOfDay(for date: Date) -> Date {
        calendar.startOfDay(for: date)
    }

    func isDate(_ date1: Date, inSameDayAs date2: Date) -> Bool {
        calendar.isDate(date1, inSameDayAs: date2)
    }

    func startOfMonth(for date: Date) -> Date {
        let components = calendar.dateComponents([.year, .month], from: date)
        return calendar.date(from: components) ?? startOfDay(for: date)
    }

    func endOfMonth(for date: Date) -> Date {
        let monthStart = startOfMonth(for: date)
        return calendar.date(byAdding: DateComponents(month: 1, day: -1), to: monthStart) ?? monthStart
    }

    func startOfYear(for date: Date) -> Date {
        let components = calendar.dateComponents([.year], from: date)
        return calendar.date(from: components) ?? startOfDay(for: date)
    }

    func endOfYear(for date: Date) -> Date {
        let yearStart = startOfYear(for: date)
        return calendar.date(byAdding: DateComponents(year: 1, day: -1), to: yearStart) ?? yearStart
    }

    func isDate(_ date1: Date, inSameMonthAs date2: Date) -> Bool {
        calendar.isDate(date1, equalTo: date2, toGranularity: .month)
    }

    func isDate(_ date1: Date, inSameYearAs date2: Date) -> Bool {
        calendar.isDate(date1, equalTo: date2, toGranularity: .year)
    }

    private func rotatedSymbols(_ symbols: [String]) -> [String] {
        guard !symbols.isEmpty else { return symbols }
        let shift = (calendar.firstWeekday - 1) % symbols.count
        return Array(symbols[shift...] + symbols[..<shift])
    }
}
