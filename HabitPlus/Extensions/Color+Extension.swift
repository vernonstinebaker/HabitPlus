import SwiftUI

extension Color {
    // MARK: - Color to Hex Conversion
    func toHex() -> String? {
        // Convert to CGColor first for reliable component access
        let uiColor = UIColor(self)
        var red: CGFloat = 0
        var green: CGFloat = 0
        var blue: CGFloat = 0
        var alpha: CGFloat = 0
        
        // Get RGB components directly
        guard uiColor.getRed(&red, green: &green, blue: &blue, alpha: &alpha) else {
            return nil
        }
        
        // Convert to hex format
        return String(format: "#%02X%02X%02X",
                     UInt8(red * 255),
                     UInt8(green * 255),
                     UInt8(blue * 255))
    }
    
    // MARK: - Hex to Color Conversion
    init(hex: String) {
        // Remove '#' if present and clean hex string
        var hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        
        // Handle short form hex (#RGB)
        if hex.count == 3 {
            let chars = Array(hex)
            hex = String(chars.flatMap { [$0, $0] })
        }
        
        var rgb: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&rgb)
        
        // Convert to color components
        let r = hex.count == 6 ? CGFloat((rgb >> 16) & 0xFF) / 255 : 0
        let g = hex.count == 6 ? CGFloat((rgb >> 8) & 0xFF) / 255 : 0
        let b = hex.count == 6 ? CGFloat(rgb & 0xFF) / 255 : 0
        
        self.init(.sRGB, red: r, green: g, blue: b, opacity: 1)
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
        let uiColor = UIColor(self)
        var red: CGFloat = 0
        var green: CGFloat = 0
        var blue: CGFloat = 0
        var alpha: CGFloat = 0
        
        uiColor.getRed(&red, green: &green, blue: &blue, alpha: &alpha)
        
        // Calculate perceived brightness using standard coefficients
        let brightness = (
            red * 0.299 +
            green * 0.587 +
            blue * 0.114
        )
        
        return brightness < 0.5
    }
}

// MARK: - App Background Gradient
// Matches the app icon gradient (green → teal) at a lighter, subtle opacity.

extension View {
    /// Applies the app's signature background gradient matching the icon colors.
    func appBackground() -> some View {
        self.background {
            AppBackgroundGradient()
                .ignoresSafeArea()
        }
    }
}

/// The app's signature background gradient view, derived from the app icon's
/// green-to-teal gradient but rendered at a lighter intensity.
struct AppBackgroundGradient: View {
    var body: some View {
        LinearGradient(
            colors: [
                Color(red: 0.56, green: 0.82, blue: 0.30).opacity(0.15),  // Light green (icon top-left)
                Color(red: 0.30, green: 0.75, blue: 0.55).opacity(0.12),  // Mid green-teal
                Color(red: 0.15, green: 0.65, blue: 0.60).opacity(0.15)   // Teal (icon bottom-right)
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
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
