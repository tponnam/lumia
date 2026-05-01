import SwiftUI

struct CloudCommanderView: View {
    @StateObject private var cloudOptic = CloudOptic()
    
    var body: some View {
        VStack(spacing: 0) {
            // Header
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 5) {
                    Text("Cloud Commander")
                        .font(.largeTitle)
                        .fontWeight(.bold)
                        .foregroundColor(AppTheme.textPrimary)
                    Text("Full control over iCloud Drive. Evict files to save local space.")
                        .font(.subheadline)
                        .foregroundColor(AppTheme.textSecondary)
                }
                
                Spacer()
                
                HStack(spacing: 30) {
                    VStack(alignment: .trailing) {
                        Text("142 GB")
                            .font(.title)
                            .fontWeight(.bold)
                            .foregroundColor(AppTheme.textPrimary)
                        Text("LOCAL STORAGE")
                            .font(.caption)
                            .fontWeight(.bold)
                            .foregroundColor(AppTheme.textSecondary)
                    }
                    
                    VStack(alignment: .trailing) {
                        Text("2.1 TB")
                            .font(.title)
                            .fontWeight(.bold)
                            .foregroundColor(AppTheme.primary)
                        Text("IN CLOUD (EVICTED)")
                            .font(.caption)
                            .fontWeight(.bold)
                            .foregroundColor(AppTheme.textSecondary) // Should be primary color in screenshot but keeping consistent
                    }
                }
            }
            .padding(40)
            
            // File List Container
            VStack(spacing: 0) {
                // Toolbar
                HStack {
                    Image(systemName: "folder")
                        .foregroundColor(AppTheme.textSecondary)
                    Text("iCloud Drive / Documents / Projects")
                        .font(.system(size: 14, design: .monospaced))
                        .foregroundColor(AppTheme.textPrimary)
                    
                    Spacer()
                    
                    Button(action: { cloudOptic.massEvict() }) {
                        Text("Mass Evict Selected")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundColor(.white)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 8)
                            .background(AppTheme.primary)
                            .cornerRadius(6)
                    }
                    .buttonStyle(.plain)
                }
                .padding()
                .background(Color.white.opacity(0.03))
                .border(width: 1, edges: [.bottom], color: AppTheme.cardBorder)
                
                // Rows
                ScrollView {
                    VStack(spacing: 0) {
                        ForEach(cloudOptic.files) { file in
                            CloudFileRow(file: file)
                            Divider().background(AppTheme.cardBorder)
                        }
                    }
                }
            }
            .background(AppTheme.cardBackground)
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(AppTheme.cardBorder, lineWidth: 1)
            )
            .padding(.horizontal, 40)
            .padding(.bottom, 40)
        }
        .background(AppTheme.background)
    }
}

struct CloudFileRow: View {
    var file: CloudFile
    
    var statusColor: Color {
        switch file.status {
        case .resident: return AppTheme.secondary // Green
        case .evicted: return AppTheme.primary // Purple
        case .ghost: return AppTheme.textSecondary // Gray
        }
    }
    
    var body: some View {
        HStack {
            Image(systemName: file.status == .resident ? "doc.fill" : "icloud.and.arrow.down")
                .foregroundColor(AppTheme.textSecondary)
                .frame(width: 24)
            
            Text(file.name)
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(AppTheme.textPrimary)
            
            Spacer()
            
            Text(file.size)
                .font(.system(size: 13, design: .monospaced))
                .foregroundColor(AppTheme.textSecondary)
                .frame(width: 80, alignment: .trailing)
            
            Text(file.status.label)
                .font(.system(size: 10, weight: .bold))
                .foregroundColor(AppTheme.background)
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(statusColor)
                .cornerRadius(4)
                .frame(width: 80)
        }
        .padding()
        .background(Color.clear) // Hover effect could go here
    }
}

