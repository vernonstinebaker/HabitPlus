// Your imports
import Foundation
import SwiftData

// Your model
@Model
final class HabitEntry {
    var date: Date
    var completed: Bool
    var note: String?
    
    init(date: Date, completed: Bool, note: String? = nil) {
        self.date = date
        self.completed = completed
        self.note = note
    }
}

// End of file. No additional code.