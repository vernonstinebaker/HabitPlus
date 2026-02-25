import SwiftUI

struct WeekdayPicker: View {
    @Binding var selectedDays: DaySelection
    @State private var hoveredDay: DaySelection = []
    
    private let days: [(DaySelection, String, String)] = [
        (.sunday, "S", "Sunday"),
        (.monday, "M", "Monday"),
        (.tuesday, "T", "Tuesday"),
        (.wednesday, "W", "Wednesday"),
        (.thursday, "T", "Thursday"),
        (.friday, "F", "Friday"),
        (.saturday, "S", "Saturday")
    ]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Scheduled Days")
                .font(.subheadline)
                .foregroundStyle(.secondary)
            
            HStack(spacing: 6) {
                ForEach(days, id: \.0.rawValue) { day, label, fullName in
                    DayButton(
                        label: label,
                        fullName: fullName,
                        isSelected: selectedDays.contains(day),
                        isHovered: hoveredDay.contains(day)
                    ) {
                        selectedDays.toggle(day)
                    }
                    .onHover { isHovered in
                        if isHovered {
                            hoveredDay.insert(day)
                        } else {
                            hoveredDay.remove(day)
                        }
                    }
                }
            }
            
            if selectedDays != .all {
                HStack {
                    Text("\(selectedDays.count) days per week")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    
                    Spacer()
                    
                    Button("All Days") {
                        selectedDays = .all
                    }
                    .font(.caption)
                    .buttonStyle(.plain)
                    .foregroundStyle(Color.accentColor)
                }
            }
        }
    }
}

// MARK: - Day Button

struct DayButton: View {
    let label: String
    let fullName: String
    let isSelected: Bool
    let isHovered: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(label)
                .font(.system(.subheadline, design: .rounded, weight: .medium))
                .frame(width: 36, height: 36)
                .background(backgroundColor)
                .foregroundStyle(foregroundColor)
                .clipShape(Circle())
                .overlay(
                    Circle()
                        .strokeBorder(Color.accentColor, lineWidth: isSelected ? 2 : 0)
                )
        }
        .buttonStyle(.plain)
        .accessibilityLabel(fullName)
        .accessibilityValue(isSelected ? "Selected" : "Not selected")
        .accessibilityHint("Double tap to \(isSelected ? "deselect" : "select")")
    }
    
    private var backgroundColor: Color {
        if isSelected {
            return Color.accentColor
        } else if isHovered {
            return Color.accentColor.opacity(0.15)
        } else {
            return Color.secondary.opacity(0.1)
        }
    }
    
    private var foregroundColor: Color {
        isSelected ? .white : .primary
    }
}

// MARK: - Preview
#Preview {
    struct PreviewWrapper: View {
        @State var selectedDays: DaySelection = .weekdays
        
        var body: some View {
            Form {
                Section("Schedule") {
                    WeekdayPicker(selectedDays: $selectedDays)
                }
            }
            .padding()
        }
    }
    
    return PreviewWrapper()
}