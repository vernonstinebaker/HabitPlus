// Your imports
import Foundation
import SwiftData

// Your model
@Model
final class HabitEntry {
    var date: Date
    var completed: Bool
    
    init(date: Date, completed: Bool) {
        self.date = date
        self.completed = completed
    }
}

// End of file. No additional code.
