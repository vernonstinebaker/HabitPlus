import SwiftUI
import SwiftData

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.scenePhase) private var scenePhase
    @State private var showingAddHabit = false
    @State private var showingExport = false
    @State private var selectedTab = 0
    @State private var date = Date()

    var body: some View {
        TabView(selection: $selectedTab) {
            NavigationStack {
                HabitListView(date: date)
                    .navigationTitle("Habits")
                    .toolbar {
                        ToolbarItem(placement: .navigationBarLeading) {
                            Button(action: { showingExport = true }) {
                                Label("Export", systemImage: "square.and.arrow.up")
                            }
                            .accessibilityIdentifier("export_button")
                        }
                        
                        ToolbarItem(placement: .primaryAction) {
                            Button(action: { showingAddHabit = true }) {
                                Label("Add Habit", systemImage: "plus")
                            }
                            .accessibilityIdentifier("add_habit_button")
                        }
                    }
            }
            .appBackground()
            .tabItem {
                Label("Habits", systemImage: "list.bullet")
            }
            .tag(0)

            NavigationStack {
                CalendarView()
            }
            .appBackground()
            .tabItem {
                Label("Calendar", systemImage: "calendar")
            }
            .tag(1)
        }
        .sheet(isPresented: $showingAddHabit) {
            HabitFormView()
        }
        .sheet(isPresented: $showingExport) {
            ExportView()
        }
        .onChange(of: scenePhase) { _, newPhase in
            if newPhase == .active {
                date = Date()
            }
        }
    }
}

#Preview {
    ContentView()
        .modelContainer(for: Habit.self, inMemory: true)
}
