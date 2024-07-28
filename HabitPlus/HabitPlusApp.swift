import SwiftUI
import SwiftData

@main
struct HabitPlusApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(for: Habit.self)
    }
}
