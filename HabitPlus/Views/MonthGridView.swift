import SwiftUI

struct MonthGridView: View {
    // Properties
    @State private var viewModel: MonthGridViewModel
    private let cellSize: CGFloat = 14
    private let cellSpacing: CGFloat = 1
    private let weekdaySymbols = Calendar.current.veryShortWeekdaySymbols
    
    init(habit: Habit, year: Int, month: Int) {
        _viewModel = State(wrappedValue: DependencyContainer.shared.makeMonthGridViewModel(
            habit: habit,
            year: year,
            month: month
        ))
    }
    
    var body: some View {
        NavigationLink(destination: MonthDetailView(habit: viewModel.habit, year: viewModel.year, month: viewModel.month)) {
            VStack(alignment: .leading, spacing: 1) {
                Text(viewModel.monthName)
                    .font(.caption)
                    .fontWeight(.medium)
                    .frame(maxWidth: .infinity)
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
                            ForEach(0..<7, id: \.self) { weekday in
                                if let day = viewModel.dayForWeekAndWeekday(week: week, weekday: weekday) {
                                    dayView(for: day)
                                        .accessibility(identifier: "day_cell_\(viewModel.month)_\(day)_\(viewModel.year)")
                                        .accessibility(value: Text(weekdaySymbols[weekday % 7]))
                                } else {
                                    Color.clear.frame(width: cellSize, height: cellSize)
                                }
                            }
                        }
                    }
                }
            }
            .padding(2)
            .glassCard()
            .id("\(viewModel.year)_\(viewModel.month)")
            .accessibilityElement(children: .combine)
            .accessibility(identifier: "month_grid_\(viewModel.month)_\(viewModel.year)")
        }
        .buttonStyle(.plain)
        .background(Color.clear)
    }
    
    private func dayView(for day: Int) -> some View {
        let completionPercentage = viewModel.completionPercentage(for: day)
        
        return RoundedRectangle(cornerRadius: 2)
            .fill(Color(hex: viewModel.habit.color).opacity(completionPercentage))
            .frame(width: cellSize - 2, height: cellSize - 2)
            .overlay(
                RoundedRectangle(cornerRadius: 2)
                    .strokeBorder(Color(hex: viewModel.habit.color),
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
