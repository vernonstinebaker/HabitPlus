import SwiftUI

struct MonthDetailView: View {
    @State private var viewModel: MonthDetailViewModel
    
    private let weekdaySymbols = Calendar.current.shortWeekdaySymbols
    
    init(habit: Habit, year: Int, month: Int) {
        _viewModel = State(
            wrappedValue: MonthDetailViewModel(
                habit: habit,
                year: year,
                month: month,
                errorHandler: DependencyContainer.shared.errorHandler,
                dateUtils: DependencyContainer.shared.dateUtils
            )
        )
    }
    
    var body: some View {
        ZStack {
            AppBackgroundGradient()
                .ignoresSafeArea()

            ScrollView {
                VStack(spacing: 16) {
                    // Year and month navigation
                    HStack {
                        Button(action: { viewModel.navigateMonth(forward: false) }) {
                            Image(systemName: "chevron.left")
                        }
                        
                        Spacer()
                        
                        Text(viewModel.monthYearString)
                            .font(.title2)
                            .fontWeight(.bold)
                        
                        Spacer()
                        
                        Button(action: { viewModel.navigateMonth(forward: true) }) {
                            Image(systemName: "chevron.right")
                        }
                    }
                    .padding(.horizontal)
                    
                    // Monthly stats using HabitCalculator
                    let completedDays = viewModel.getCompletedDays()
                    let completedCount = completedDays.count
                    
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 16), count: 2), spacing: 16) {
                        VStack(spacing: 4) {
                            Text("\(completedCount)")
                                .font(.title)
                                .fontWeight(.bold)
                                .accessibilityIdentifier("days_completed_value")
                            Text("Days Completed")
                                .font(.caption)
                        }
                        
                        VStack(spacing: 4) {
                            Text("\(String(format: "%.0f%%", Double(completedCount) / Double(viewModel.daysInMonth) * 100))")
                                .font(.title)
                                .fontWeight(.bold)
                                .accessibilityIdentifier("success_rate_value")
                            Text("Success Rate")
                                .font(.caption)
                        }
                        
                        VStack(spacing: 4) {
                            Text("\(viewModel.currentStreak)")
                                .font(.title)
                                .fontWeight(.bold)
                                .accessibilityIdentifier("current_streak_value")
                            Text("Current Streak")
                                .font(.caption)
                        }
                        
                        VStack(spacing: 4) {
                            Text("\(viewModel.maxStreak)")
                                .font(.title)
                                .fontWeight(.bold)
                                .accessibilityIdentifier("max_streak_value")
                            Text("Max Streak")
                                .font(.caption)
                        }
                    }
                    .padding()
                    .glassCard()
                    
                    // Calendar grid
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 7), spacing: 8) {
                        ForEach(weekdaySymbols, id: \.self) { symbol in
                            Text(symbol)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        
                        ForEach(0..<6) { week in
                            ForEach(0..<7, id: \.self) { weekday in
                                if let day = viewModel.dayForWeekAndWeekday(week: week, weekday: weekday) {
                                    dayView(for: day)
                                } else {
                                    Color.clear
                                }
                            }
                        }
                    }
                    
                    Spacer()
                }
                .padding()
            }
        }
        .navigationBarTitleDisplayMode(.inline)
    }
    
    private func dayView(for day: Int) -> some View {
        let date = viewModel.dateUtils.dateFromComponents(year: viewModel.selectedYear, month: viewModel.selectedMonth, day: day)!
        let completionPercentage = HabitCalculator.getCompletionPercentage(for: viewModel.habit, date: date)
        let completedCount = viewModel.habit.completion.filter { entry in
            viewModel.dateUtils.isDate(entry.date, inSameDayAs: date) &&
            entry.completed
        }.count
        
        return Button(action: {
            viewModel.toggleCompletion(for: day)
        }) {
            VStack(spacing: 1) {
                // Date number at the top
                Text("\(day)")
                    .font(.system(size: 10))
                    .foregroundStyle(completionPercentage > 0 ? .white.opacity(0.8) : .secondary)
                
                if case let .multipleTimesPerDay(target) = viewModel.habit.type {
                    // Show completion count for multiple times per day habits
                    Text("\(completedCount)/\(target)")
                        .font(.system(size: 8))
                        .foregroundStyle(completionPercentage > 0 ? .white.opacity(0.8) : .secondary)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(
                RoundedRectangle(cornerRadius: 4)
                    .fill(Color(hex: viewModel.habit.color).opacity(completionPercentage))
                    .overlay(
                        RoundedRectangle(cornerRadius: 4)
                            .strokeBorder(Color(hex: viewModel.habit.color),
                                        lineWidth: completionPercentage == 0 ? 0.5 : 0)
                    )
            )
            .aspectRatio(1, contentMode: .fit)
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("day_cell_\(day)_\(viewModel.selectedMonth)_\(viewModel.selectedYear)")
    }
}
