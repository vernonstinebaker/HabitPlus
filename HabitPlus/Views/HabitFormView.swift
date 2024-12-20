import SwiftUI
import SwiftData

struct HabitFormView: View {
    // MARK: - Environment
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) var dismiss
    
    // MARK: - Form State
    @State private var name: String
    @State private var desc: String
    @State private var color: Color
    @State private var type: HabitType
    @State private var targetPerDay: Int
    @State private var allowsNote: Bool
    @State private var showingError = false
    @State private var errorMessage: String?
    
    // MARK: - Properties
    private let habit: Habit?
    private let isEditing: Bool
    
    // MARK: - Initialization
    init() {
        self.habit = nil
        self.isEditing = false
        _name = State(initialValue: "")
        _desc = State(initialValue: "")
        _color = State(initialValue: .blue)
        _type = State(initialValue: .oneAndDone)
        _targetPerDay = State(initialValue: 1)
        _allowsNote = State(initialValue: false)
    }
    
    init(habit: Habit) {
        self.habit = habit
        self.isEditing = true
        _name = State(initialValue: habit.name)
        _desc = State(initialValue: habit.desc)
        _color = State(initialValue: Color(hex: habit.color))
        _type = State(initialValue: habit.type)
        _targetPerDay = State(initialValue: habit.targetPerDay)
        _allowsNote = State(initialValue: habit.allowsNote)
    }
    
    // MARK: - Body
    var body: some View {
        NavigationView {
            Form {
                basicInfoSection
                configurationSection
                if type == .multiplePerDay {
                    targetSection
                }
                additionalOptionsSection
            }
            .navigationTitle(isEditing ? "Edit Habit" : "Add Habit")
            .toolbar {
                toolbarButtons
            }
            .alert("Error", isPresented: $showingError) {
                Button("OK") { showingError = false }
            } message: {
                Text(errorMessage ?? "An unknown error occurred")
            }
        }
    }
    
    // MARK: - View Components
    private var basicInfoSection: some View {
        Section {
            TextField("Habit Name", text: $name)
                .textInputAutocapitalization(.words)
            TextField("Description", text: $desc)
                .textInputAutocapitalization(.sentences)
            ColorPicker("Color", selection: $color)
        }
    }
    
    private var configurationSection: some View {
        Section {
            Picker("Type", selection: $type) {
                Text("Once per Day")
                    .tag(HabitType.oneAndDone)
                Text("Multiple per Day")
                    .tag(HabitType.multiplePerDay)
            }
        }
    }
    
    private var targetSection: some View {
        Section {
            Stepper("Target per day: \(targetPerDay)",
                   value: $targetPerDay,
                   in: 1...10)
        }
    }
    
    private var additionalOptionsSection: some View {
        Section {
            Toggle("Allow Notes", isOn: $allowsNote)
        }
    }
    
    private var toolbarButtons: some ToolbarContent {
        Group {
            ToolbarItem(placement: .confirmationAction) {
                Button("Save") {
                    saveHabit()
                }
                .disabled(!isValid)
            }
            ToolbarItem(placement: .cancellationAction) {
                Button("Cancel", role: .cancel) {
                    handleCancel()
                }
            }
        }
    }
    
    // MARK: - Validation
    private var isValid: Bool {
        !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }
    
    // MARK: - Actions
    private func saveHabit() {
        do {
            if let existingHabit = habit {
                updateExistingHabit(existingHabit)
            } else {
                createNewHabit()
            }
            try modelContext.save()
            dismiss()
        } catch {
            errorMessage = "Failed to save habit: \(error.localizedDescription)"
            showingError = true
        }
    }
    
    private func handleCancel() {
        if isEditing {
            modelContext.rollback()
        }
        dismiss()
    }
    
    private func updateExistingHabit(_ habit: Habit) {
        habit.name = name.trimmingCharacters(in: .whitespacesAndNewlines)
        habit.desc = desc.trimmingCharacters(in: .whitespacesAndNewlines)
        habit.color = color.toHex() ?? "#000000"
        habit.type = type
        habit.targetPerDay = targetPerDay
        habit.allowsNote = allowsNote
    }
    
    private func createNewHabit() {
        let newHabit = Habit(
            name: name.trimmingCharacters(in: .whitespacesAndNewlines),
            desc: desc.trimmingCharacters(in: .whitespacesAndNewlines),
            color: color,
            type: type,
            targetPerDay: targetPerDay,
            allowsNote: allowsNote
        )
        modelContext.insert(newHabit)
    }
}

// MARK: - Preview
#Preview {
    HabitFormView()
        .modelContainer(for: Habit.self, inMemory: true)
}
