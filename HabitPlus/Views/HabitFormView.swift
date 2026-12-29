import SwiftData
import SwiftUI

struct HabitFormView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Query private var habits: [Habit]

    @State private var viewModel: HabitFormViewModel
    @State private var showingValidationError = false
    @State private var validationMessage = ""

    init(habit: Habit? = nil, startDate: Date? = nil) {
        if let habit {
            _viewModel = State(wrappedValue: HabitFormViewModel(habit: habit))
        } else {
            _viewModel = State(wrappedValue: HabitFormViewModel(startDate: startDate))
        }
    }

    private var hasDuplicateName: Bool {
        viewModel.hasDuplicateName(in: habits)
    }

    private var isValidForm: Bool {
        viewModel.isValid(existingHabits: habits)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Habit Details") {
                    TextField("Name", text: $viewModel.name)
                        .submitLabel(.done)
                        .accessibilityIdentifier("habit_name_field")

                    if hasDuplicateName {
                        Label("A habit with this name already exists", systemImage: "exclamationmark.triangle.fill")
                            .font(.caption)
                            .foregroundStyle(.orange)
                            .accessibilityIdentifier("duplicate_name_error")
                    }

                    TextField("Description (optional)", text: $viewModel.desc)
                        .submitLabel(.done)

                    ColorPicker("Color", selection: $viewModel.selectedColor, supportsOpacity: false)
                }
                .glassRow()

                Section("Schedule") {
                    WeekdayPicker(selectedDays: $viewModel.selectedDays)

                    if viewModel.selectedDays == .none {
                        Label("Please select at least one day", systemImage: "exclamationmark.triangle.fill")
                            .font(.caption)
                            .foregroundStyle(.orange)
                            .accessibilityIdentifier("no_days_warning")
                    }

                    Toggle("Multiple times per day", isOn: $viewModel.isMultiplePerDay)

                    if viewModel.isMultiplePerDay {
                        Stepper("Target: \(viewModel.targetCount) times", value: $viewModel.targetCount, in: 2 ... 10)
                            .monospacedDigit()
                    }
                }
                .glassRow()

                Section("Reminder") {
                    Toggle("Enable daily reminder", isOn: $viewModel.hasReminder)
                        .accessibilityIdentifier("reminder_toggle")

                    if viewModel.hasReminder {
                        DatePicker(
                            "Reminder time",
                            selection: $viewModel.reminderTime,
                            displayedComponents: .hourAndMinute
                        )
                        .accessibilityIdentifier("reminder_time_picker")
                    }
                }
                .glassRow()

                Section("Options") {
                    Toggle("Allow notes", isOn: $viewModel.allowsNote)

                    if viewModel.isEditing {
                        Toggle("Archive habit", isOn: $viewModel.isArchived)
                            .accessibilityIdentifier("archive_habit_toggle")
                    }
                }
                .glassRow()
            }
            .scrollDismissesKeyboard(.interactively)
            .appFormBackground()
            .navigationTitle(viewModel.isEditing ? "Edit Habit" : "Add Habit")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }

                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        saveHabit()
                    }
                    .disabled(!isValidForm)
                    .accessibilityIdentifier("save_habit_button")
                }
            }
            .alert("Validation Error", isPresented: $showingValidationError) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(validationMessage)
            }
        }
    }

    private func saveHabit() {
        if let message = viewModel.validationMessage(existingHabits: habits) {
            validationMessage = message
            showingValidationError = true
            return
        }

        let savedHabit = viewModel.save(modelContext: modelContext)
        try? modelContext.save()

        let shouldSchedule = viewModel.hasReminder && !viewModel.isArchived
        Task {
            if shouldSchedule {
                await NotificationManager.shared.scheduleNotification(for: savedHabit)
            } else {
                await NotificationManager.shared.removeNotifications(for: savedHabit)
            }
        }

        dismiss()
    }
}

#Preview {
    HabitFormView()
        .modelContainer(for: [Habit.self, HabitEntry.self], inMemory: true)
        .environment(AppSettings())
}
