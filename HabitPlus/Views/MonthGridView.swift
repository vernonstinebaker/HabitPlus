import SwiftUI

struct MonthGridView: View {
    let habit: Habit
    let year: Int
    let month: Int
    
    private let calendar = Calendar.current
    private let daysInWeek = 7
    private let weekdaySymbols = Calendar.current.veryShortWeekdaySymbols
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            // Month header
            Text(monthName)
                .font(.headline)
                .padding(.bottom, 4)
            
            // Weekday headers
            HStack(spacing: 4) {
                ForEach(weekdaySymbols, id: \.self) { symbol in
                    Text(symbol)
                        .font(.caption2)
                        .frame(width: 20)
                }
            }
            
            // Day grids
            LazyVGrid(columns: Array(repeating: GridItem(.fixed(20), spacing: 4), count: daysInWeek), spacing: 4) {
                // Empty spaces for alignment
                ForEach(0..<firstWeekdayOffset, id: \.self) { _ in
                    Color.clear
                        .frame(width: 20, height: 20)
                }
                
                // Days of the month
                ForEach(1...daysInMonth, id: \.self) { day in
                    dayView(for: day)
                }
            }
        }
        .padding(8)
        .background(Color.secondary.opacity(0.1))
        .cornerRadius(8)
    }
    
    private var monthName: String {
        let dateComponents = DateComponents(year: year, month: month)
        let date = calendar.date(from: dateComponents)!
        let formatter = DateFormatter()
        formatter.dateFormat = "MMMM"
        return formatter.string(from: date)
    }
    
    private var firstWeekdayOffset: Int {
        let dateComponents = DateComponents(year: year, month: month)
        let date = calendar.date(from: dateComponents)!
        let firstWeekday = calendar.component(.weekday, from: date)
        return (firstWeekday + 5) % 7 // Adjust for week starting Monday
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
            .frame(width: 20, height: 20)
            .overlay(
                Circle()
                    .strokeBorder(Color.secondary.opacity(0.3), lineWidth: 1)
            )
    }
}

// End of file. No additional code.
