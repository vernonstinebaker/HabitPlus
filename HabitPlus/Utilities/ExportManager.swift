import Foundation

/// Manages data export for HabitPlus
@MainActor
final class ExportManager {
    static let shared = ExportManager()
    
    private init() {}
    
    enum ExportFormat {
        case json
        case csv
        
        var fileExtension: String {
            switch self {
            case .json: return "json"
            case .csv: return "csv"
            }
        }
    }
    
    func exportHabits(_ habits: [Habit], format: ExportFormat) throws -> URL {
        switch format {
        case .json:
            return try exportToJSON(habits)
        case .csv:
            return try exportToCSV(habits)
        }
    }
    
    private func exportToJSON(_ habits: [Habit]) throws -> URL {
        let exportData = HabitExportData(
            exportDate: ISO8601DateFormatter().string(from: Date()),
            appVersion: "1.0",
            habits: habits.map { HabitExport(habit: $0) }
        )
        
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        encoder.dateEncodingStrategy = .iso8601
        
        let data = try encoder.encode(exportData)
        
        let filename = "HabitPlus_\(dateString()).json"
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(filename)
        try data.write(to: url)
        
        return url
    }
    
    private func exportToCSV(_ habits: [Habit]) throws -> URL {
        var csv = "Habit Name,Description,Color,Type,Target Per Day,Allows Note,Created Date,Archived,Current Streak,Longest Streak,Total Completions\n"
        
        for habit in habits {
            let (type, target) = typeInfo(for: habit.type)
            let archived = habit.isArchived ? "Yes" : "No"
            let totalCompletions = habit.completion.count
            
            let row = [
                escapeCSV(habit.name),
                escapeCSV(habit.desc),
                habit.color,
                type,
                String(target),
                habit.allowsNote ? "Yes" : "No",
                ISO8601DateFormatter().string(from: habit.creationDate),
                archived,
                String(habit.currentStreak),
                String(habit.longestStreak),
                String(totalCompletions)
            ].joined(separator: ",")
            
            csv += row + "\n"
        }
        
        let filename = "HabitPlus_\(dateString()).csv"
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(filename)
        
        guard let data = csv.data(using: .utf8) else {
            throw ExportError.encodingFailed
        }
        
        try data.write(to: url)
        return url
    }
    
    private func typeInfo(for type: HabitType) -> (type: String, target: Int) {
        switch type {
        case .oncePerDay:
            return ("Once", 1)
        case .multipleTimesPerDay(let count):
            return ("Multiple", count)
        }
    }
    
    private func escapeCSV(_ value: String) -> String {
        if value.contains(",") || value.contains("\"") || value.contains("\n") {
            return "\"\(value.replacingOccurrences(of: "\"", with: "\"\""))\""
        }
        return value
    }
    
    private func dateString() -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter.string(from: Date())
    }
}

struct HabitExportData: Codable {
    let exportDate: String
    let appVersion: String
    let habits: [HabitExport]
}

struct HabitExport: Codable {
    let id: String
    let name: String
    let description: String
    let color: String
    let type: String
    let targetPerDay: Int
    let allowsNote: Bool
    let selectedDays: [String]
    let isArchived: Bool
    let creationDate: String
    let currentStreak: Int
    let longestStreak: Int
    let completions: [HabitEntryExport]
    
    init(habit: Habit) {
        self.id = "\(habit.id)"
        self.name = habit.name
        self.description = habit.desc
        self.color = habit.color
        
        switch habit.type {
        case .oncePerDay:
            self.type = "once"
            self.targetPerDay = 1
        case .multipleTimesPerDay(let count):
            self.type = "multiple"
            self.targetPerDay = count
        }
        
        self.allowsNote = habit.allowsNote
        self.selectedDays = habit.selectedDays.selectedDays.map { $0.displayName }
        self.isArchived = habit.isArchived
        self.creationDate = ISO8601DateFormatter().string(from: habit.creationDate)
        self.currentStreak = habit.currentStreak
        self.longestStreak = habit.longestStreak
        self.completions = habit.completion.map { HabitEntryExport(entry: $0) }
    }
}

struct HabitEntryExport: Codable {
    let date: String
    let note: String?
    
    init(entry: HabitEntry) {
        self.date = ISO8601DateFormatter().string(from: entry.date)
        self.note = entry.note
    }
}

enum ExportError: Error {
    case encodingFailed
    case writeFailed
}
