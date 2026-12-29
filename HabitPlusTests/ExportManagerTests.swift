import Foundation
@testable import HabitPlus
import Testing

@Suite("ExportManager Tests")
@MainActor
struct ExportManagerTests {
    @Test("JSON export writes file stamped with current bundle version")
    func exportJSONUsesBundleVersion() throws {
        let habit = Habit(
            name: "Export Test",
            desc: "Test Description",
            color: .red,
            type: .oncePerDay,
            targetPerDay: 1,
            allowsNote: false,
            creationDate: Date()
        )
        let url = try ExportManager.shared.exportHabits([habit], format: .json)
        defer { try? FileManager.default.removeItem(at: url) }

        #expect(FileManager.default.fileExists(atPath: url.path))
        #expect(url.pathExtension == "json")

        let data = try Data(contentsOf: url)
        let decoded = try JSONDecoder().decode(HabitExportData.self, from: data)
        #expect(decoded.appVersion == AppVersion.current().shortVersion)
        #expect(decoded.appVersion != "1.0")
        #expect(decoded.habits.count == 1)
        #expect(decoded.habits.first?.name == "Export Test")
    }

    @Test("CSV export writes headers and escapes commas, quotes, and newlines")
    func exportCSVEscapesSpecialCharacters() throws {
        let habit = Habit(
            name: "Test, \"Quoted\" Name",
            desc: "Line 1\nLine 2",
            color: .blue,
            type: .oncePerDay,
            targetPerDay: 1,
            allowsNote: false,
            creationDate: Date()
        )
        let url = try ExportManager.shared.exportHabits([habit], format: .csv)
        defer { try? FileManager.default.removeItem(at: url) }

        let content = try String(contentsOf: url, encoding: .utf8)
        #expect(content.contains("Habit Name,Description,Color"))
        #expect(content.contains("\"Test, \"\"Quoted\"\" Name\""))
        #expect(content.contains("\"Line 1\nLine 2\""))
    }

    @Test("Export filenames carry date prefix and format extension")
    func filenameAndExtensions() throws {
        let url = try ExportManager.shared.exportHabits([], format: .json)
        defer { try? FileManager.default.removeItem(at: url) }

        #expect(url.lastPathComponent.hasPrefix("HabitPlus_"))
        #expect(url.lastPathComponent.hasSuffix(".json"))
        #expect(ExportManager.ExportFormat.json.fileExtension == "json")
        #expect(ExportManager.ExportFormat.csv.fileExtension == "csv")
    }
}
