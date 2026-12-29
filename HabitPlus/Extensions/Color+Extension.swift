import SwiftUI

extension Color {
    // MARK: - Color to Hex Conversion

    func toHex() -> String? {
        let uiColor = UIColor(self)
        var red: CGFloat = 0
        var green: CGFloat = 0
        var blue: CGFloat = 0
        var alpha: CGFloat = 0

        guard uiColor.getRed(&red, green: &green, blue: &blue, alpha: &alpha) else {
            return nil
        }

        let r = max(0, min(255, Int((red * 255).rounded())))
        let g = max(0, min(255, Int((green * 255).rounded())))
        let b = max(0, min(255, Int((blue * 255).rounded())))
        return String(format: "#%02X%02X%02X", r, g, b)
    }

    // MARK: - Hex to Color Conversion

    init(hex: String) {
        var cleaned = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)

        if cleaned.count == 3 {
            let chars = Array(cleaned)
            cleaned = String(chars.flatMap { [$0, $0] })
        }

        var rgb: UInt64 = 0
        Scanner(string: cleaned).scanHexInt64(&rgb)

        let r = cleaned.count == 6 ? CGFloat((rgb >> 16) & 0xFF) / 255 : 0
        let g = cleaned.count == 6 ? CGFloat((rgb >> 8) & 0xFF) / 255 : 0
        let b = cleaned.count == 6 ? CGFloat(rgb & 0xFF) / 255 : 0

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

        guard uiColor.getRed(&red, green: &green, blue: &blue, alpha: &alpha) else {
            return true
        }

        let brightness = red * 0.299 + green * 0.587 + blue * 0.114
        return brightness < 0.5
    }

    /// Readable foreground color (white or near-black) over this color.
    var contrastingForeground: Color {
        isDark ? .white : Color(red: 0.08, green: 0.14, blue: 0.12)
    }
}

// MARK: - Adaptive App Surface Modifiers

extension View {
    /// Applies the app's adaptive spring-green -> jade -> teal background gradient.
    func appBackground() -> some View {
        background {
            AppBackgroundGradient()
                .ignoresSafeArea()
        }
    }

    /// Applies the adaptive gradient behind a Form/List, hiding default opaque chrome.
    func appFormBackground() -> some View {
        scrollContentBackground(.hidden)
            .appBackground()
    }

    /// Applies an adaptive translucent glass card style.
    func glassCard() -> some View {
        modifier(GlassCardModifier())
    }

    /// Applies an adaptive translucent List/Form row background for Light & Dark modes.
    func glassRow() -> some View {
        modifier(GlassRowModifier())
    }
}

struct GlassCardModifier: ViewModifier {
    @Environment(\.colorScheme) private var colorScheme

    func body(content: Content) -> some View {
        content
            .background {
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(.ultraThinMaterial)
                    .overlay {
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .strokeBorder(
                                Color.primary.opacity(colorScheme == .dark ? 0.14 : 0.08),
                                lineWidth: 1
                            )
                    }
            }
    }
}

struct GlassRowModifier: ViewModifier {
    @Environment(\.colorScheme) private var colorScheme

    func body(content: Content) -> some View {
        content
            .listRowBackground(
                Color(.secondarySystemGroupedBackground)
                    .opacity(colorScheme == .dark ? 0.68 : 0.78)
            )
    }
}

/// Adaptive gradient derived from the app icon's spring-green -> jade -> teal palette.
struct AppBackgroundGradient: View {
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        ZStack {
            Color(.systemBackground)

            LinearGradient(
                stops: colorScheme == .dark ? darkStops : lightStops,
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        }
    }

    private var lightStops: [Gradient.Stop] {
        [
            .init(color: Color(red: 0.47, green: 0.78, blue: 0.25).opacity(0.24), location: 0.0),
            .init(color: Color(red: 0.22, green: 0.68, blue: 0.42).opacity(0.18), location: 0.35),
            .init(color: Color(red: 0.12, green: 0.58, blue: 0.55).opacity(0.20), location: 0.68),
            .init(color: Color(red: 0.10, green: 0.50, blue: 0.62).opacity(0.25), location: 1.0)
        ]
    }

    private var darkStops: [Gradient.Stop] {
        [
            .init(color: Color(red: 0.10, green: 0.28, blue: 0.14).opacity(0.70), location: 0.0),
            .init(color: Color(red: 0.05, green: 0.22, blue: 0.18).opacity(0.78), location: 0.38),
            .init(color: Color(red: 0.04, green: 0.16, blue: 0.22).opacity(0.84), location: 0.72),
            .init(color: Color(red: 0.03, green: 0.12, blue: 0.18).opacity(0.92), location: 1.0)
        ]
    }
}
