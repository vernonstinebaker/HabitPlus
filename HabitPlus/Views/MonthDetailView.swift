import SwiftUI
import UIKit

struct MonthDetailView: View {
    @Environment(AppSettings.self) private var settings
    @State private var viewModel: MonthDetailViewModel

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

    private var weekdaySymbols: [String] {
        settings.dateUtils.shortWeekdaySymbols
    }

    private var habitColor: Color {
        Color(hex: viewModel.habit.color)
    }

    private var successRateDenominator: Int {
        let now = Date()
        let cal = settings.dateUtils.calendar
        let isCurrentMonth = viewModel.selectedYear == cal.component(.year, from: now)
            && viewModel.selectedMonth == cal.component(.month, from: now)
        if isCurrentMonth {
            return max(1, min(cal.component(.day, from: now), viewModel.daysInMonth))
        }
        return max(viewModel.daysInMonth, 1)
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                HStack {
                    Button {
                        viewModel.navigateMonth(forward: false)
                    } label: {
                        Image(systemName: "chevron.left")
                            .font(.title3.weight(.semibold))
                            .frame(width: 44, height: 44)
                    }
                    .accessibilityLabel("Previous month")

                    Spacer()

                    Text(viewModel.monthYearString)
                        .font(.title2.weight(.bold))

                    Spacer()

                    Button {
                        viewModel.navigateMonth(forward: true)
                    } label: {
                        Image(systemName: "chevron.right")
                            .font(.title3.weight(.semibold))
                            .frame(width: 44, height: 44)
                    }
                    .disabled(!viewModel.canNavigateForward)
                    .accessibilityLabel("Next month")
                }

                let completedCount = viewModel.getCompletedDays().count
                let denominator = successRateDenominator
                let successRate = "\(Int((Double(completedCount) / Double(denominator) * 100).rounded()))%"

                LazyVGrid(
                    columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)],
                    spacing: 12
                ) {
                    statCell(value: "\(completedCount)", label: "Days Completed", id: "days_completed_value")
                    statCell(value: successRate, label: "Success Rate", id: "success_rate_value")
                    statCell(value: "\(viewModel.currentStreak)", label: "Current Streak", id: "current_streak_value")
                    statCell(value: "\(viewModel.maxStreak)", label: "Longest Streak", id: "max_streak_value")
                }
                .padding(16)
                .glassCard()

                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 7), spacing: 8) {
                    ForEach(Array(weekdaySymbols.enumerated()), id: \.offset) { _, symbol in
                        Text(symbol)
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(.secondary)
                    }

                    let weekCount = max(1, (viewModel.firstWeekdayOffset + viewModel.daysInMonth + 6) / 7)
                    ForEach(0 ..< weekCount, id: \.self) { week in
                        ForEach(0 ..< 7, id: \.self) { weekday in
                            if let day = viewModel.dayForWeekAndWeekday(week: week, weekday: weekday) {
                                dayView(for: day)
                            } else {
                                Color.clear.aspectRatio(1, contentMode: .fit)
                            }
                        }
                    }
                }
                .padding(12)
                .glassCard()

                notesSection
            }
            .padding(16)
        }
        .appBackground()
        .navigationTitle(viewModel.habit.name)
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            viewModel.dateUtils = settings.dateUtils
        }
        .onChange(of: settings.firstWeekday) { _, _ in
            viewModel.dateUtils = settings.dateUtils
        }
    }
}

extension MonthDetailView {
    private func statCell(value: String, label: String, id: String) -> some View {
        VStack(spacing: 4) {
            Text(value)
                .font(.title.weight(.bold))
                .monospacedDigit()
                .accessibilityIdentifier(id)
            Text(label)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 6)
    }

    private func dayView(for day: Int) -> some View {
        let isFuture = viewModel.isFutureDay(day)
        let date = viewModel.dateUtils.dateFromComponents(
            year: viewModel.selectedYear,
            month: viewModel.selectedMonth,
            day: day
        )
        let completionPercentage = date.map {
            HabitCalculator.getCompletionPercentage(for: viewModel.habit, date: $0, dateUtils: viewModel.dateUtils)
        } ?? 0
        let completedCount = date.map { targetDate in
            viewModel.habit.completion.count { viewModel.dateUtils.isDate($0.date, inSameDayAs: targetDate) }
        } ?? 0
        let fg: Color = isFuture
            ? .secondary.opacity(0.45)
            : (completionPercentage > 0.5 ? habitColor.contrastingForeground : .primary)

        return Button {
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
            viewModel.toggleCompletion(for: day)
        } label: {
            VStack(spacing: 2) {
                Text("\(day)")
                    .font(.caption.weight(.semibold))
                    .monospacedDigit()
                    .foregroundStyle(fg)

                if case let .multipleTimesPerDay(target) = viewModel.habit.type {
                    Text("\(completedCount)/\(target)")
                        .font(.system(size: 9, weight: .medium))
                        .monospacedDigit()
                        .foregroundStyle(fg.opacity(0.85))
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background {
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .fill(
                        habitColor
                            .opacity(isFuture ? 0.04 : (completionPercentage == 0 ? 0.1 : completionPercentage))
                    )
                    .overlay {
                        RoundedRectangle(cornerRadius: 8, style: .continuous)
                            .strokeBorder(
                                habitColor.opacity(isFuture ? 0.18 : 0.45),
                                lineWidth: completionPercentage == 0 ? 0.75 : 0
                            )
                    }
            }
            .aspectRatio(1, contentMode: .fit)
        }
        .buttonStyle(.plain)
        .disabled(isFuture)
        .accessibilityLabel("Day \(day)")
        .accessibilityValue(
            isFuture ? "Future date" :
                "\(Int((completionPercentage * 100).rounded())) percent complete"
        )
        .accessibilityIdentifier("day_cell_\(day)_\(viewModel.selectedMonth)_\(viewModel.selectedYear)")
    }

    @ViewBuilder
    private var notesSection: some View {
        let notes = viewModel.notesForMonth()
        if !notes.isEmpty || viewModel.habit.allowsNote {
            VStack(alignment: .leading, spacing: 10) {
                Label("Completion Notes", systemImage: "note.text")
                    .font(.headline)

                if notes.isEmpty {
                    Text("No notes recorded for \(viewModel.monthYearString) yet.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                } else {
                    ForEach(notes) { item in
                        VStack(alignment: .leading, spacing: 4) {
                            Text(item.date.formatted(date: .abbreviated, time: .omitted))
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(habitColor)
                                .monospacedDigit()
                            Text(item.note)
                                .font(.subheadline)
                                .foregroundStyle(.primary)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(12)
                        .glassCard()
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}
