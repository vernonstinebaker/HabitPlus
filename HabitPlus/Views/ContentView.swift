import SwiftData
import SwiftUI

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.scenePhase) private var scenePhase
    @State private var showingAddHabit = false
    @State private var showingExport = false
    @State private var selectedTab = 0

    var body: some View {
        TabView(selection: $selectedTab) {
            NavigationStack {
                HabitListView()
                    .navigationTitle("Habits")
                    .toolbar {
                        ToolbarItem(placement: .navigationBarLeading) {
                            Button {
                                showingExport = true
                            } label: {
                                Label("Export", systemImage: "square.and.arrow.up")
                            }
                            .accessibilityIdentifier("export_button")
                        }

                        ToolbarItem(placement: .primaryAction) {
                            Button {
                                showingAddHabit = true
                            } label: {
                                Label("Add Habit", systemImage: "plus")
                            }
                            .accessibilityIdentifier("add_habit_button")
                        }
                    }
            }
            .tabItem {
                Label("Habits", systemImage: "list.bullet")
            }
            .tag(0)

            NavigationStack {
                CalendarView()
            }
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
                // Refresh data when app becomes active
            }
        }
    }
}

#Preview {
    ContentView()
        .modelContainer(for: Habit.self, inMemory: true)
}
