import XCTest
import SwiftUI
@testable import HabitPlus

final class ColorExtensionTests: XCTestCase {
    // MARK: - Hex String to Color Tests
    func testStandardHexConversion() {
        // Test 6-digit hex codes
        let redColor = Color(hex: "#FF0000")
        let greenColor = Color(hex: "00FF00")
        let blueColor = Color(hex: "0000FF")
        
        // Convert back to hex to verify
        XCTAssertEqual(redColor.toHex(), "#FF0000")
        XCTAssertEqual(greenColor.toHex(), "#00FF00")
        XCTAssertEqual(blueColor.toHex(), "#0000FF")
    }
    
    func testShortHexConversion() {
        // Test 3-digit hex codes
        let redColor = Color(hex: "#F00")
        let greenColor = Color(hex: "0F0")
        let blueColor = Color(hex: "00F")
        
        // Convert back to hex to verify
        XCTAssertEqual(redColor.toHex(), "#FF0000")
        XCTAssertEqual(greenColor.toHex(), "#00FF00")
        XCTAssertEqual(blueColor.toHex(), "#0000FF")
    }
    
    func testInvalidHexHandling() {
        // Test invalid hex codes default to black
        let invalidColor = Color(hex: "invalid")
        XCTAssertEqual(invalidColor.toHex(), "#000000")
        
        let emptyColor = Color(hex: "")
        XCTAssertEqual(emptyColor.toHex(), "#000000")
    }
    
    // MARK: - Color to Hex String Tests
    func testColorToHexConversion() {
        // Test standard colors
        XCTAssertEqual(Color.red.toHex(), "#FF0000")
        XCTAssertEqual(Color.green.toHex(), "#00FF00")
        XCTAssertEqual(Color.blue.toHex(), "#0000FF")
        XCTAssertEqual(Color.black.toHex(), "#000000")
        XCTAssertEqual(Color.white.toHex(), "#FFFFFF")
    }
    
    // MARK: - Random Color Tests
    func testRandomColorGeneration() {
        // Test random color with default alpha
        let randomColor1 = Color.random()
        XCTAssertNotNil(randomColor1.toHex())
        
        // Test random color with custom alpha
        let randomColor2 = Color.random(withAlpha: 0.5)
        XCTAssertNotNil(randomColor2.toHex())
        
        // Test that random colors are different
        let randomColor3 = Color.random()
        let randomColor4 = Color.random()
        XCTAssertNotEqual(randomColor3.toHex(), randomColor4.toHex())
    }
    
    // MARK: - Dark Color Tests
    func testIsDarkProperty() {
        // Test known dark colors
        XCTAssertTrue(Color.black.isDark)
        XCTAssertTrue(Color(hex: "#000080").isDark)  // Navy blue
        XCTAssertTrue(Color(hex: "#800000").isDark)  // Maroon
        
        // Test known light colors
        XCTAssertFalse(Color.white.isDark)
        XCTAssertFalse(Color(hex: "#FFB6C1").isDark)  // Light pink
        XCTAssertFalse(Color(hex: "#90EE90").isDark)  // Light green
    }
}
