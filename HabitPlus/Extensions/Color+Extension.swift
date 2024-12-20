import SwiftUI

extension Color {
    // MARK: - Color to Hex Conversion
    func toHex() -> String? {
            guard let uiColor = UIColor(self).cgColor.components else {
                return nil
            }
            let r = Int(uiColor[0] * 255)
            let g = Int(uiColor[1] * 255)
            let b = Int(uiColor[2] * 255)
            return String(format: "#%02X%02X%02X", r, g, b)
        }
    
    // MARK: - Hex to Color Conversion
    init(hex: String) {
        // Clean hex string and prepare for conversion
        let hex = hex.trimmingCharacters(in: .alphanumerics.inverted)
        var int = UInt64()
        Scanner(string: hex).scanHexInt64(&int)
        
        // Initialize color components
        let a, r, g, b: UInt64
        
        // Handle different hex formats
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 0, 0) // Default to black for invalid formats
        }
        
        // Create color with normalized component values
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
    
    // MARK: - Convenience Methods
    static func random(withAlpha alpha: Double = 1.0) -> Color {
        Color(
            red: Double.random(in: 0...1),
            green: Double.random(in: 0...1),
            blue: Double.random(in: 0...1),
            opacity: alpha
        )
    }
    
    var isDark: Bool {
        guard let components = UIColor(self).cgColor.components,
              components.count >= 3 else {
            return false
        }
        
        let brightness = ((components[0] * 299) +
                        (components[1] * 587) +
                        (components[2] * 114)) / 1000
        
        return brightness < 0.5
    }
}
