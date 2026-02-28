import Foundation
import SwiftData

@Model
final class HabitEntry {
    var date: Date
    var note: String?
    
    init(date: Date, note: String? = nil) {
        self.date = date
        self.note = note
    }
}