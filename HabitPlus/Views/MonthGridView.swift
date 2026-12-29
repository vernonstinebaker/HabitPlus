import SwiftUI

struct MonthGridView: View {
    @Environment(AppSettings.self) private var settings
    @State private var viewModel: MonthGridViewModel

    private let cellSize: CGFloat = 14
    private let cellSpacing: CGFloat = 2

    init(habit: Habit, year: Int, month: Int) {
        _viewModel = State(
            wrappedValue: DependencyContainer.shared.makeMonthGridViewModel(
                habit: habit,
                year: year,
                month: month
            )
        )
    }

    private var weekdaySymbols: [String] {
        settings.dateUtils.veryShortWeekdaySymbols
    }

    private var habitColor: Color {
        Color(hex: viewModel.habit.color)
    }

    var body: some View {
        NavigationLink(
            destination: MonthDetailView(
                habit: viewModel.habit,
                year: viewModel.year,
                month: viewModel.month
            )
        ) {
            VStack(spacing: 3) {
                Text(viewModel.monthName)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.primary)
                    .padding(.bottom, 1)

                HStack(spacing: cellSpacing) {
                    ForEach(Array(weekdaySymbols.enumerated()), id: \.offset) { _, symbol in
                        Text(symbol)
                            .font(.system(size: 8, weight: .medium))
                            .foregroundStyle(.secondary)
                            .frame(width: cellSize)
                    }
                }

                VStack(spacing: cellSpacing) {
                    ForEach(0 ..< 6, id: \.self) { week in
                        HStack(spacing: cellSpacing) {
                            ForEach(0 ..< 7, id: \.self) { weekday in
                                if let day = viewModel.dayForWeekAndWeekday(week: week, weekday: weekday) {
                                    dayView(for: day)
                                } else {
                                    Color.clear.frame(width: cellSize, height: cellSize)
                                }
                            }
                        }
                    }
                }

                Spacer(minLength: 0)
            }
            .padding(6)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            .glassCard()
            .id("\(viewModel.year)_\(viewModel.month)")
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(viewModel.monthName) \(viewModel.year)")
        .accessibilityAddTraits(.isButton)
        .accessibilityIdentifier("month_grid_\(viewModel.month)_\(viewModel.year)")
        .onAppear {
            viewModel.dateUtils = settings.dateUtils
        }
        .onChange(of: settings.firstWeekday) { _, _ in
            viewModel.dateUtils = settings.dateUtils
        }
    }

    private func dayView(for day: Int) -> some View {
        let completionPercentage = viewModel.completionPercentage(for: day)
        let fg: Color = completionPercentage > 0.5 ? habitColor.contrastingForeground : .secondary

        return RoundedRectangle(cornerRadius: 2.5, style: .continuous)
            .fill(habitColor.opacity(completionPercentage == 0 ? 0.08 : completionPercentage))
            .frame(width: cellSize - 1, height: cellSize - 1)
            .overlay {
                RoundedRectangle(cornerRadius: 2.5, style: .continuous)
                    .strokeBorder(habitColor.opacity(0.45), lineWidth: completionPercentage == 0 ? 0.5 : 0)
            }
            .overlay {
                Text("\(day)")
                    .font(.system(size: 6, weight: .medium))
                    .monospacedDigit()
                    .foregroundStyle(fg)
            }
            .frame(width: cellSize, height: cellSize)
    }
}
