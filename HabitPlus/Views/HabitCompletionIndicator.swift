import SwiftUI

struct HabitCompletionIndicator: View {
    // Properties remain the same
    let color: Color
    let count: Int
    let target: Int
    let updateCompletion: (Int) -> Void
    
    private var isCompleted: Bool {
        count > 0
    }
    
    private var isAtMaxTarget: Bool {
        count == target
    }
    
    private var isMultipleTarget: Bool {
        target > 1
    }
    
    var body: some View {
        HStack(spacing: 8) {
            if isMultipleTarget {
                decrementButton
            }
            
            Spacer()
            
            // Updated completion indicator with improved accessibility
            Button(action: handleIndicatorTap) {
                ZStack {
                    RoundedRectangle(cornerRadius: 5)
                        .fill(color)
                        .opacity(isCompleted ? 1.0 : 0.3)
                    
                    if target == 1 {
                        if isCompleted {
                            Image(systemName: "checkmark")
                                .foregroundStyle(.white)
                                .symbolEffect(.bounce, value: isCompleted)
                        }
                    } else {
                        Text("\(count)/\(target)")
                            .foregroundStyle(.white)
                            .fontWeight(.bold)
                            .font(.callout)
                    }
                }
                .frame(width: 40, height: 40)
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("toggle-completion")
            .accessibilityLabel(isCompleted ? "Mark as not completed" : "Mark as completed")
            .accessibilityValue(isCompleted ? "Completed" : "Not completed")
            
            Spacer()
            
            if isMultipleTarget {
                incrementButton
            }
        }
        .frame(width: 100)
        .animation(.easeInOut, value: count)
    }
    
    private var decrementButton: some View {
        Components.CircleButton(
            systemImage: "minus.circle",
            action: decrementCount,
            isDisabled: count == 0
        )
        .accessibilityLabel("Decrease completion count")
        .accessibilityValue("Current count: \(count)")
        .accessibilityIdentifier("decrement-button")
    }
    
    private var incrementButton: some View {
        Components.CircleButton(
            systemImage: "plus.circle",
            action: incrementCount,
            isDisabled: isAtMaxTarget
        )
        .accessibilityLabel("Increase completion count")
        .accessibilityValue("Current count: \(count)")
        .accessibilityIdentifier("increment-button")
    }
    
    // Action methods remain the same
    private func handleIndicatorTap() {
        guard target == 1 else { return }
        updateCompletion(isCompleted ? 0 : 1)
    }
    
    private func decrementCount() {
        updateCompletion(max(count - 1, 0))
    }
    
    private func incrementCount() {
        updateCompletion(min(count + 1, target))
    }
}

// Components enum remains the same
private enum Components {
    struct CircleButton: View {
        let systemImage: String
        let action: () -> Void
        let isDisabled: Bool
        
        var body: some View {
            Button(action: action) {
                Image(systemName: systemImage)
                    .imageScale(.large)
                    .symbolEffect(.pulse, value: !isDisabled)
            }
            .buttonStyle(.plain)
            .tint(isDisabled ? .secondary : .blue)
            .disabled(isDisabled)
        }
    }
}

// Preview remains the same
#Preview {
    VStack(spacing: 20) {
        HabitCompletionIndicator(
            color: .blue,
            count: 0,
            target: 1,
            updateCompletion: { _ in }
        )
        
        HabitCompletionIndicator(
            color: .green,
            count: 2,
            target: 5,
            updateCompletion: { _ in }
        )
        
        HabitCompletionIndicator(
            color: .red,
            count: 5,
            target: 5,
            updateCompletion: { _ in }
        )
    }
    .padding()
}

// End of file. No additional code.
