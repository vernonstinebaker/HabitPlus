import XCTest
@testable import HabitPlus

@MainActor
final class ExportManagerTests: XCTestCase {
    
    // MARK: - JSON Export Tests
    
    func testExportToJSONCreatesFile() throws {
        // Given - Create test habits
        let habits = [
            Habit(name: "Test Habit 1", desc: "Description 1", color: .blue, type: .oncePerDay, targetPerDay: 1, allowsNote: false, creationDate: Date()),
            Habit(name: "Test Habit 2", desc: "Description 2", color: .green, type: .oncePerDay, targetPerDay: 1, allowsNote: true, creationDate: Date())
        ]
        
        // When - Export to JSON
        let url = try ExportManager.shared.exportHabits(habits, format: .json)
        
        // Then - File should exist
        XCTAssertTrue(FileManager.default.fileExists(atPath: url.path))
        XCTAssertTrue(url.pathExtension == "json")
        
        // Cleanup
        try? FileManager.default.removeItem(at: url)
    }
    
    func testExportToJSONContainsHabitData() throws {
        // Given
        let habit = Habit(name: "Export Test", desc: "Test Description", color: .red, type: .oncePerDay, targetPerDay: 1, allowsNote: false, creationDate: Date())
        
        // When
        let url = try ExportManager.shared.exportHabits([habit], format: .json)
        let data = try Data(contentsOf: url)
        let json = try JSONSerialization.jsonObject(with: data) as? [String: Any]
        
        // Then
        XCTAssertNotNil(json)
        XCTAssertEqual(json?["appVersion"] as? String, "1.0")
        XCTAssertNotNil(json?["exportDate"])
        
        let habits = json?["habits"] as? [[String: Any]]
        XCTAssertEqual(habits?.count, 1)
        XCTAssertEqual(habits?.first?["name"] as? String, "Export Test")
        
        // Cleanup
        try? FileManager.default.removeItem(at: url)
    }
    
    // MARK: - CSV Export Tests
    
    func testExportToCSVCreatesFile() throws {
        // Given
        let habits = [
            Habit(name: "CSV Test", desc: "Test", color: .blue, type: .oncePerDay, targetPerDay: 1, allowsNote: false, creationDate: Date())
        ]
        
        // When
        let url = try ExportManager.shared.exportHabits(habits, format: .csv)
        
        // Then
        XCTAssertTrue(FileManager.default.fileExists(atPath: url.path))
        XCTAssertTrue(url.pathExtension == "csv")
        
        // Cleanup
        try? FileManager.default.removeItem(at: url)
    }
    
    func testExportToCSVContainsHeaders() throws {
        // Given
        let habits: [Habit] = []
        
        // When
        let url = try ExportManager.shared.exportHabits(habits, format: .csv)
        let content = try String(contentsOf: url)
        
        // Then
        XCTAssertTrue(content.contains("Habit Name,Description,Color"))
        
        // Cleanup
        try? FileManager.default.removeItem(at: url)
    }
    
    func testExportToCSVEscapesSpecialCharacters() throws {
        // Given - Habit with comma in name
        let habit = Habit(name: "Test, With Comma", desc: "Test", color: .blue, type: .oncePerDay, targetPerDay: 1, allowsNote: false, creationDate: Date())
        
        // When
        let url = try ExportManager.shared.exportHabits([habit], format: .csv)
        let content = try String(contentsOf: url)
        
        // Then - Should be quoted
        XCTAssertTrue(content.contains("\"Test, With Comma\""))
        
        // Cleanup
        try? FileManager.default.removeItem(at: url)
    }
    
    // MARK: - File Naming Tests
    
    func testExportFileNameContainsDate() throws {
        // Given
        let habits: [Habit] = []
        
        // When
        let url = try ExportManager.shared.exportHabits(habits, format: .json)
        
        // Then
        let filename = url.lastPathComponent
        XCTAssertTrue(filename.hasPrefix("HabitPlus_"))
        XCTAssertTrue(filename.hasSuffix(".json"))
        
        // Cleanup
        try? FileManager.default.removeItem(at: url)
    }
    
    // MARK: - Export Format Tests
    
    func testJSONExportFormat() {
        let format = ExportManager.ExportFormat.json
        XCTAssertEqual(format.fileExtension, "json")
    }
    
    func testCSVExportFormat() {
        let format = ExportManager.ExportFormat.csv
        XCTAssertEqual(format.fileExtension, "csv")
    }
}
