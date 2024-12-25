import SwiftUI

@MainActor
final class FeedbackGenerator: ObservableObject {
    private let generator = UIImpactFeedbackGenerator(style: .medium)
    
    func play() {
        generator.impactOccurred(intensity: 0.5)
    }
}

struct HabitCompletionIndicator: View {
    // MARK: - Properties
    let color: Color
    let count: Int
    let target: Int
    let updateCompletion: (Int) -> Void
    
    // Use FeedbackGenerator instead of HapticFeedback
    @StateObject private var feedback = FeedbackGenerator()
    
    // MARK: - Computed Properties remain the same
    private var isCompleted: Bool {
        count > 0
    }
    
    private var isAtMaxTarget: Bool {
        count == target
    }
    
    private var isMultipleTarget: Bool {
        target > 1
    }
    
    // MARK: - Body
    var body: some View {
        HStack(spacing: 8) {
            if isMultipleTarget {
                decrementButton
            }
            
            Spacer()
            
            completionIndicator
            
            Spacer()
            
            if isMultipleTarget {
                incrementButton
            }
        }
        .frame(width: 100)
        .animation(.easeInOut, value: count)
    }
    
    // MARK: - View Components
    private var completionIndicator: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 5)
                .fill(color)
                .opacity(isCompleted ? 1.0 : 0.3)
                .animation(.easeInOut, value: isCompleted)
            
            indicatorContent
        }
        .frame(width: 40, height: 40)
        .contentShape(Rectangle())
        .onTapGesture {
            handleIndicatorTap()
        }
    }
    
    private var indicatorContent: some View {
        Group {
            if target == 1 {
                if isCompleted {
                    Image(systemName: "checkmark")
                        .foregroundStyle(.white)
                        .symbolEffect(.bounce, value: isCompleted)
                } else {
                    Color.clear
                }
            } else {
                Text("\(count)/\(target)")
                    .foregroundStyle(.white)
                    .fontWeight(.bold)
                    .font(.callout)
            }
        }
    }
    
    private var decrementButton: some View {
        Components.CircleButton(
            systemImage: "minus.circle",
            action: decrementCount,
            isDisabled: count == 0
        )
    }
    
    private var incrementButton: some View {
        Components.CircleButton(
            systemImage: "plus.circle",
            action: incrementCount,
            isDisabled: isAtMaxTarget
        )
    }
    
    // MARK: - Actions
    private func handleIndicatorTap() {
        guard target == 1 else { return }
        updateCompletion(isCompleted ? 0 : 1)
        feedback.play()
    }
    
    private func decrementCount() {
        updateCompletion(max(count - 1, 0))
        feedback.play()
    }
    
    private func incrementCount() {
        updateCompletion(min(count + 1, target))
        feedback.play()
    }
}

// MARK: - Supporting Views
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
        // Single completion preview
        HabitCompletionIndicator(
            color: .blue,
            count: 0,
            target: 1,
            updateCompletion: { _ in }
        )
        
        // Multiple completion preview
        HabitCompletionIndicator(
            color: .green,
            count: 2,
            target: 5,
            updateCompletion: { _ in }
        )
        
        // Max completion preview
        HabitCompletionIndicator(
            color: .red,
            count: 5,
            target: 5,
            updateCompletion: { _ in }
        )
    }
    .padding()
}

