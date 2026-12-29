@testable import HabitPlus
import SwiftUI
import Testing

@Suite("Color Extension Tests")
struct ColorExtensionTests {
    @Test("Converts 6-digit hex strings to Color and back", arguments: [
        ("#FF0000", "#FF0000"),
        ("00FF00", "#00FF00"),
        ("0000FF", "#0000FF")
    ])
    func standardHexConversion(input: String, expected: String) {
        #expect(Color(hex: input).toHex() == expected)
    }

    @Test("Converts 3-digit hex strings to 6-digit hex")
    func shortHexConversion() {
        #expect(Color(hex: "#F00").toHex() == "#FF0000")
        #expect(Color(hex: "0F0").toHex() == "#00FF00")
        #expect(Color(hex: "00F").toHex() == "#0000FF")
    }

    @Test("Rounds mid-step sRGB values instead of truncating")
    func toHexRoundsComponents() {
        // 128.0 / 255.0 -> 0x80; 0.5 * 255.0 = 127.5 -> rounds to 128 (0x80), truncates to 127 (0x7F).
        let midGray = Color(.sRGB, red: 0.5, green: 0.5, blue: 0.5)
        #expect(midGray.toHex() == "#808080")
    }

    @Test("Invalid and empty hex fall back to black")
    func invalidHexHandling() {
        #expect(Color(hex: "invalid").toHex() == "#000000")
        #expect(Color(hex: "").toHex() == "#000000")
    }

    @Test("Random colors produce valid hex strings")
    func randomColors() {
        #expect(Color.random().toHex() != nil)
        #expect(Color.random(withAlpha: 0.5).toHex() != nil)
    }

    @Test("isDark classifies dark and light colors")
    func isDarkClassification() {
        #expect(Color(.sRGB, red: 0, green: 0, blue: 0).isDark)
        #expect(Color(hex: "#000080").isDark)
        #expect(Color(hex: "#800000").isDark)
        #expect(!Color(.sRGB, red: 1, green: 1, blue: 1).isDark)
        #expect(!Color(hex: "#FFB6C1").isDark)
        #expect(!Color(hex: "#90EE90").isDark)
    }
}
