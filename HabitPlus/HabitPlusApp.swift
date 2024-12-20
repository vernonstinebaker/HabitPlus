// HabitPlusApp.swift

import SwiftUI
import SwiftData

@main
struct HabitPlusApp: App {
    let container: ModelContainer
    
    init() {
        do {
            // Better schema configuration with migrations support
            let schema = Schema([
                Habit.self,
                HabitCompletion.self
            ])
            let modelConfiguration = ModelConfiguration(
                schema: schema,
                isStoredInMemoryOnly: false,
                cloudKitDatabase: .automatic // Enable CloudKit sync
            )
            container = try ModelContainer(
                for: schema,
                configurations: [modelConfiguration]
            )
        } catch {
            fatalError("Could not initialize ModelContainer: \(error)")
        }
    }
    
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(container)
    }
}
