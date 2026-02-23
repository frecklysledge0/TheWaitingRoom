import SwiftUI

// MARK: - Colors
extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (1, 1, 1, 0)
        }

        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue:  Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
    
    static let appNavy = Color(hex: "#0D1B2A")
    static let appNavyMid = Color(hex: "#142236")
    static let appNavyLight = Color(hex: "#1E3252")
    static let appAmber = Color(hex: "#F4A261")
    static let appCream = Color(hex: "#F5F0E8")
    static let appSage = Color(hex: "#6B8F71")
    static let appCrimson = Color(hex: "#C1121F")
}

// MARK: - Typography
/*
 NOTE: To add custom fonts (Fraunces and DM Sans) to the project:
 1. Drag the .ttf or .otf font files for both fonts into your Xcode project navigator.
 2. Ensure the "Add to targets" checkbox is checked for your main app target.
 3. Open Info.plist, add a new row called "Fonts provided by application" (UIAppFonts).
 4. Expand the array and add the exact filenames (e.g., "Fraunces-Heavy.ttf", "DMSans-Medium.ttf") as items.
 */
enum Typography {
    static let displayLarge = Font.custom("Fraunces-Heavy", size: 42)
    static let displayMedium = Font.custom("Fraunces-Bold", size: 28)
    static let displaySmall = Font.custom("Fraunces-Italic", size: 20)
    static let bodyLarge = Font.custom("DMSans-Medium", size: 16)
    static let bodySmall = Font.custom("DMSans-Regular", size: 13)
    static let monoTimer = Font.system(size: 15, weight: .semibold, design: .monospaced)
}

// MARK: - Spacing
enum Spacing {
    static let xs: CGFloat = 4
    static let sm: CGFloat = 8
    static let md: CGFloat = 16
    static let lg: CGFloat = 24
    static let xl: CGFloat = 32
    static let xxl: CGFloat = 48
}

// MARK: - Corner Radius
enum CornerRadius {
    static let sm: CGFloat = 8
    static let md: CGFloat = 16
    static let lg: CGFloat = 24
    static let pill: CGFloat = 999
}

// MARK: - View Modifiers
struct AppCard: ViewModifier {
    func body(content: Content) -> some View {
        content
            .background(Color.appNavyMid)
            .cornerRadius(20)
            .overlay(
                RoundedRectangle(cornerRadius: 20)
                    .stroke(Color.white.opacity(0.07), lineWidth: 1)
            )
            .shadow(color: Color.black.opacity(0.2), radius: 12, x: 0, y: 0)
    }
}

extension View {
    func appCardStyle() -> some View {
        self.modifier(AppCard())
    }
}

// MARK: - Reusable Button Style Modifier
struct PressStyleButton: ButtonStyle {
    var backgroundColor: Color
    var foregroundColor: Color
    var stroke: Color? = nil
    
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(Typography.bodyLarge)
            .frame(maxWidth: .infinity)
            .padding(.vertical, Spacing.md)
            .background(backgroundColor)
            .foregroundColor(foregroundColor)
            .cornerRadius(CornerRadius.pill)
            .overlay(
                Group {
                    if let strokeColor = stroke {
                        RoundedRectangle(cornerRadius: CornerRadius.pill)
                            .stroke(strokeColor, lineWidth: 1)
                    }
                }
            )
            .scaleEffect(configuration.isPressed ? 0.96 : 1.0)
            .animation(.easeInOut(duration: 0.1), value: configuration.isPressed)
    }
}
