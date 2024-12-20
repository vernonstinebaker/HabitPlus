import SwiftUI

struct HabitCompletionIndicator: View {
    // MARK: - Properties
    let color: Color
    let count: Int
    let target: Int
    let updateCompletion: (Int) -> Void
    
    // MARK: - Computed Properties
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
    }
    
    // MARK: - View Components
    private var completionIndicator: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 5)
                .fill(color)
                .opacity(isCompleted ? 1.0 : 0.3)
            
            indicatorContent
        }
        .frame(width: 40, height: 40)
        .onTapGesture {
            handleIndicatorTap()
        }
    }
    
    private var indicatorContent: some View {
        Group {
            if target == 1 {
                if isCompleted {
                    Image(systemName: "checkmark")
                        .foregroundColor(.white)
                } else {
                    Color.clear
                }
            } else {
                Text("\(count)/\(target)")
                    .foregroundColor(.white)
                    .font(.system(size: 14, weight: .bold))
            }
        }
    }
    
    private var decrementButton: some View {
        CircleButton(
            systemImage: "minus.circle",
            action: decrementCount,
            isDisabled: count == 0
        )
    }
    
    private var incrementButton: some View {
        CircleButton(
            systemImage: "plus.circle",
            action: incrementCount,
            isDisabled: isAtMaxTarget
        )
    }
    
    // MARK: - Actions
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

// MARK: - Supporting Views
private struct CircleButton: View {
    let systemImage: String
    let action: () -> Void
    let isDisabled: Bool
    
    var body: some View {
        Button(action: action) {
            Image(systemName: systemImage)
        }
        .buttonStyle(PlainButtonStyle())
        .foregroundColor(.accentColor)
        .disabled(isDisabled)
    }
}

// MARK: - Preview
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
    }
    .padding()
}
