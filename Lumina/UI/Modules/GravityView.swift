import SwiftUI

struct GravityView: View {
    @State private var searchText = ""
    
    // Mock Data
    let apps = [
        ("Adobe Photoshop 2024", "4.2 GB", "A"),
        ("Slack", "480 MB", "S"),
        ("Zoom", "120 MB", "Z"),
        ("Visual Studio Code", "890 MB", "V"),
        ("Spotify", "240 MB", "S")
    ]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            // Header Description
            VStack(alignment: .leading, spacing: 5) {
                Text("Gravity Uninstaller")
                    .font(.brandTitle)
                    .foregroundColor(.white)
                Text("Detects apps you delete in Finder and catches the leftovers.")
                    .font(.brandBody)
                    .foregroundColor(AppTheme.textSecondary)
            }
            .padding(.horizontal)
            .padding(.top, 20)
            
            HStack(spacing: 20) {
                // Left: App List
                VStack(spacing: 15) {
                    HStack {
                        Text("Installed Applications")
                            .font(.headline)
                            .foregroundColor(.white)
                        Spacer()
                        
                        // Search
                        HStack {
                            Image(systemName: "magnifyingglass")
                            Text("Search apps...")
                        }
                        .font(.caption)
                        .foregroundColor(AppTheme.textSecondary)
                        .padding(8)
                        .background(AppTheme.cardBackground)
                        .cornerRadius(8)
                        .overlay(RoundedRectangle(cornerRadius: 8).stroke(Color.white.opacity(0.1)))
                    }
                    
                    ScrollView {
                        VStack(spacing: 10) {
                            ForEach(apps, id: \.0) { app in
                                HStack {
                                    // App Icon Placeholder
                                    RoundedRectangle(cornerRadius: 8)
                                        .fill(Color.blue)
                                        .frame(width: 32, height: 32)
                                        .overlay(Text(app.2).font(.caption).bold().foregroundColor(.white))
                                    
                                    Text(app.0)
                                        .font(.system(size: 14, weight: .medium))
                                        .foregroundColor(AppTheme.textPrimary)
                                    
                                    Spacer()
                                    
                                    Text(app.1)
                                        .font(.caption)
                                        .foregroundColor(AppTheme.textSecondary) // Monospaced?
                                }
                                .padding(12)
                                .background(Color.white.opacity(0.03))
                                .cornerRadius(8)
                            }
                        }
                    }
                }
                .padding()
                .background(AppTheme.cardBackground.opacity(0.5)) // Slightly darker
                .cornerRadius(16)
                .overlay(RoundedRectangle(cornerRadius: 16).stroke(AppTheme.cardBorder))
                
                // Right: Drop Zone
                VStack {
                    Spacer()
                    Image(systemName: "trash")
                        .font(.system(size: 50))
                        .foregroundColor(AppTheme.textSecondary)
                        .padding(.bottom, 10)
                    
                    Text("Drag Apps Here")
                        .font(.title3)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                    
                    Text("Drop an app to simulate the\nGravity Engine detection logic.")
                        .font(.caption)
                        .foregroundColor(AppTheme.textSecondary)
                        .multilineTextAlignment(.center)
                    Spacer()
                }
                .frame(maxWidth: 350, maxHeight: .infinity)
                .background(AppTheme.cardBackground)
                .cornerRadius(16)
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(style: StrokeStyle(lineWidth: 1.5, dash: [10]))
                        .foregroundColor(AppTheme.textSecondary.opacity(0.3))
                )
            }
            .padding()
        }
        .background(AppTheme.background)
    }
}
