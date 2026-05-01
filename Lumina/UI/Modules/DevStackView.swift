import SwiftUI

struct DevStackView: View {
    @StateObject private var service = DevStackService()
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 30) {
                // Header
                VStack(alignment: .leading, spacing: 5) {
                    HStack {
                        Text("Dev Stack Manager")
                            .font(.largeTitle)
                            .fontWeight(.bold)
                            .foregroundColor(AppTheme.textPrimary)
                        Spacer()
                        
                        if service.isLoading {
                            ProgressView()
                                .scaleEffect(0.8)
                                .padding(.trailing, 10)
                        }
                        
                        VStack(alignment: .trailing) {
                            Text(service.tools.isEmpty ? "..." : "\(service.tools.count) TOOLS")
                                .font(.title)
                                .fontWeight(.bold)
                                .foregroundColor(AppTheme.textPrimary)
                            Text("DETECTED")
                                .font(.caption)
                                .fontWeight(.bold)
                                .foregroundColor(AppTheme.textSecondary)
                        }
                        
                        Button("Scan All Stacks") {
                            Task { await service.refreshAll() }
                        }
                        .font(.system(size: 13, weight: .bold))
                        .foregroundColor(.white)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 8)
                        .background(service.isLoading ? Color.gray : AppTheme.primary)
                        .cornerRadius(6)
                        .buttonStyle(.plain)
                        .disabled(service.isLoading)
                    }
                    
                    Text("Manage runtimes, package managers, and build artifacts.")
                        .font(.subheadline)
                        .foregroundColor(AppTheme.textSecondary)
                }
                
                if service.tools.isEmpty && !service.isLoading {
                    Text("No Development Stacks Found via CLI.")
                        .foregroundColor(AppTheme.textSecondary)
                        .padding()
                }
                
                // Dynamic Grid
                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())], spacing: 20) {
                    ForEach(service.tools) { tool in
                        DevToolCard(
                            name: tool.name,
                            icon: tool.icon,
                            version: tool.version,
                            stats: tool.stats,
                            action: tool.actionName,
                            color: colorFromString(tool.color)
                        )
                    }
                }
            }
            .padding(40)
        }
        .background(AppTheme.background)
        .task {
            // Auto-refresh if empty
            if service.tools.isEmpty {
                await service.refreshAll()
            }
        }
    }
    
    func colorFromString(_ name: String) -> Color {
        switch name {
        case "blue": return .blue
        case "red": return .red
        case "orange": return .orange
        default: return AppTheme.primary
        }
    }
}

struct DevToolCard: View {
    var name: String
    var icon: String
    var version: String
    var stats: [String: String]
    var action: String
    var color: Color = AppTheme.primary
    
    var body: some View {
        VStack(alignment: .leading, spacing: 15) {
            HStack {
                Image(systemName: icon)
                    .font(.title3)
                    .foregroundColor(color)
                Text(name)
                    .font(.headline)
                    .fontWeight(.bold)
                    .foregroundColor(AppTheme.textPrimary)
                Spacer()
                Text(version)
                    .font(.caption)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(Color.white.opacity(0.05))
                    .cornerRadius(4)
                    .foregroundColor(AppTheme.textSecondary)
            }
            
            Divider().background(AppTheme.cardBorder)
            
            ForEach(stats.sorted(by: >), id: \.key) { key, value in
                HStack {
                    Text(key)
                        .font(.system(size: 13, weight: .medium))
                        .foregroundColor(AppTheme.textPrimary)
                    Spacer()
                    Text(value)
                        .font(.system(size: 13, weight: .bold))
                        .foregroundColor(AppTheme.textPrimary)
                }
            }
            
            HStack {
                Text("Scan Required")
                    .font(.caption2)
                    .foregroundColor(AppTheme.textSecondary)
                Spacer()
                Text(action)
                    .font(.system(size: 10, weight: .bold))
                    .foregroundColor(color)
            }
        }
        .padding(20)
        .background(AppTheme.cardBackground)
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(AppTheme.cardBorder, lineWidth: 1)
        )
    }
}

