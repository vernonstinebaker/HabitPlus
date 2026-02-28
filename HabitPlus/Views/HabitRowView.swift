import SwiftUI
import SwiftData

struct HabitRowView: View {
    @Bindable var habit: Habit
    @Environment(\.modelContext) private var modelContext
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

    var body: some View {
        HStack(spacing: 16) {
            Text(habit.name)
                .lineLimit(1)
                .frame(maxWidth: .infinity, alignment: .leading)
                .layoutPriority(1)
            
            Group {
                if case let .multipleTimesPerDay(target) = habit.type {
                    HStack(spacing: 8) {
                        Button {
                            viewModel?.decrementCompletion()
                        } label: {
                            Image(systemName: "minus.circle")
                                .imageScale(.large)
                        }
                        .buttonStyle(.borderless)
                        .disabled(completedCount == 0 || isFuture)
                        .tint(habitColor)
                        
                        completionIndicator(for: target)
                        
                        Button {
                            handleIncrementCompletion()
                        } label: {
                            Image(systemName: "plus.circle")
                                .imageScale(.large)
                        }
                        .buttonStyle(.borderless)
                        .disabled(completedCount >= target || isFuture)
                        .tint(habitColor)
                    }
                    .padding(.trailing, 32)
                } else {
                    HStack {
                        Spacer()
                        Button {
                            handleToggleCompletion()
                        } label: {
                            completionButtonContent()
                        }
                        .buttonStyle(.borderless)
                        .disabled(isFuture)
                        .accessibilityIdentifier("completion_button_\(habit.name.replacingOccurrences(of: " ", with: "_"))")
                        Spacer()
                    }
                    .padding(.trailing, 24)
                }
            }
            .frame(width: UIScreen.main.bounds.width * 0.15)
            .allowsHitTesting(true)
        }
        .contentShape(Rectangle())
        .padding(.vertical, 4)
        .swipeActions(edge: .trailing, allowsFullSwipe: false) {
            if habit.isArchived {
                Button {
                    viewModel?.unarchiveHabit()
                } label: {
                    Label("Unarchive", systemImage: "arrow.up.bin")
                }
                .tint(.green)
                .accessibilityIdentifier("unarchive_button_\(habit.name.replacingOccurrences(of: " ", with: "_"))")
                
                Button(role: .destructive) {
                    habitToDelete = habit
                    showingDeleteConfirmation = true
                } label: {
                    Label("Delete", systemImage: "trash")
                }
                .accessibilityIdentifier("delete_button_\(habit.name.replacingOccurrences(of: " ", with: "_"))")
            } else {
                Button {
                    viewModel?.archiveHabit()
                } label: {
                    Label("Archive", systemImage: "archivebox")
                }
                .tint(.gray)
                .accessibilityIdentifier("archive_button_\(habit.name.replacingOccurrences(of: " ", with: "_"))")
                
                Button(role: .destructive) {
                    habitToDelete = habit
                    showingDeleteConfirmation = true
                } label: {
                    Label("Delete", systemImage: "trash")
                }
                .accessibilityIdentifier("delete_button_\(habit.name.replacingOccurrences(of: " ", with: "_"))")
                
                Button {
                    showingEditForm = true
                } label: {
                    Label("Edit", systemImage: "pencil")
                }
                .tint(.blue)
                .accessibilityIdentifier("edit_button_\(habit.name.replacingOccurrences(of: " ", with: "_"))")
            }
        }
        .confirmationDialog(
            "Delete Habit?",
            isPresented: $showingDeleteConfirmation,
            presenting: habitToDelete
        ) { habit in
            Button("Delete \"\(habit.name)\"", role: .destructive) {
                viewModel?.deleteHabit()
            }
            .accessibilityIdentifier("confirm_delete_button")
            Button("Cancel", role: .cancel) {
                habitToDelete = nil
            }
            .accessibilityIdentifier("cancel_delete_button")
        } message: { habit in
            if habit.completion.isEmpty {
                Text("This habit has no completion history.")
            } else {
                Text("This habit has \(habit.completion.count) completion(s). This cannot be undone.")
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
            Text("Add an optional note for this completion")
        }
        .onAppear {
            if viewModel == nil {
                viewModel = DependencyContainer.shared.makeHabitRowViewModel(
                    habit: habit,
                    date: date,
                    modelContext: modelContext
                )
            }
        }
        .id("habit_cell_\(habit.name)")
        .accessibilityIdentifier("habit_cell_\(habit.name.replacingOccurrences(of: " ", with: "_"))")
    }
    
    // MARK: - Computed Properties (delegated to ViewModel)
    
    private var completedCount: Int {
        viewModel?.completedCount ?? 0
    }
    
    private var isCompleted: Bool {
        viewModel?.isCompletedForToday ?? false
    }
    
    private var isFuture: Bool {
        viewModel?.isFutureDate ?? false
    }
    
    private var habitColor: Color {
        viewModel?.habitColor ?? .blue
    }
    
    // MARK: - Components
    
    @ViewBuilder
    private func completionIndicator(for target: Int) -> some View {
        let progress = Double(completedCount) / Double(target)
        
        RoundedRectangle(cornerRadius: 5)
            .fill(habitColor)
            .opacity(progress)
            .frame(width: 40, height: 40)
            .overlay(
                RoundedRectangle(cornerRadius: 5)
                    .strokeBorder(habitColor, lineWidth: completedCount == 0 ? 0.5 : 0)
            )
            .overlay(
                Text("\(completedCount)/\(target)")
                    .font(.subheadline)
                    .foregroundStyle(progress > 0.5 ? .white : .primary)
            )
    }
    
    @ViewBuilder
    private func completionButtonContent() -> some View {
        RoundedRectangle(cornerRadius: 5)
            .fill(habitColor)
            .opacity(isCompleted ? 1.0 : 0.3)
            .frame(width: 40, height: 40)
            .overlay {
                if isCompleted {
                    Image(systemName: "checkmark")
                        .foregroundStyle(.white)
                        .symbolEffect(.bounce)
                        .accessibilityIdentifier("completion_checkmark")
                }
            }
    }
    
    // MARK: - UI Actions
    
    private func handleToggleCompletion() {
        if isCompleted {
            viewModel?.toggleCompletion()
        } else {
            if habit.allowsNote {
                pendingCompletionType = .toggle
                noteText = ""
                showingNoteAlert = true
            } else {
                viewModel?.toggleCompletion()
            }
        }
    }
    
    private func handleIncrementCompletion() {
        guard case let .multipleTimesPerDay(target) = habit.type,
              completedCount < target else { return }
        
        if habit.allowsNote {
            pendingCompletionType = .increment
            noteText = ""
            showingNoteAlert = true
        } else {
            viewModel?.incrementCompletion()
        }
    }
    
    private func completeWithNote(_ note: String?) {
        guard let completionType = pendingCompletionType else { return }
        
        switch completionType {
        case .toggle:
            viewModel?.toggleCompletion(withNote: note)
        case .increment:
            viewModel?.incrementCompletion(withNote: note)
        }
        
        pendingCompletionType = nil
        noteText = ""
    }
}
