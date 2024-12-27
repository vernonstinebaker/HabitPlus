import SwiftUI

struct HabitOverviewView: View {
    let habit: Habit
    @State private var selectedYear: Int
    
    init(habit: Habit) {
        self.habit = habit
        let calendar = Calendar.current
        let currentYear = calendar.component(.year, from: Date())
        _selectedYear = State(initialValue: currentYear)
    }
    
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
                
                // Quarter spacing remains at 4, month spacing increased to 6
                VStack(spacing: 4) {  // Quarter spacing unchanged
                    ForEach(0..<4) { quarterIndex in
                        HStack(spacing: 6) {  // Increased spacing between months
                            ForEach(1...3, id: \.self) { monthOffset in
                                let month = quarterIndex * 3 + monthOffset
                                MonthGridView(habit: habit, year: selectedYear, month: month)
                                    .frame(height: 130)
                            }
                        }
                    }
                }
                .padding(.horizontal, 2)
                
                // Streak information
                VStack(spacing: 12) {
                    HStack(spacing: 40) {
                        VStack(spacing: 4) {
                            Text("\(habit.calculateCurrentStreak())")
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

// Extension remains unchanged
extension Habit {
    func calculateCurrentStreak() -> Int {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        
        let completedDates = completions
            .filter { $0.count >= targetPerDay }
            .map { calendar.startOfDay(for: $0.date) }
            .sorted(by: >)
        
        guard !completedDates.isEmpty else { return 0 }
        
        let lastCompletedDate = completedDates[0]
        let daysSinceLastCompletion = calendar.dateComponents([.day], from: lastCompletedDate, to: today).day ?? 0
        
        if daysSinceLastCompletion > 1 { return 0 }
        
        var streak = 1
        var previousDate = calendar.date(byAdding: .day, value: -1, to: lastCompletedDate)!
        
        for date in completedDates.dropFirst() {
            if calendar.isDate(date, inSameDayAs: previousDate) {
                streak += 1
                previousDate = calendar.date(byAdding: .day, value: -1, to: date)!
            } else {
                break
            }
        }
        
        return streak
    }
}
