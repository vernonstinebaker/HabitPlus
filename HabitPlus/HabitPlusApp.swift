import SwiftUI
import SwiftData

@main
struct HabitPlusApp: App {
    let container: ModelContainer
    @StateObject private var errorHandler = ErrorHandler()

    init() {
        let schema = Schema([Habit.self])
        let isUITesting = ProcessInfo.processInfo.arguments.contains("UITesting")
        let configuration = ModelConfiguration(isStoredInMemoryOnly: isUITesting)
        
        do {
            container = try ModelContainer(for: schema, configurations: configuration)
        } catch {
            fatalError("Failed to initialize ModelContainer: \(error.localizedDescription)")
        }
    }
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .modelContainer(container)
                .environmentObject(errorHandler)
                .alert("Error", isPresented: $errorHandler.isShowing) {
                    Button("OK") { errorHandler.isShowing = false }
                } message: {
                    Text(errorHandler.message ?? "An unknown error occurred")
                }
        }
    }
}

#if DEBUG
@MainActor
let previewContainer: ModelContainer = {
    let schema = Schema([Habit.self])
    let config = ModelConfiguration(isStoredInMemoryOnly: true)
    
    do {
        let container = try ModelContainer(for: schema, configurations: config)
        return container
    } catch {
        fatalError("Failed to create preview container: \(error.localizedDescription)")
    }
}()
#endif
