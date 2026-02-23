import Foundation
import SwiftData

actor DataSyncActor {
    private let modelContainer: ModelContainer
    
    init(modelContainer: ModelContainer) {
        self.modelContainer = modelContainer
    }
    
    func syncHabitsToCloud() async throws {
        // Hypothetical sync logic: Fetch local habits and sync to a remote service
        let context = ModelContext(modelContainer)
        let descriptor = FetchDescriptor<Habit>()
        let habits = try context.fetch(descriptor)
        
        // Simulate async network call (replace with real URLSession or CloudKit)
        try await Task.sleep(for: .seconds(1)) // Placeholder for network delay
        
        // Example: Update local data after sync (e.g., mark as synced)
        for habit in habits {
            // Add sync metadata if needed (assumes Habit has a syncedDate property)
            // habit.syncedDate = Date()
        }
        try context.save()
        
        print("Sync completed successfully")
    }
    
    func handleSyncError(_ error: Error) {
        // Log or handle errors non-concurrently
        print("Sync error: \(error.localizedDescription)")
    }
}

// Usage example (e.g., in a view model):
// let syncActor = DataSyncActor(modelContainer: container)
// Task { try await syncActor.syncHabitsToCloud() }
