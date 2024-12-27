import SwiftUI

struct HabitOverviewView: View {
    // MARK: - Properties
    let habit: Habit
    @State private var selectedYear: Int
    @State private var selectedQuarter: Int
    
    // Initialize with current year and quarter
    init(habit: Habit) {
        self.habit = habit
        let calendar = Calendar.current
        let currentYear = calendar.component(.year, from: Date())
        let currentMonth = calendar.component(.month, from: Date())
        _selectedYear = State(initialValue: currentYear)
        _selectedQuarter = State(initialValue: ((currentMonth - 1) / 3) + 1)
    }
    
    var body: some View {
        VStack(spacing: 20) {
            // Year selector
            HStack {
                Button(action: { selectedYear -= 1 }) {
                    Image(systemName: "chevron.left")
                }
                
                Text(String(selectedYear))
                    .font(.title2)
                    .fontWeight(.bold)
                
                Button(action: { selectedYear += 1 }) {
                    Image(systemName: "chevron.right")
                }
            }
            .padding(.top)
            
            // Quarter selector
            HStack(spacing: 20) {
                ForEach(1...4, id: \.self) { quarter in
                    Button(action: { selectedQuarter = quarter }) {
                        Text("Q\(quarter)")
                            .fontWeight(selectedQuarter == quarter ? .bold : .regular)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(selectedQuarter == quarter ? Color.accentColor : Color.clear)
                            .foregroundColor(selectedQuarter == quarter ? .white : .primary)
                            .cornerRadius(8)
                    }
                }
            }
            
            // Calendar grid placeholder
            Text("Calendar grid for Q\(selectedQuarter) \(selectedYear)")
                .frame(maxWidth: .infinity)
                .frame(height: 300)
                .background(Color.secondary.opacity(0.2))
                .cornerRadius(12)
            
            // Streak information
            VStack(spacing: 16) {
                HStack(spacing: 40) {
                    VStack {
                        Text("\(habit.currentStreak)")
                            .font(.title)
                            .fontWeight(.bold)
                        Text("Current Streak")
                            .font(.caption)
                    }
                    
                    VStack {
                        Text("\(habit.longestStreak)")
                            .font(.title)
                            .fontWeight(.bold)
                        Text("Longest Streak")
                            .font(.caption)
                    }
                }
                .padding()
                .background(Color.secondary.opacity(0.1))
                .cornerRadius(12)
            }
            
            Spacer()
        }
        .padding()
        .navigationTitle(habit.name)
    }
}

// End of file. No additional code.
