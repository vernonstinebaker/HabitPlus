import Foundation

final class DateUtils {
    static let shared = DateUtils()
    let calendar = Calendar.current

    func daysInMonth(for date: Date) -> Int {
        calendar.range(of: .day, in: .month, for: date)?.count ?? 0
    }

    func firstWeekdayOffset(for date: Date) -> Int {
        let firstWeekday = calendar.component(.weekday, from: date)
        return firstWeekday - 1
    }

    func monthYearString(for date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMMM yyyy"
        return formatter.string(from: date)
    }

    func datesInMonth(for date: Date) -> [Date] {
        let startOfMonth = calendar.date(from: calendar.dateComponents([.year, .month], from: date))!
        let range = calendar.range(of: .day, in: .month, for: startOfMonth)!
        let firstWeekday = calendar.component(.weekday, from: startOfMonth)
        
        var dates: [Date] = []
        
        for _ in 1..<firstWeekday {
            dates.append(Date.distantPast)
        }
        
        for day in range {
            if let date = calendar.date(byAdding: .day, value: day - 1, to: startOfMonth) {
                dates.append(date)
            }
        }
        
        return dates
    }

    func isFutureMonth(_ date: Date) -> Bool {
        let currentMonth = calendar.component(.month, from: Date())
        let currentYear = calendar.component(.year, from: Date())
        let targetMonth = calendar.component(.month, from: date)
        let targetYear = calendar.component(.year, from: date)
        
        return targetYear > currentYear || (targetYear == currentYear && targetMonth > currentMonth)
    }

    func dateFromComponents(year: Int, month: Int, day: Int = 1) -> Date? {
        let components = DateComponents(year: year, month: month, day: day)
        return calendar.date(from: components)
    }

    func startOfDay(for date: Date) -> Date {
        calendar.startOfDay(for: date)
    }

    func isDate(_ date1: Date, inSameDayAs date2: Date) -> Bool {
        calendar.isDate(date1, inSameDayAs: date2)
    }

    func startOfMonth(for date: Date) -> Date {
        calendar.date(from: calendar.dateComponents([.year, .month], from: date))!
    }

    func endOfMonth(for date: Date) -> Date {
        calendar.date(byAdding: DateComponents(month: 1, day: -1), to: startOfMonth(for: date))!
    }

    func startOfYear(for date: Date) -> Date {
        calendar.date(from: calendar.dateComponents([.year], from: date))!
    }

    func endOfYear(for date: Date) -> Date {
        calendar.date(byAdding: DateComponents(year: 1, day: -1), to: startOfYear(for: date))!
    }

    func isDate(_ date1: Date, inSameMonthAs date2: Date) -> Bool {
        calendar.isDate(date1, equalTo: date2, toGranularity: .month)
    }

    func isDate(_ date1: Date, inSameYearAs date2: Date) -> Bool {
        calendar.isDate(date1, equalTo: date2, toGranularity: .year)
    }
}
