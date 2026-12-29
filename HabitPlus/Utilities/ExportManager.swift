import Foundation

/// Manages JSON and CSV data export for HabitPlus.
@MainActor
final class ExportManager {
    static let shared = ExportManager()

    private init() {}

    enum ExportFormat {
        case json
        case csv

        var fileExtension: String {
            switch self {
            case .json: "json"
            case .csv: "csv"
            }
        }
    }

    func exportHabits(
        _ habits: [Habit],
        format: ExportFormat,
        appVersion: AppVersion = .current()
    ) throws -> URL {
        switch format {
        case .json:
            try exportToJSON(habits, appVersion: appVersion)
        case .csv:
            try exportToCSV(habits)
        }
    }

    private func exportToJSON(_ habits: [Habit], appVersion: AppVersion) throws -> URL {
        let isoFormatter = ISO8601DateFormatter()
        let exportData = HabitExportData(
            exportDate: isoFormatter.string(from: Date()),
            appVersion: appVersion.shortVersion,
            habits: habits.map { HabitExport(habit: $0, isoFormatter: isoFormatter) }
        )

        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]

        let data = try encoder.encode(exportData)
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("HabitPlus_\(dateString()).json")
        try data.write(to: url)
        return url
    }

    private func exportToCSV(_ habits: [Habit]) throws -> URL {
        let isoFormatter = ISO8601DateFormatter()
        var csv = "Habit Name,Description,Color,Type,Target Per Day,"
            + "Allows Note,Created Date,Archived,"
            + "Current Streak,Longest Streak,Total Completions\n"

        for habit in habits {
            let (type, target) = typeInfo(for: habit.type)
            let row = [
                escapeCSV(habit.name),
                escapeCSV(habit.desc),
                habit.color,
                type,
                String(target),
                habit.allowsNote ? "Yes" : "No",
                isoFormatter.string(from: habit.creationDate),
                habit.isArchived ? "Yes" : "No",
                String(habit.currentStreak),
                String(habit.longestStreak),
                String(habit.completion.count)
            ].joined(separator: ",")

            csv += row + "\n"
        }

        guard let data = csv.data(using: .utf8) else {
            throw ExportError.encodingFailed
        }

        let url = FileManager.default.temporaryDirectory.appendingPathComponent("HabitPlus_\(dateString()).csv")
        try data.write(to: url)
        return url
    }

    private func typeInfo(for type: HabitType) -> (type: String, target: Int) {
        switch type {
        case .oncePerDay:
            ("Once", 1)
        case let .multipleTimesPerDay(count):
            ("Multiple", count)
        }
    }

    private func escapeCSV(_ value: String) -> String {
        if value.contains(",") || value.contains("\"") || value.contains("\n") || value.contains("\r") {
            return "\"\(value.replacingOccurrences(of: "\"", with: "\"\""))\""
        }
        return value
    }

    private func dateString() -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        formatter.locale = Locale(identifier: "en_US_POSIX")
        return formatter.string(from: Date())
    }
}

struct HabitExportData: Codable, Sendable {
    let exportDate: String
    let appVersion: String
    let habits: [HabitExport]
}

struct HabitExport: Codable, Sendable {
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

    @MainActor
    init(habit: Habit, isoFormatter: ISO8601DateFormatter = ISO8601DateFormatter()) {
        id = "\(habit.id)"
        name = habit.name
        description = habit.desc
        color = habit.color

        switch habit.type {
        case .oncePerDay:
            type = "once"
            targetPerDay = 1
        case let .multipleTimesPerDay(count):
            type = "multiple"
            targetPerDay = count
        }

        allowsNote = habit.allowsNote
        selectedDays = habit.selectedDays.selectedDays.map(\.displayName)
        isArchived = habit.isArchived
        creationDate = isoFormatter.string(from: habit.creationDate)
        currentStreak = habit.currentStreak
        longestStreak = habit.longestStreak
        completions = habit.completion.map { HabitEntryExport(entry: $0, isoFormatter: isoFormatter) }
    }
}

struct HabitEntryExport: Codable, Sendable {
    let date: String
    let note: String?

    @MainActor
    init(entry: HabitEntry, isoFormatter: ISO8601DateFormatter = ISO8601DateFormatter()) {
        date = isoFormatter.string(from: entry.date)
        note = entry.note
    }
}

enum ExportError: Error {
    case encodingFailed
    case writeFailed
}
