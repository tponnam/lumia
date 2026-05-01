import SwiftUI

struct AppTheme {
    // Gradient matching the "Smart Pulse" and "Lumina" brand
    static let primaryGradient = LinearGradient(
        colors: [
            Color(hex: "7F5AF0"), // Electric Purple
            Color(hex: "2CB67D")  // Neon Green (slight touch) or Blue
        ],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
    
    // UI Colors
    static let background = Color(hex: "050505") // Deep Void Black
    static let sidebarBackground = Color(hex: "0A0A0A") // Slightly lighter black
    static let cardBackground = Color(hex: "16161a") // Dark Card
    static let cardBorder = Color.white.opacity(0.1)
    
    // Accents
    static let primary = Color(hex: "7F5AF0") // Purple
    static let secondary = Color(hex: "2CB67D") // Green
    static let caution = Color(hex: "ff8906") // Orange
    static let danger = Color(hex: "ff3366") // Red/Pink
    
    // Text
    static let textPrimary = Color(hex: "fffffe")
    static let textSecondary = Color(hex: "94a1b2")
}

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
}

extension Font {
    // Custom font stack simulation using System design
    static let brandLargeTitle = Font.system(size: 48, weight: .bold, design: .rounded)
    static let brandTitle = Font.system(size: 28, weight: .semibold, design: .default)
    static let brandSubtitle = Font.system(size: 18, weight: .medium, design: .default)
    static let brandBody = Font.system(size: 14, weight: .regular, design: .default)
    static let brandCaption = Font.system(size: 12, weight: .medium, design: .monospaced)
}
