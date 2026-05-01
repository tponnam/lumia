import SwiftUI

struct UpdaterView: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            // Header
            HStack(alignment: .top) {
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color.blue.opacity(0.1))
                    .frame(width: 48, height: 48)
                    .overlay(Image(systemName: "arrow.triangle.2.circlepath").foregroundColor(.blue))
                
                VStack(alignment: .leading, spacing: 5) {
                    Text("Sentient Updater")
                        .font(.brandTitle)
                        .foregroundColor(.white)
                    Text("AI-driven analysis of release notes. Updates safely.")
                        .font(.brandBody)
                        .foregroundColor(AppTheme.textSecondary)
                }
            }
            .padding(.horizontal)
            .padding(.top, 20)
            
            ScrollView {
                VStack(spacing: 20) {
                    UpdateCard(
                        appName: "Visual Studio Code",
                        version: "1.85.0 → 1.86.0",
                        analysis: "Standard monthly update. Includes new floating window support. No breaking extension API changes detected.",
                        safety: .safe,
                        color: .green
                    )
                    
                    UpdateCard(
                        appName: "Docker Desktop",
                        version: "4.25.0 → 4.27.0",
                        analysis: "Warning: Major networking stack changes. Users on Reddit report volume mounting issues with Compose V1. Recommend waiting.",
                        safety: .caution,
                        color: AppTheme.caution
                    )
                    
                    UpdateCard(
                        appName: "Sketch",
                        version: "98.0 → 99.1",
                        analysis: "Bug fixes and performance improvements for macOS Sonoma.",
                        safety: .safe,
                        color: .green
                    )
                }
                .padding()
            }
        }
        .background(AppTheme.background)
    }
}

enum UpdateSafety {
    case safe
    case caution
}

struct UpdateCard: View {
    var appName: String
    var version: String
    var analysis: String
    var safety: UpdateSafety
    var color: Color
    
    var body: some View {
        VStack(alignment: .leading, spacing: 15) {
            HStack {
                VStack(alignment: .leading) {
                    Text(appName)
                        .font(.headline)
                        .foregroundColor(.white)
                    Text(version)
                        .font(.caption) // Monospaced?
                        .foregroundColor(AppTheme.textSecondary)
                }
                Spacer()
                Text(safety == .safe ? "Safe" : "Caution")
                    .font(.caption)
                    .fontWeight(.bold)
                    .foregroundColor(color)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(color.opacity(0.1))
                    .cornerRadius(6)
            }
            
            HStack(alignment: .top, spacing: 10) {
                Image(systemName: "bolt.fill")
                    .font(.caption)
                    .foregroundColor(AppTheme.caution)
                    .padding(.top, 2)
                
                Text(analysis)
                    .font(.system(size: 13))
                    .foregroundColor(AppTheme.textSecondary)
            }
            .padding(12)
            .background(Color.white.opacity(0.05))
            .cornerRadius(8)
            
            HStack {
                Spacer()
                Button("Skip") {}
                    .font(.subheadline)
                    .foregroundColor(AppTheme.textSecondary)
                    .padding(.trailing, 10)
                
                Button("Update Now") {}
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundColor(.white) // should be black text on light purple?
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                    .background(AppTheme.primary)
                    .cornerRadius(8)
            }
        }
        .padding()
        .background(AppTheme.cardBackground)
        .cornerRadius(12)
        .overlay(RoundedRectangle(cornerRadius: 12).stroke(AppTheme.cardBorder))
    }
}
