// ColorHexTests.swift
import Testing
import SwiftUI

@Suite("Color Hex Extension Tests")
struct ColorHexTests {
    @Test("Initializes with valid hex string")
    func validHex() async throws {
        let color = Color(hex: "#FF0000")
        // Since Color doesn't have direct RGB access, we can test via description or known values
        // For simplicity, assume it's red; more robust testing might use UI integration
        #expect(color.description == Color.red.description, "Should match red color")
    }
    
    @Test("Handles hex with prefix")
    func hexWithPrefix() async throws {
        let color = Color(hex: "#00FF00")
        #expect(color.description == Color.green.description, "Should match green color")
    }
    
    @Test("Handles invalid hex with fallback")
    func invalidHex() async throws {
        let color = Color(hex: "INVALID")
        #expect(color.description == Color.gray.description, "Should fallback to gray")
    }
    
    @Test("Handles short hex")
    func shortHex() async throws {
        let color = Color(hex: "FFF") // Assuming it falls back
        #expect(color.description == Color.gray.description, "Should fallback on invalid length")
    }
    
    @Test("Handles uppercase and lowercase")
    func caseInsensitivity() async throws {
        let upper = Color(hex: "#ff0000")
        let lower = Color(hex: "#FF0000")
        #expect(upper.description == lower.description, "Should be case-insensitive")
    }
    
    @Test("Handles whitespace")
    func whitespaceTrimming() async throws {
        let color = Color(hex: "  #0000FF ")
        #expect(color.description == Color.blue.description, "Should trim whitespace")
    }
}
