import SwiftUI

struct MonthGridView: View {
    let habit: Habit
    let year: Int
    let month: Int
    
    private let calendar = Calendar.current
    private let daysInWeek = 7
    private let weekdaySymbols = Calendar.current.veryShortWeekdaySymbols
    
    private let cellSize: CGFloat = 14
    private let cellSpacing: CGFloat = 1
    
    var body: some View {
        VStack(alignment: .leading, spacing: 1) {
            Text(monthName)
                .font(.caption)
                .fontWeight(.medium)
                .padding(.bottom, 1)
            
            HStack(spacing: cellSpacing) {
                ForEach(weekdaySymbols, id: \.self) { symbol in
                    Text(symbol)
                        .font(.system(size: 8))
                        .frame(width: cellSize)
                }
            }
            
            VStack(spacing: cellSpacing) {
                ForEach(0..<6) { week in
                    HStack(spacing: cellSpacing) {
                        ForEach(1...7, id: \.self) { weekday in
                            let day = dayForWeekAndWeekday(week: week, weekday: weekday)
                            if let day = day {
                                dayView(for: day)
                            } else {
                                Color.clear.frame(width: cellSize, height: cellSize)
                            }
                        }
                    }
                }
            }
        }
        .padding(2)  // Add minimal padding
        .background(Color.secondary.opacity(0.1))
        .cornerRadius(6)  // Increased corner radius for better appearance
    }
    
    private var monthName: String {
        let dateComponents = DateComponents(year: year, month: month)
        let date = calendar.date(from: dateComponents)!
        let formatter = DateFormatter()
        formatter.dateFormat = "MMMM"
        return formatter.string(from: date)
    }
    
    private func dayForWeekAndWeekday(week: Int, weekday: Int) -> Int? {
        let firstDay = DateComponents(year: year, month: month)
        guard let date = calendar.date(from: firstDay),
              let firstWeekday = calendar.dateComponents([.weekday], from: date).weekday else {
            return nil
        }
        
        let firstWeekdayOffset = (firstWeekday + 5) % 7
        let day = week * 7 + weekday - firstWeekdayOffset
        
        if day > 0 && day <= daysInMonth {
            return day
        }
        return nil
    }
    
    private var daysInMonth: Int {
        let dateComponents = DateComponents(year: year, month: month)
        let date = calendar.date(from: dateComponents)!
        return calendar.range(of: .day, in: .month, for: date)?.count ?? 0
    }
    
    private func dayView(for day: Int) -> some View {
        let date = calendar.date(from: DateComponents(year: year, month: month, day: day))!
        let completions = habit.completionCountForDate(date)
        
        return Circle()
            .fill(completions >= habit.targetPerDay ? Color(hex: habit.color) : Color.clear)
            .frame(width: cellSize, height: cellSize)
            .overlay(
                Circle()
                    .strokeBorder(Color.secondary.opacity(0.3), lineWidth: 0.5)
            )
    }
}
