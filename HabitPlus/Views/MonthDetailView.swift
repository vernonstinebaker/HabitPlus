import SwiftUI

struct MonthDetailView: View {
    let habit: Habit
    let year: Int
    let month: Int
    
    // Calendar helper
    private let calendar = Calendar.current
    
    var body: some View {
        VStack(spacing: 16) {
            // Month and year header
            HStack {
                Text(monthYearString)
                    .font(.title2)
                    .fontWeight(.bold)
                Spacer()
            }
            
            // Completion percentage
            HStack(spacing: 40) {
                VStack(spacing: 4) {
                    Text("\(completedDays)")
                        .font(.title)
                        .fontWeight(.bold)
                    Text("Days Completed")
                        .font(.caption)
                }
                
                VStack(spacing: 4) {
                    Text("\(String(format: "%.0f%%", completionPercentage))")
                        .font(.title)
                        .fontWeight(.bold)
                    Text("Success Rate")
                        .font(.caption)
                }
            }
            .padding()
            .background(Color.secondary.opacity(0.1))
            .cornerRadius(12)
            
            // Daily completion grid
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 7), spacing: 8) {
                ForEach(weekdaySymbols, id: \.self) { symbol in
                    Text(symbol)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                
                // Empty spaces for alignment
                ForEach(0..<firstWeekdayOffset, id: \.self) { _ in
                    Color.clear
                }
                
                // Days of the month
                ForEach(1...daysInMonth, id: \.self) { day in
                    dayView(for: day)
                }
            }
            
            Spacer()
        }
        .padding()
        .navigationBarTitleDisplayMode(.inline)
    }
    
    private var weekdaySymbols: [String] {
        calendar.shortWeekdaySymbols
    }
    
    private var monthYearString: String {
        let dateComponents = DateComponents(year: year, month: month)
        let date = calendar.date(from: dateComponents)!
        let formatter = DateFormatter()
        formatter.dateFormat = "MMMM yyyy"
        return formatter.string(from: date)
    }
    
    private var firstWeekdayOffset: Int {
        let dateComponents = DateComponents(year: year, month: month)
        let date = calendar.date(from: dateComponents)!
        let firstWeekday = calendar.component(.weekday, from: date)
        return (firstWeekday + 5) % 7
    }
    
    private var daysInMonth: Int {
        let dateComponents = DateComponents(year: year, month: month)
        let date = calendar.date(from: dateComponents)!
        return calendar.range(of: .day, in: .month, for: date)?.count ?? 0
    }
    
    private var completedDays: Int {
        (1...daysInMonth).filter { day in
            let date = calendar.date(from: DateComponents(year: year, month: month, day: day))!
            return habit.completionCountForDate(date) >= habit.targetPerDay
        }.count
    }
    
    private var completionPercentage: Double {
        Double(completedDays) / Double(daysInMonth) * 100
    }
    
    private func dayView(for day: Int) -> some View {
        let date = calendar.date(from: DateComponents(year: year, month: month, day: day))!
        let completions = habit.completionCountForDate(date)
        let isCompleted = completions >= habit.targetPerDay
        
        return ZStack {
            Circle()
                .fill(isCompleted ? Color(hex: habit.color) : Color.clear)
                .overlay(
                    Circle()
                        .strokeBorder(Color.secondary.opacity(0.3), lineWidth: 0.5)
                )
            
            if habit.type == .multiplePerDay {
                Text("\(completions)/\(habit.targetPerDay)")
                    .font(.system(size: 10))
                    .foregroundStyle(isCompleted ? .white : .primary)
            } else if isCompleted {
                Image(systemName: "checkmark")
                    .font(.system(size: 12))
                    .foregroundStyle(.white)
            }
        }
        .aspectRatio(1, contentMode: .fit)
    }
}
