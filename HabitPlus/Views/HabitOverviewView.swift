import SwiftUI

struct HabitOverviewView: View {
    @StateObject private var viewModel: HabitOverviewViewModel
    
    init(habit: Habit) {
        _viewModel = StateObject(wrappedValue: DependencyContainer.shared.makeHabitOverviewViewModel(habit: habit))
    }
    
    var body: some View {
        ScrollView {
            VStack(spacing: 8) {
                // Year selector
                HStack {
                    Button(action: { viewModel.navigateYear(forward: false) }) {
                        Image(systemName: "chevron.left")
                    }
                    
                    Text(String(viewModel.selectedYear))
                        .font(.title2)
                        .fontWeight(.bold)
                    
                    Button(action: { viewModel.navigateYear(forward: true) }) {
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
                                MonthGridView(habit: viewModel.habit, year: viewModel.selectedYear, month: month)
                                    .frame(height: 130)
                            }
                        }
                    }
                }
                .padding(.horizontal, 2)
                
                // Overall streak information
                VStack(spacing: 12) {
                    let streakInfo = viewModel.getStreakInfo()
                    HStack(spacing: 40) {
                        VStack(spacing: 4) {
                            Text("\(streakInfo.currentStreak)")
                                .font(.title)
                                .fontWeight(.bold)
                            Text("Current Streak")
                                .font(.caption)
                        }
                        
                        VStack(spacing: 4) {
                            Text("\(streakInfo.longestStreak)")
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
        .navigationTitle(viewModel.habit.name)
    }
}
