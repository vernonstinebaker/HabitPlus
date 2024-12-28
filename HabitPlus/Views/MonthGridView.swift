// Your imports
import SwiftUI

struct MonthGridView: View {
    // Properties remain the same
    let habit: Habit
    let year: Int
    let month: Int
    
    private let calendar = Calendar.current
    private let daysInWeek = 7
    private let weekdaySymbols = Calendar.current.veryShortWeekdaySymbols
    
    private let cellSize: CGFloat = 14
    private let cellSpacing: CGFloat = 1
    
    // Body remains the same
    var body: some View {
        NavigationLink(destination: MonthDetailView(habit: habit, year: year, month: month)) {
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
            .padding(2)
            .background(Color.secondary.opacity(0.1))
            .cornerRadius(6)
        }
        .buttonStyle(.plain)
    }
    
    // Helper methods remain the same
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
        
        let firstWeekdayOffset = firstWeekday - 1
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
    
    // Update dayView to show day number centered inside the completion box
    private func dayView(for day: Int) -> some View {
        let date = calendar.date(from: DateComponents(year: year, month: month, day: day))!
        let completionPercentage = HabitCalculator.getCompletionPercentage(for: habit, date: date)
        
        return RoundedRectangle(cornerRadius: 2)
            .fill(Color(hex: habit.color).opacity(completionPercentage))
            .frame(width: cellSize - 2, height: cellSize - 2)
            .overlay(
                RoundedRectangle(cornerRadius: 2)
                    .strokeBorder(Color(hex: habit.color),
                                lineWidth: completionPercentage == 0 ? 0.5 : 0)
            )
            .overlay(
                Text("\(day)")
                    .font(.system(size: 6))
                    .foregroundStyle(completionPercentage > 0.5 ? .white : .secondary)
            )
            .frame(width: cellSize, height: cellSize)
    }
}

// End of file. No additional code.
