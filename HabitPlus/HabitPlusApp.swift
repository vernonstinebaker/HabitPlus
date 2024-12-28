// Your imports remain the same
import SwiftUI
import SwiftData

@main
struct HabitPlusApp: App {
    // MARK: - Properties remain the same
    let container: ModelContainer
    
    // MARK: - Initialization remains the same
    init() {
        // Configure schema
        let schema = Schema([Habit.self])
        
        // Use in-memory storage for UI tests
        let isUITesting = ProcessInfo.processInfo.arguments.contains("UITesting")
        let configuration = ModelConfiguration(isStoredInMemoryOnly: isUITesting)
        
        // Initialize container
        do {
            container = try ModelContainer(for: schema, configurations: configuration)
        } catch {
            fatalError("Could not initialize ModelContainer: \(error.localizedDescription)")
        }
    }
    
    // MARK: - Body
    var body: some Scene {
        WindowGroup {
            ContentView()
                .modelContainer(container)
        }
    }
}

// MARK: - Preview Helper remains the same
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
