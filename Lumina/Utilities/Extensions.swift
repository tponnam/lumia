import SwiftUI

// Helper for macOS-specific colors if needed
#if os(macOS)
extension Color {
    static let windowBackground = Color(nsColor: .windowBackgroundColor)
}
#endif
