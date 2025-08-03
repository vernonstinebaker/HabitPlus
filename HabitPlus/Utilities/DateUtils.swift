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
    
    func isFutureDate(_ date: Date) -> Bool {
        let currentDate = startOfDay(for: Date())
        let targetDate = startOfDay(for: date)
        return targetDate > currentDate
    }

    func isFutureMonth(_ date: Date) -> Bool {
        let currentMonth = calendar.component(.month, from: Date())
        let currentYear = calendar.component(.year, from: Date())
        let targetMonth = calendar.component(.month, from: date)
        let targetYear = calendar.component(.year, from: date)
        
        return targetYear > currentYear || (targetYear == currentYear && targetMonth > currentMonth)
    }
    
    func dayForWeekAndWeekday(week: Int, weekday: Int, year: Int, month: Int) -> Int? {
        guard let firstDayOfMonth = dateFromComponents(year: year, month: month, day: 1) else {
            return nil
        }
        
        let firstWeekdayOfMonth = calendar.component(.weekday, from: firstDayOfMonth)
        
        // The weekday component for the first day of the month (e.g., Sunday is 1, Monday is 2)
        // The calendar's first weekday (e.g., Sunday is 1, Monday is 2)
        let firstDayOfWeek = calendar.firstWeekday
        
        // Calculate the offset for the first day of the month.
        // This determines how many empty cells to show before the 1st.
        let offset = (firstWeekdayOfMonth - firstDayOfWeek + 7) % 7
        
        // Calculate the day for the given grid position.
        // `weekday` is 0-indexed (0-6), so we don't need to subtract 1.
        let day = week * 7 + weekday - offset + 1
        
        if day > 0 && day <= daysInMonth(for: firstDayOfMonth) {
            return day
        }
        return nil
    }
    
    func navigateYear(forward: Bool, from year: Int) -> Int {
        let calendar = Calendar.current
        let currentDate = calendar.date(from: DateComponents(year: year))!
        let newDate = calendar.date(byAdding: .year, value: forward ? 1 : -1, to: currentDate)!
        return calendar.component(.year, from: newDate)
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
