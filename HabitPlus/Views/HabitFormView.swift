import SwiftUI
import SwiftData

struct HabitFormView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) var dismiss
    
    // Form state
    @State private var name: String
    @State private var desc: String
    @State private var color: Color
    @State private var type: HabitType
    @State private var targetPerDay: Int
    @State private var allowsNote: Bool
    
    // Optional habit for editing mode
    private let habit: Habit?
    private let isEditing: Bool
    
    // Initialize for creating new habit
    init() {
        self.habit = nil
        self.isEditing = false
        // Initialize state with defaults
        _name = State(initialValue: "")
        _desc = State(initialValue: "")
        _color = State(initialValue: .blue)
        _type = State(initialValue: .oneAndDone)
        _targetPerDay = State(initialValue: 1)
        _allowsNote = State(initialValue: false)
    }
    
    // Initialize for editing existing habit
    init(habit: Habit) {
        self.habit = habit
        self.isEditing = true
        // Initialize state with habit values
        _name = State(initialValue: habit.name)
        _desc = State(initialValue: habit.desc)
        _color = State(initialValue: Color(hex: habit.color))
        _type = State(initialValue: habit.type)
        _targetPerDay = State(initialValue: habit.targetPerDay)
        _allowsNote = State(initialValue: habit.allowsNote)
    }
    
    var body: some View {
        NavigationView {
            Form {
                TextField("Habit Name", text: $name)
                TextField("Description", text: $desc)
                ColorPicker("Color", selection: $color)
                Picker("Type", selection: $type) {
                    Text("Once per Day").tag(HabitType.oneAndDone)
                    Text("Multiple per Day").tag(HabitType.multiplePerDay)
                }
                if type == .multiplePerDay {
                    Stepper("Target per day: \(targetPerDay)", value: $targetPerDay, in: 1...10)
                }
                Toggle("Allow Notes", isOn: $allowsNote)
            }
            .navigationTitle(isEditing ? "Edit Habit" : "Add Habit")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        saveHabit()
                    }
                }
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel", role: .cancel) {
                        if isEditing {
                            modelContext.rollback()
                        }
                        dismiss()
                    }
                }
            }
        }
    }
    
    private func saveHabit() {
        if let existingHabit = habit {
            // Update existing habit
            existingHabit.name = name
            existingHabit.desc = desc
            existingHabit.color = color.toHex() ?? "#000000"
            existingHabit.type = type
            existingHabit.targetPerDay = targetPerDay
            existingHabit.allowsNote = allowsNote
        } else {
            // Create new habit
            let newHabit = Habit(
                name: name,
                desc: desc,
                color: color,
                type: type,
                targetPerDay: targetPerDay,
                allowsNote: allowsNote
            )
            modelContext.insert(newHabit)
        }
        
        do {
            try modelContext.save()
            dismiss()
        } catch {
            print("Failed to save habit: \(error)")
        }
    }
}
