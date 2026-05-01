import SwiftUI

struct MetalDataLensView: View {
    var body: some View {
        VStack {
            Text("Metal Data Lens")
                .font(.title)
                .foregroundColor(AppTheme.textPrimary)
            Text("GPU Visualization")
                .foregroundColor(AppTheme.textSecondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(AppTheme.background)
    }
}
