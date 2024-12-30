// Your imports
import SwiftUI

struct MonthDetailView: View {
    // Properties
    let habit: Habit
    @State private var selectedYear: Int
    @State private var selectedMonth: Int
    
    private let calendar = Calendar.current
    private let weekdaySymbols = Calendar.current.shortWeekdaySymbols
    
    // Init
    init(habit: Habit, year: Int, month: Int) {
        self.habit = habit
        _selectedYear = State(initialValue: year)
        _selectedMonth = State(initialValue: month)
    }
    
    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                // Year and month navigation
                HStack {
                    Button(action: { navigateMonth(forward: false) }) {
                        Image(systemName: "chevron.left")
                    }
                    
                    Spacer()
                    
                    Text(monthYearString)
                        .font(.title2)
                        .fontWeight(.bold)
                    
                    Spacer()
                    
                    Button(action: { navigateMonth(forward: true) }) {
                        Image(systemName: "chevron.right")
                    }
                }
                .padding(.horizontal)
                
                // Monthly stats using HabitCalculator
                let completedDays = HabitCalculator.getCompletedDaysForMonth(for: habit, year: selectedYear, month: selectedMonth)
                let completedCount = completedDays.count
                
                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 16), count: 2), spacing: 16) {
                    VStack(spacing: 4) {
                        Text("\(completedCount)")
                            .font(.title)
                            .fontWeight(.bold)
                        Text("Days Completed")
                            .font(.caption)
                    }
                    
                    VStack(spacing: 4) {
                        Text("\(String(format: "%.0f%%", Double(completedCount) / Double(daysInMonth) * 100))")
                            .font(.title)
                            .fontWeight(.bold)
                        Text("Success Rate")
                            .font(.caption)
                    }
                    
                    VStack(spacing: 4) {
                        let maxSequence = calculateMaxSequence(from: completedDays)
                        Text("\(maxSequence)")
                            .font(.title)
                            .fontWeight(.bold)
                        Text("Max Streak")
                            .font(.caption)
                    }
                    
                    VStack(spacing: 4) {
                        Text("\(HabitCalculator.getLongestStreak(for: habit)?.length ?? 0)")
                            .font(.title)
                            .fontWeight(.bold)
                        Text("Overall Best")
                            .font(.caption)
                    }
                }
                .padding()
                .background(Color.secondary.opacity(0.1))
                .cornerRadius(12)
                
                // Calendar grid
                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 7), spacing: 8) {
                    ForEach(weekdaySymbols, id: \.self) { symbol in
                        Text(symbol)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    
                    ForEach(0..<firstWeekdayOffset, id: \.self) { _ in
                        Color.clear
                    }
                    
                    ForEach(1...daysInMonth, id: \.self) { day in
                        dayView(for: day)
                    }
                }
                
                Spacer()
            }
            .padding()
        }
        .navigationBarTitleDisplayMode(.inline)
    }
    
    // Helper methods remain the same
    private func calculateMaxSequence(from dates: [Date]) -> Int {
        let calendar = Calendar.current
        let sortedDates = dates.sorted()
        var maxSequence = 0
        var currentSequence = 0
        var lastDate: Date?
        
        for date in sortedDates {
            if let last = lastDate,
               calendar.isDate(date, equalTo: calendar.date(byAdding: .day, value: 1, to: last)!, toGranularity: .day) {
                currentSequence += 1
            } else {
                currentSequence = 1
            }
            maxSequence = max(maxSequence, currentSequence)
            lastDate = date
        }
        
        return maxSequence
    }
    
    private func navigateMonth(forward: Bool) {
        let calendar = Calendar.current
        let currentComponents = DateComponents(year: selectedYear, month: selectedMonth)
        guard let currentDate = calendar.date(from: currentComponents),
              let newDate = calendar.date(byAdding: .month, value: forward ? 1 : -1, to: currentDate) else {
            return
        }
        
        selectedYear = calendar.component(.year, from: newDate)
        selectedMonth = calendar.component(.month, from: newDate)
    }
    
    private var monthYearString: String {
        let dateComponents = DateComponents(year: selectedYear, month: selectedMonth)
        let date = calendar.date(from: dateComponents)!
        let formatter = DateFormatter()
        formatter.dateFormat = "MMMM yyyy"
        return formatter.string(from: date)
    }
    
    private var firstWeekdayOffset: Int {
        let dateComponents = DateComponents(year: selectedYear, month: selectedMonth)
        let date = calendar.date(from: dateComponents)!
        let firstWeekday = calendar.component(.weekday, from: date)
        return firstWeekday - 1
    }
    
    private var daysInMonth: Int {
        let dateComponents = DateComponents(year: selectedYear, month: selectedMonth)
        let date = calendar.date(from: dateComponents)!
        return calendar.range(of: .day, in: .month, for: date)?.count ?? 0
    }
    
    // Update dayView to show completion count for multiple-times-per-day habits
    private func dayView(for day: Int) -> some View {
        let date = calendar.date(from: DateComponents(year: selectedYear, month: selectedMonth, day: day))!
        let completionPercentage = HabitCalculator.getCompletionPercentage(for: habit, date: date)
        let completedCount = habit.completion.filter {
            calendar.isDate($0.date, inSameDayAs: date) &&
            $0.completed
        }.count
        
        return VStack(spacing: 1) {
            // Date number at the top
            Text("\(day)")
                .font(.system(size: 10))
                .foregroundStyle(completionPercentage > 0 ? .white.opacity(0.8) : .secondary)
            
            if case let .multipleTimesPerDay(target) = habit.type {
                // Show completion count for multiple times per day habits
                Text("\(completedCount)/\(target)")
                    .font(.system(size: 8))
                    .foregroundStyle(completionPercentage > 0 ? .white.opacity(0.8) : .secondary)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(
            RoundedRectangle(cornerRadius: 4)
                .fill(Color(hex: habit.color).opacity(completionPercentage))
                .overlay(
                    RoundedRectangle(cornerRadius: 4)
                        .strokeBorder(Color(hex: habit.color),
                                    lineWidth: completionPercentage == 0 ? 0.5 : 0)
                )
        )
        .aspectRatio(1, contentMode: .fit)
    }
}

// End of file. No additional code.
