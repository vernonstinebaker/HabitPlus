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
            print("Failed to initialize ModelContainer: \(error.localizedDescription)")
            container = try! ModelContainer(for: schema, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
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
        return try ModelContainer(for: schema, configurations: config)
    } catch {
        print("Failed to create preview container: \(error.localizedDescription)")
        return try! ModelContainer(for: schema, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
    }
}()
#endif
