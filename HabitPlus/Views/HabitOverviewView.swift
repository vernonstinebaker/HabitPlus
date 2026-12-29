import SwiftData
import SwiftUI

struct HabitOverviewView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(AppSettings.self) private var settings
    @State private var viewModel: HabitOverviewViewModel

    init(habit: Habit) {
        _viewModel = State(wrappedValue: DependencyContainer.shared.makeHabitOverviewViewModel(habit: habit))
    }

    private var currentYear: Int {
        settings.dateUtils.calendar.component(.year, from: Date())
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                if !viewModel.habit.desc.isEmpty {
                    Text(viewModel.habit.desc)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, 16)
                }

                HStack(spacing: 24) {
                    Button {
                        viewModel.navigateYear(forward: false)
                    } label: {
                        Image(systemName: "chevron.left")
                            .font(.title3.weight(.semibold))
                            .frame(width: 44, height: 44)
                    }
                    .accessibilityLabel("Previous year")
                    .accessibilityIdentifier("previous_year_button")

                    Text(String(viewModel.selectedYear))
                        .font(.title2.weight(.bold))
                        .monospacedDigit()
                        .accessibilityIdentifier("year_label")

                    Button {
                        viewModel.navigateYear(forward: true)
                    } label: {
                        Image(systemName: "chevron.right")
                            .font(.title3.weight(.semibold))
                            .frame(width: 44, height: 44)
                    }
                    .disabled(viewModel.selectedYear >= currentYear)
                    .accessibilityLabel("Next year")
                    .accessibilityIdentifier("next_year_button")
                }

                let streakInfo = viewModel.getStreakInfo()
                HStack(spacing: 0) {
                    streakStat(value: streakInfo.currentStreak, label: "Current Streak")
                    Divider()
                        .frame(height: 36)
                    streakStat(value: streakInfo.longestStreak, label: "Longest Streak")
                }
                .padding(.vertical, 12)
                .padding(.horizontal, 20)
                .glassCard()
                .padding(.horizontal, 16)

                VStack(spacing: 8) {
                    ForEach(0 ..< 4, id: \.self) { quarterIndex in
                        HStack(spacing: 8) {
                            ForEach(1 ... 3, id: \.self) { monthOffset in
                                let month = quarterIndex * 3 + monthOffset
                                MonthGridView(
                                    habit: viewModel.habit,
                                    year: viewModel.selectedYear,
                                    month: month
                                )
                                .frame(maxWidth: .infinity, minHeight: 136, maxHeight: 136)
                                .id("\(viewModel.selectedYear)_\(month)_\(viewModel.habit.id)")
                            }
                        }
                    }
                }
                .padding(.horizontal, 12)
                .padding(.bottom, 16)
                .animation(reduceMotion ? nil : .easeInOut(duration: 0.25), value: viewModel.selectedYear)
            }
            .padding(.top, 8)
            .frame(maxWidth: .infinity)
        }
        .appBackground()
        .navigationTitle(viewModel.habit.name)
    }

    private func streakStat(value: Int, label: String) -> some View {
        VStack(spacing: 4) {
            Text("\(value)")
                .font(.title.weight(.bold))
                .monospacedDigit()
            Text(label)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
    }
}
