import SwiftUI

struct NLECleanerView: View {
    var body: some View {
        VStack {
            Text("NLE Cleaner")
                .font(.title)
                .foregroundColor(AppTheme.textPrimary)
            Text("Final Cut & Premiere Cache")
                .foregroundColor(AppTheme.textSecondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(AppTheme.background)
    }
}
