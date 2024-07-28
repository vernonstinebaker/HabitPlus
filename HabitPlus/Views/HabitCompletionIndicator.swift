import SwiftUI

struct HabitCompletionIndicator: View {
    let color: Color
    let count: Int
    let target: Int
    let updateCompletion: (Int) -> Void

    var body: some View {
        HStack(spacing: 8) {
            if target > 1 {
                Button(action: {
                    print("Decrement tapped. Current count: \(count)")
                    updateCompletion(max(count - 1, 0))
                }) {
                    Image(systemName: "minus.circle")
                }
                .foregroundColor(.accentColor)
                .buttonStyle(PlainButtonStyle())
                .disabled(count == 0)
            }
            
            Spacer()

            ZStack {
                RoundedRectangle(cornerRadius: 5)
                    .fill(color)
                    .opacity(count > 0 ? 1.0 : 0.3)
                if target == 1 {
                    if count > 0 {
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
            .frame(width: 40, height: 40)
            .onTapGesture {
                if target == 1 {
                    updateCompletion(count == 0 ? 1 : 0)
                }
            }
            
            Spacer()

            if target > 1 {
                Button(action: {
                    print("Increment tapped. Current count: \(count)")
                    updateCompletion(min(count + 1, target))
                }) {
                    Image(systemName: "plus.circle")
                }
                .buttonStyle(PlainButtonStyle())
                .foregroundColor(.accentColor)
                .disabled(count == target)
            }
        }
        .frame(width: 100)
        .onChange(of: count) { oldValue, newValue in
            print("Count changed from \(oldValue) to \(newValue)")
        }
    }
}
