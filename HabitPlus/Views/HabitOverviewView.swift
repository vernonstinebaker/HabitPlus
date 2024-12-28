import SwiftUI

struct HabitOverviewView: View {
    // MARK: - Properties
    let habit: Habit
    @State private var selectedYear: Int
    
    // MARK: - Initialization
    init(habit: Habit) {
        self.habit = habit
        let calendar = Calendar.current
        let currentYear = calendar.component(.year, from: Date())
        _selectedYear = State(initialValue: currentYear)
    }
    
    // MARK: - Body
    var body: some View {
        ScrollView {
            VStack(spacing: 8) {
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
                .padding(.top, 8)
                
                // Monthly grid for entire year, arranged by quarters
                VStack(spacing: 4) {
                    ForEach(0..<4) { quarterIndex in
                        HStack(spacing: 6) {
                            ForEach(1...3, id: \.self) { monthOffset in
                                let month = quarterIndex * 3 + monthOffset
                                MonthGridView(habit: habit, year: selectedYear, month: month)
                                    .frame(height: 130)
                            }
                        }
                    }
                }
                .padding(.horizontal, 2)
                
                // Overall streak information
                VStack(spacing: 12) {
                    HStack(spacing: 40) {
                        VStack(spacing: 4) {
                            Text("\(habit.currentStreak)")
                                .font(.title)
                                .fontWeight(.bold)
                            Text("Current Streak")
                                .font(.caption)
                        }
                        
                        VStack(spacing: 4) {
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
                .padding(.bottom, 8)
            }
            .padding(2)
        }
        .navigationTitle(habit.name)
    }
}

// End of file. No additional code.
