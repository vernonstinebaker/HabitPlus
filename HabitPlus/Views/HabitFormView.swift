import SwiftUI
import SwiftData

struct HabitFormView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) var dismiss
    @State private var name = ""
    @State private var desc = ""
    @State private var color = Color.blue
    @State private var type: HabitType = .oneAndDone
    @State private var targetPerDay = 1
    @State private var allowsNote = false
    
    var habit: Habit?
    
    var body: some View {
        NavigationView {
            Form {
                TextField("Habit Name", text: $name)
                TextField("Description", text: $desc)
                ColorPicker("Color", selection: $color)
                Picker("Type", selection: $type) {
                    Text("One and Done").tag(HabitType.oneAndDone)
                    Text("Multiple Per Day").tag(HabitType.multiplePerDay)
                }
                if type == .multiplePerDay {
                    Stepper("Target per day: \(targetPerDay)", value: $targetPerDay, in: 1...10)
                }
                Toggle("Allow Notes", isOn: $allowsNote)
            }
            .navigationTitle(habit == nil ? "Add Habit" : "Edit Habit")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        saveHabit()
                    }
                }
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel", role: .cancel) {
                        dismiss()
                    }
                }
            }
        }
        .onAppear {
            if let habit = habit {
                name = habit.name
                desc = habit.desc
                color = Color(hex: habit.color)
                type = habit.type
                targetPerDay = habit.targetPerDay
                allowsNote = habit.allowsNote
            }
        }
    }
    
    private func saveHabit() {
        if let habit = habit {
            // Update existing habit
            habit.name = name
            habit.desc = desc
            habit.color = color.toHex() ?? "#000000"
            habit.type = type
            habit.targetPerDay = targetPerDay
            habit.allowsNote = allowsNote
        } else {
            // Create new habit
            let newHabit = Habit(name: name, desc: desc, color: color, type: type, targetPerDay: targetPerDay, allowsNote: allowsNote)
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
