import SwiftData
import SwiftUI
import UIKit

struct HabitRowView: View {
    @Bindable var habit: Habit
    @Environment(\.modelContext) private var modelContext
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(AppSettings.self) private var settings

    @State private var viewModel: HabitRowViewModel?
    @State private var showingEditForm = false
    @State private var showingNoteAlert = false
    @State private var noteText = ""
    @State private var pendingCompletionType: CompletionType?
    @State private var showingDeleteConfirmation = false
    @State private var habitToDelete: Habit?

    let date: Date

    enum CompletionType {
        case toggle
        case increment
    }

    private var sanitizedName: String {
        habit.name.replacingOccurrences(of: " ", with: "_")
    }

    private var currentStreak: Int {
        HabitCalculator.getCurrentStreak(for: habit, asOf: date, dateUtils: settings.dateUtils)
    }

    private var completedCount: Int {
        viewModel?.completedCount ?? habit.completion.count {
            settings.dateUtils.isDate($0.date, inSameDayAs: date)
        }
    }

    private var isCompleted: Bool {
        HabitCalculator.isCompleted(habit, for: date, dateUtils: settings.dateUtils)
    }

    private var isFuture: Bool {
        viewModel?.isFutureDate ?? settings.dateUtils.isFutureDate(date)
    }

    private var habitColor: Color {
        Color(hex: habit.color)
    }

    var body: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 3) {
                HStack(spacing: 6) {
                    Circle()
                        .fill(habitColor)
                        .frame(width: 8, height: 8)
                        .accessibilityHidden(true)

                    Text(habit.name)
                        .font(.body.weight(.medium))
                        .lineLimit(1)
                }

                HStack(spacing: 10) {
                    if currentStreak > 0, !habit.isArchived {
                        HStack(spacing: 3) {
                            Image(systemName: "flame.fill")
                            Text("\(currentStreak)d")
                                .monospacedDigit()
                        }
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.orange)
                    }

                    if habit.allowsNote {
                        HStack(spacing: 3) {
                            Image(systemName: "note.text")
                            Text("Notes")
                        }
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    }

                    if !habit.desc.isEmpty, currentStreak == 0 || habit.isArchived, !habit.allowsNote {
                        Text(habit.desc)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .layoutPriority(1)

            completionControls
                .fixedSize(horizontal: true, vertical: false)
        }
        .contentShape(Rectangle())
        .padding(.vertical, 4)
        .modifier(
            HabitRowSwipeActionsModifier(
                habit: habit,
                sanitizedName: sanitizedName,
                onEdit: { showingEditForm = true },
                onArchive: { viewModel?.archiveHabit() },
                onUnarchive: { viewModel?.unarchiveHabit() },
                onDelete: {
                    habitToDelete = habit
                    showingDeleteConfirmation = true
                }
            )
        )
        .confirmationDialog(
            "Delete Habit?",
            isPresented: $showingDeleteConfirmation,
            presenting: habitToDelete
        ) { target in
            Button("Delete \"\(target.name)\"", role: .destructive) {
                viewModel?.deleteHabit()
            }
            .accessibilityIdentifier("confirm_delete_button")
            Button("Cancel", role: .cancel) {
                habitToDelete = nil
            }
            .accessibilityIdentifier("cancel_delete_button")
        } message: { target in
            if target.completion.isEmpty {
                Text("This habit has no completion history.")
            } else {
                Text("This habit has \(target.completion.count) completion(s). This cannot be undone.")
            }
        }
        .sheet(isPresented: $showingEditForm) {
            HabitFormView(habit: habit)
        }
        .alert("Add Note", isPresented: $showingNoteAlert) {
            TextField("How did it go? (optional)", text: $noteText)
            Button("Skip") {
                completeWithNote(nil)
            }
            Button("Save") {
                completeWithNote(noteText)
            }
        } message: {
            Text("Add an optional note for this completion.")
        }
        .onAppear {
            syncViewModel()
        }
        .onChange(of: date) { _, newDate in
            viewModel?.updateDate(newDate)
        }
        .onChange(of: habit.completion.count) { _, _ in
            viewModel?.updateState()
        }
        .accessibilityIdentifier("habit_cell_\(sanitizedName)")
    }
}

// MARK: - Subviews & Actions

extension HabitRowView {
    @ViewBuilder
    private var completionControls: some View {
        if habit.isArchived {
            Text("Archived")
                .font(.caption.weight(.semibold))
                .foregroundStyle(.secondary)
                .padding(.horizontal, 10)
                .padding(.vertical, 5)
                .background(Color.secondary.opacity(0.14), in: Capsule())
        } else if case let .multipleTimesPerDay(target) = habit.type {
            HStack(spacing: 6) {
                Button {
                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                    viewModel?.decrementCompletion()
                } label: {
                    Image(systemName: "minus.circle.fill")
                        .font(.title3)
                        .foregroundStyle(completedCount == 0 || isFuture ? Color.secondary.opacity(0.4) : habitColor)
                }
                .buttonStyle(.borderless)
                .disabled(completedCount == 0 || isFuture)
                .accessibilityLabel("Decrease \(habit.name)")
                .accessibilityValue("\(completedCount) of \(target)")

                completionIndicator(for: target)

                Button {
                    handleIncrementCompletion()
                } label: {
                    Image(systemName: "plus.circle.fill")
                        .font(.title3)
                        .foregroundStyle(
                            completedCount >= target || isFuture ? Color.secondary
                                .opacity(0.4) : habitColor
                        )
                }
                .buttonStyle(.borderless)
                .disabled(completedCount >= target || isFuture)
                .accessibilityLabel("Increase \(habit.name)")
                .accessibilityValue("\(completedCount) of \(target)")
                .accessibilityIdentifier("completion_button_\(sanitizedName)")
            }
        } else {
            Button {
                handleToggleCompletion()
            } label: {
                completionButtonContent
            }
            .buttonStyle(.borderless)
            .disabled(isFuture)
            .accessibilityLabel("Mark \(habit.name) \(isCompleted ? "incomplete" : "complete")")
            .accessibilityValue(isCompleted ? "Completed" : "Not completed")
            .accessibilityIdentifier("completion_button_\(sanitizedName)")
        }
    }

    private func completionIndicator(for target: Int) -> some View {
        let progress = target > 0 ? min(Double(completedCount) / Double(target), 1.0) : 0
        let fg: Color = progress > 0.5 ? habitColor.contrastingForeground : .primary

        return RoundedRectangle(cornerRadius: 8, style: .continuous)
            .fill(habitColor.opacity(progress == 0 ? 0.14 : progress))
            .frame(width: 44, height: 36)
            .overlay {
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .strokeBorder(habitColor.opacity(0.65), lineWidth: completedCount == 0 ? 1 : 0)
            }
            .overlay {
                Text("\(completedCount)/\(target)")
                    .font(.subheadline.weight(.semibold))
                    .monospacedDigit()
                    .foregroundStyle(fg)
            }
            .accessibilityHidden(true)
    }

    private var completionButtonContent: some View {
        RoundedRectangle(cornerRadius: 8, style: .continuous)
            .fill(habitColor.opacity(isCompleted ? 1.0 : 0.22))
            .frame(width: 38, height: 36)
            .overlay {
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .strokeBorder(habitColor.opacity(isCompleted ? 0 : 0.55), lineWidth: 1)
            }
            .overlay {
                if isCompleted {
                    Image(systemName: "checkmark")
                        .font(.subheadline.weight(.bold))
                        .foregroundStyle(habitColor.contrastingForeground)
                        .symbolEffect(.bounce, value: reduceMotion ? false : isCompleted)
                        .accessibilityIdentifier("completion_checkmark")
                }
            }
    }

    // MARK: - Actions

    private func syncViewModel() {
        if let viewModel {
            viewModel.updateDate(date)
        } else {
            viewModel = HabitRowViewModel(
                habit: habit,
                date: date,
                modelContext: modelContext,
                errorHandler: DependencyContainer.shared.errorHandler,
                dateUtils: settings.dateUtils
            )
        }
    }

    private func handleToggleCompletion() {
        if isCompleted {
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
            viewModel?.toggleCompletion()
        } else if habit.allowsNote {
            pendingCompletionType = .toggle
            noteText = ""
            showingNoteAlert = true
        } else {
            UINotificationFeedbackGenerator().notificationOccurred(.success)
            viewModel?.toggleCompletion()
        }
    }

    private func handleIncrementCompletion() {
        guard case let .multipleTimesPerDay(target) = habit.type, completedCount < target else { return }
        if habit.allowsNote {
            pendingCompletionType = .increment
            noteText = ""
            showingNoteAlert = true
        } else {
            if completedCount + 1 >= target {
                UINotificationFeedbackGenerator().notificationOccurred(.success)
            } else {
                UIImpactFeedbackGenerator(style: .light).impactOccurred()
            }
            viewModel?.incrementCompletion()
        }
    }

    private func completeWithNote(_ note: String?) {
        guard let completionType = pendingCompletionType else { return }
        switch completionType {
        case .toggle:
            UINotificationFeedbackGenerator().notificationOccurred(.success)
            viewModel?.toggleCompletion(withNote: note)
        case .increment:
            if case let .multipleTimesPerDay(target) = habit.type, completedCount + 1 >= target {
                UINotificationFeedbackGenerator().notificationOccurred(.success)
            } else {
                UIImpactFeedbackGenerator(style: .light).impactOccurred()
            }
            viewModel?.incrementCompletion(withNote: note)
        }
        pendingCompletionType = nil
        noteText = ""
    }
}
