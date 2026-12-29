import SwiftData
import SwiftUI

struct HabitListView: View {
    @Query(sort: [SortDescriptor<Habit>(\.name, order: .forward)])
    private var habits: [Habit]
    @Environment(AppSettings.self) private var settings
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    let date: Date
    @Binding var showingArchived: Bool
    var onAddHabit: () -> Void

    init(
        date: Date = Date(),
        showingArchived: Binding<Bool> = .constant(false),
        onAddHabit: @escaping () -> Void = {}
    ) {
        self.date = date
        _showingArchived = showingArchived
        self.onAddHabit = onAddHabit
    }

    private var filteredHabits: [Habit] {
        let dateUtils = settings.dateUtils
        let startOfDay = dateUtils.startOfDay(for: date)
        return habits.filter { habit in
            if showingArchived {
                return habit.isArchived
            }
            let creationDate = dateUtils.startOfDay(for: habit.creationDate)
            return startOfDay >= creationDate
                && habit.selectedDays.contains(date)
                && !habit.isArchived
        }
    }

    private var completedTodayCount: Int {
        filteredHabits.count {
            HabitCalculator.isCompleted($0, for: date, dateUtils: settings.dateUtils)
        }
    }

    private var bestActiveStreak: Int {
        filteredHabits
            .map { HabitCalculator.getCurrentStreak(for: $0, asOf: date, dateUtils: settings.dateUtils) }
            .max() ?? 0
    }

    var body: some View {
        List {
            if !showingArchived, !filteredHabits.isEmpty {
                Section {
                    DailySummaryCard(
                        completedCount: completedTodayCount,
                        totalCount: filteredHabits.count,
                        bestStreak: bestActiveStreak
                    )
                    .listRowInsets(EdgeInsets(top: 4, leading: 0, bottom: 4, trailing: 0))
                    .listRowBackground(Color.clear)
                }
            }

            if filteredHabits.isEmpty {
                Section {
                    emptyStateView
                        .frame(maxWidth: .infinity, minHeight: 280)
                        .listRowBackground(Color.clear)
                }
            } else {
                Section {
                    ForEach(filteredHabits) { habit in
                        NavigationLink(destination: HabitOverviewView(habit: habit)) {
                            HabitRowView(habit: habit, date: date)
                        }
                        .glassRow()
                    }
                } header: {
                    Text(showingArchived ? "Archived Habits" : "Scheduled Today")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.secondary)
                        .textCase(nil)
                }
            }
        }
        .listStyle(.insetGrouped)
        .appFormBackground()
        .animation(reduceMotion ? nil : .easeInOut(duration: 0.22), value: showingArchived)
    }

    @ViewBuilder
    private var emptyStateView: some View {
        if showingArchived {
            ContentUnavailableView(
                "No Archived Habits",
                systemImage: "archivebox",
                description: Text("Swipe left on a habit to archive it while keeping its completion history.")
            )
        } else {
            ContentUnavailableView {
                Label("No Habits", systemImage: "leaf.circle")
            } description: {
                Text("Start small with one daily habit and watch your streaks grow.")
            } actions: {
                Button("Add Your First Habit") {
                    onAddHabit()
                }
                .buttonStyle(.borderedProminent)
            }
        }
    }
}

private struct DailySummaryCard: View {
    let completedCount: Int
    let totalCount: Int
    let bestStreak: Int

    private var progress: Double {
        guard totalCount > 0 else { return 0 }
        return Double(completedCount) / Double(totalCount)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .firstTextBaseline) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Today's Progress")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.secondary)
                    Text("\(completedCount) of \(totalCount) complete")
                        .font(.title2.weight(.bold))
                        .monospacedDigit()
                }

                Spacer()

                VStack(alignment: .trailing, spacing: 2) {
                    Label("\(bestStreak)", systemImage: "flame.fill")
                        .font(.headline.weight(.bold))
                        .foregroundStyle(bestStreak > 0 ? Color.orange : Color.secondary)
                        .monospacedDigit()
                    Text("Best streak")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }

            ProgressView(value: progress)
                .tint(progress >= 1 ? .green : .accentColor)
                .accessibilityLabel("Daily progress")
                .accessibilityValue("\(completedCount) of \(totalCount) complete")
        }
        .padding(16)
        .glassCard()
    }
}
