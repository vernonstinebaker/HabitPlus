import SwiftUI

struct HabitCompletionIndicator: View {
    let color: Color
    let count: Int
    let target: Int
    let updateCompletion: (Int) -> Void

    var body: some View {
        HStack(spacing: 8) {
            if target > 1 {
                CustomButton(systemName: "minus.circle", action: {
                    print("Decrement tapped. Current count: \(count)")
                    updateCompletion(max(count - 1, 0))
                })
                .disabled(count == 0)
            }

            ZStack {
                RoundedRectangle(cornerRadius: 5)
                    .fill(color)
                    .opacity(count > 0 ? 1.0 : 0.3)
                    .frame(width: 40, height: 40)
                    .onTapGesture {
                        if target == 1 {
                            print("Toggle tapped. Current count: \(count)")
                            updateCompletion(count == 0 ? 1 : 0)
                        }
                    }
                if target == 1 {
                    if count > 0 {
                        Image(systemName: "checkmark")
                            .foregroundColor(.white)
                    } else {
                        Color.clear
                            .frame(width: 20, height: 20)
                    }
                } else {
                    Text("\(count)/\(target)")
                        .foregroundColor(.white)
                        .font(.system(size: 14, weight: .bold))
                }
            }
            .frame(width: 40, height: 40)

            if target > 1 {
                CustomButton(systemName: "plus.circle", action: {
                    print("Increment tapped. Current count: \(count)")
                    updateCompletion(min(count + 1, target))
                })
                .disabled(count == target)
            }
        }
        .frame(width: 100)
        .onChange(of: count) { oldValue, newValue in
            print("Count changed from \(oldValue) to \(newValue)")
        }
    }
}

struct CustomButton: View {
    let systemName: String
    let action: () -> Void

    var body: some View {
        Image(systemName: systemName)
            .foregroundColor(.blue)
            .contentShape(Rectangle())
            .onTapGesture {
                action()
            }
    }
}
