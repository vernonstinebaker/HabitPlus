import SwiftUI

extension Color {
    // MARK: - Color to Hex Conversion
    func toHex() -> String? {
        // Use guard for early return and clearer error handling
        guard let components = UIColor(self).cgColor.components,
              components.count >= 3 else {
            return nil
        }
        
        let r = UInt8(components[0] * 255)
        let g = UInt8(components[1] * 255)
        let b = UInt8(components[2] * 255)
        
        return String(format: "#%02X%02X%02X", r, g, b)
    }
    
    // MARK: - Hex to Color Conversion
    init(hex: String) {
        // Clean hex string by removing non-alphanumeric characters
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        
        // Create color components with appropriate type
        var rgb: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&rgb)
        
        // Use precise type conversion with direct component calculation
        var (r, g, b, a): (CGFloat, CGFloat, CGFloat, CGFloat)
        
        switch hex.count {
        case 3:  // RGB (12-bit)
            r = CGFloat((rgb >> 8) & 0xF) / 15
            g = CGFloat((rgb >> 4) & 0xF) / 15
            b = CGFloat(rgb & 0xF) / 15
            a = 1.0
            
        case 6:  // RGB (24-bit)
            r = CGFloat((rgb >> 16) & 0xFF) / 255
            g = CGFloat((rgb >> 8) & 0xFF) / 255
            b = CGFloat(rgb & 0xFF) / 255
            a = 1.0
            
        default:  // Invalid format, default to black
            (r, g, b, a) = (0, 0, 0, 1)
        }
        
        self.init(.sRGB, red: r, green: g, blue: b, opacity: a)
    }
    
    // MARK: - Convenience Methods
    static func random(withAlpha alpha: CGFloat = 1.0) -> Color {
        Color(
            red: .random(in: 0...1),
            green: .random(in: 0...1),
            blue: .random(in: 0...1),
            opacity: alpha
        )
    }
    
    var isDark: Bool {
        guard let components = UIColor(self).cgColor.components,
              components.count >= 3 else {
            return false
        }
        
        // Calculate perceived brightness using standard coefficients
        let brightness = (
            components[0] * 0.299 +
            components[1] * 0.587 +
            components[2] * 0.114
        )
        
        return brightness < 0.5
    }
}

#if DEBUG
struct ColorExtension_Previews: PreviewProvider {
    static var previews: some View {
        VStack(spacing: 20) {
            Group {
                // Test hex color conversion
                Color(hex: "#FF0000")
                Color(hex: "F00")
                Color(hex: "000000")
                
                // Test random colors
                Color.random()
                Color.random(withAlpha: 0.5)
                
                // Test isDark property
                Color.white.overlay(Text(Color.white.isDark ? "Dark" : "Light"))
                Color.black.overlay(Text(Color.black.isDark ? "Dark" : "Light").foregroundStyle(.white))
            }
            .frame(width: 100, height: 44)
        }
        .padding()
    }
}
#endif
