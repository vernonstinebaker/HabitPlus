import SwiftUI
import SwiftData

struct HabitFormView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Query private var habits: [Habit]
    
    @State private var name: String = ""
    @State private var desc: String = ""
    @State private var selectedColor: Color = .blue
    @State private var selectedDays: DaySelection = .all
    @State private var isMultiplePerDay: Bool = false
    @State private var targetCount: Int = 3
    @State private var allowsNote: Bool = false
    @State private var hasReminder: Bool = false
    @State private var reminderTime: Date = Calendar.current.date(bySettingHour: 9, minute: 0, second: 0, of: Date())!
    @State private var isArchived: Bool = false
    @State private var showingValidationError: Bool = false
    @State private var validationMessage: String = ""
    
    let habit: Habit?
    let startDate: Date?
    
    init(habit: Habit? = nil, startDate: Date? = nil) {
        self.habit = habit
        self.startDate = startDate
        
        if let habit = habit {
            _name = State(initialValue: habit.name)
            _desc = State(initialValue: habit.desc)
            _selectedColor = State(initialValue: Color(hex: habit.color))
            _selectedDays = State(initialValue: habit.selectedDays)
            switch habit.type {
            case .oncePerDay:
                _isMultiplePerDay = State(initialValue: false)
                _targetCount = State(initialValue: 3)
            case .multipleTimesPerDay(let count):
                _isMultiplePerDay = State(initialValue: true)
                _targetCount = State(initialValue: count)
            }
            _allowsNote = State(initialValue: habit.allowsNote)
            _hasReminder = State(initialValue: habit.reminderTime != nil)
            _isArchived = State(initialValue: habit.isArchived)
            if let time = habit.reminderTime {
                _reminderTime = State(initialValue: time)
            }
        }
    }
    
    var body: some View {
        NavigationStack {
            Form {

                Section("Habit Details") {
                    TextField("Name", text: $name)
                        .accessibilityIdentifier("habit_name_field")
                    
                    // Inline error for duplicate name
                    if hasDuplicateName {
                        HStack {
                            Image(systemName: "exclamationmark.triangle.fill")
                                .foregroundColor(.orange)
                            Text("A habit with this name already exists")
                                .font(.caption)
                                .foregroundColor(.orange)
                                .accessibilityIdentifier("duplicate_name_error")
                        }
                        .padding(.top, 4)
                    }
                    
                    TextField("Description", text: $desc)
                    
                    ColorPicker("Color", selection: $selectedColor)
                }
                .listRowBackground(Color.white.opacity(0.45))
                
                Section("Schedule") {
                    WeekdayPicker(selectedDays: $selectedDays)
                    
                    // Validation error for no days selected
                    if showingValidationError && selectedDays == .none {
                        HStack {
                            Image(systemName: "exclamationmark.triangle.fill")
                                .foregroundColor(.orange)
                            Text("Please select at least one day")
                                .font(.caption)
                                .foregroundColor(.orange)
                                .accessibilityIdentifier("no_days_warning")
                        }
                        .padding(.top, 4)
                    }
                    
                    Toggle("Multiple times per day", isOn: $isMultiplePerDay)
                    
                    if isMultiplePerDay {
                        Stepper("Target: \(targetCount) times", value: $targetCount, in: 2...10)
                    }
                }
                .listRowBackground(Color.white.opacity(0.45))
                
                Section("Reminder") {
                    Toggle("Enable daily reminder", isOn: $hasReminder)
                        .accessibilityIdentifier("reminder_toggle")
                    
                    if hasReminder {
                        DatePicker(
                            "Reminder time",
                            selection: $reminderTime,
                            displayedComponents: .hourAndMinute
                        )
                        .accessibilityIdentifier("reminder_time_picker")
                    }
                }
                .listRowBackground(Color.white.opacity(0.45))
                
                Section("Options") {
                    Toggle("Allow notes", isOn: $allowsNote)
                    
                    if habit != nil {
                        Toggle("Archive habit", isOn: $isArchived)
                            .accessibilityIdentifier("archive_habit_toggle")
                    }
                }
                .listRowBackground(Color.white.opacity(0.45))
            }
            .appFormBackground()
            .navigationTitle(habit == nil ? "Add Habit" : "Edit Habit")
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
                    .disabled(!isValidHabit)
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
    
    // MARK: - Validation
    
    private var isValidHabit: Bool {
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        return !trimmedName.isEmpty 
            && selectedDays != .none
            && !hasDuplicateName
    }
    
    private var hasDuplicateName: Bool {
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedName.isEmpty else { return false }
        
        return habits.contains { existingHabit in
            existingHabit.name.lowercased() == trimmedName.lowercased() 
                && existingHabit !== habit
        }
    }
    
    // MARK: - Save
    
    private func saveHabit() {
        // Validate form
        guard isValidHabit else {
            if name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                validationMessage = "Please enter a habit name"
            } else if selectedDays == .none {
                validationMessage = "Please select at least one day"
            } else if hasDuplicateName {
                validationMessage = "A habit with this name already exists"
            }
            showingValidationError = true
            return
        }
        
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedDesc = desc.trimmingCharacters(in: .whitespacesAndNewlines)
        let finalReminderTime: Date? = hasReminder ? reminderTime : nil
        
        if let habit = habit {
            // Update existing habit
            habit.name = trimmedName
            habit.desc = trimmedDesc
            habit.color = selectedColor.toHex() ?? "#000000"
            habit.selectedDays = selectedDays
            habit.type = isMultiplePerDay ? .multipleTimesPerDay(count: targetCount) : .oncePerDay
            habit.allowsNote = allowsNote
            habit.reminderTime = finalReminderTime
            habit.isArchived = isArchived
            
            // Schedule/cancel notifications
            Task {
                if hasReminder && !isArchived {
                    await NotificationManager.shared.scheduleNotification(for: habit)
                } else {
                    await NotificationManager.shared.removeNotifications(for: habit)
                }
            }
        } else {
            // Create new habit
            let creationDate = startDate ?? Date()
            let newHabit = Habit(
                name: trimmedName,
                desc: trimmedDesc,
                color: selectedColor,
                type: isMultiplePerDay ? .multipleTimesPerDay(count: targetCount) : .oncePerDay,
                targetPerDay: isMultiplePerDay ? targetCount : 1,
                allowsNote: allowsNote,
                selectedDays: selectedDays,
                reminderTime: finalReminderTime,
                isArchived: isArchived,
                creationDate: creationDate
            )
            modelContext.insert(newHabit)
            
            // Schedule notification if enabled
            if hasReminder && !isArchived {
                Task {
                    await NotificationManager.shared.scheduleNotification(for: newHabit)
                }
            }
        }
        
        dismiss()
    }
}

// MARK: - Preview

#Preview {
    HabitFormView()
        .modelContainer(for: Habit.self, inMemory: true)
}
