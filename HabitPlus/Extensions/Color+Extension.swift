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
            red: .random(in: 0 ... 1),
            green: .random(in: 0 ... 1),
            blue: .random(in: 0 ... 1),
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

// Vibrant gradient matching the app icon (spring green → jade → teal).

extension View {
    /// Applies the app's signature background gradient matching the icon colors.
    func appBackground() -> some View {
        background {
            AppBackgroundGradient()
                .ignoresSafeArea()
        }
    }

    /// Applies the gradient as a Form/sheet background, hiding the default Form chrome.
    func appFormBackground() -> some View {
        scrollContentBackground(.hidden)
            .appBackground()
    }

    /// Applies a translucent glass card style using iOS 26 Liquid Glass when available,
    /// falling back to ultraThinMaterial on older versions.
    func glassCard() -> some View {
        modifier(GlassCardModifier())
    }

    /// Makes a List/Form row background translucent so the gradient shows through.
    func glassRow() -> some View {
        listRowBackground(Color.white.opacity(0.45))
    }
}

/// Glass card modifier: uses iOS 26 glassEffect with fallback.
struct GlassCardModifier: ViewModifier {
    func body(content: Content) -> some View {
        if #available(iOS 26, *) {
            content
                .glassEffect(.regular.interactive(), in: .rect(cornerRadius: 16))
        } else {
            content
                .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 16))
        }
    }
}

/// Vivid gradient derived from the app icon's spring-green → jade → teal palette.
struct AppBackgroundGradient: View {
    var body: some View {
        LinearGradient(
            stops: [
                // Spring green (icon top-left)
                .init(color: Color(red: 0.47, green: 0.78, blue: 0.25).opacity(0.38), location: 0.0),
                // Jade green (icon mid)
                .init(color: Color(red: 0.22, green: 0.68, blue: 0.42).opacity(0.30), location: 0.35),
                // Teal (icon mid-right)
                .init(color: Color(red: 0.12, green: 0.58, blue: 0.55).opacity(0.32), location: 0.65),
                // Deep teal (icon bottom-right)
                .init(color: Color(red: 0.10, green: 0.50, blue: 0.62).opacity(0.38), location: 1.0)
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
