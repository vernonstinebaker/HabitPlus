import SwiftUI
import SwiftData

@main
struct HabitPlusApp: App {
    let container: ModelContainer
    
    init() {
        // Create schema and configuration
        let schema = Schema([Habit.self])
        let modelConfiguration = ModelConfiguration(isStoredInMemoryOnly: false)
        
        // Initialize container
        do {
            container = try ModelContainer(for: schema, configurations: modelConfiguration)
        } catch {
            fatalError("Could not initialize ModelContainer: \(error.localizedDescription)")
        }
    }
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .modelContainer(container)
        }
    }
}

#if DEBUG
@MainActor
let previewContainer: ModelContainer = {
    let schema = Schema([Habit.self])
    let config = ModelConfiguration(isStoredInMemoryOnly: true)
    
    do {
        return try ModelContainer(for: schema, configurations: config)
    } catch {
        fatalError("Failed to create preview container: \(error.localizedDescription)")
    }
}()
#endif
