import SwiftUI

enum NavigationItem: String, CaseIterable, Identifiable {
    case dashboard = "Dashboard"
    case gravity = "Gravity Uninstaller"
    case duplicates = "Duplicate Detective"
    case updater = "Sentient Updater"
    
    // Pro items
    case cloudCommander = "Cloud Commander"
    case devStack = "Dev Stack"
    case nleCleaner = "NLE Cleaner"
    case metalLens = "Metal Data Lens"
    
    var id: String { rawValue }
    
    var icon: String {
        switch self {
        case .dashboard: return "square.grid.2x2.fill"
        case .gravity: return "trash.fill"
        case .duplicates: return "photo.on.rectangle.angulardecoupled"
        case .updater: return "arrow.triangle.2.circlepath"
        case .cloudCommander: return "icloud.fill"
        case .devStack: return "terminal.fill"
        case .nleCleaner: return "video.fill"
        case .metalLens: return "chart.pie.fill"
        }
    }
}

struct SidebarView: View {
    @Binding var selection: NavigationItem?
    @EnvironmentObject var appModel: AppModel
    
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            // Brand / Logo Area
            HStack {
                Image(systemName: "bolt.fill") // Placeholder logo
                    .font(.title)
                    .foregroundStyle(AppTheme.primaryGradient)
                VStack(alignment: .leading, spacing: 0) {
                    Text("Lumina")
                        .font(.title3)
                        .fontWeight(.bold)
                        .foregroundColor(AppTheme.textPrimary)
                    Text("PRO v7.0")
                        .font(.caption2)
                        .fontWeight(.bold)
                        .foregroundColor(AppTheme.textSecondary)
                }
            }
            .padding(.bottom, 20)
            .padding(.leading, 10)
            .padding(.top, 10)
            
            // Universal Items
            Text("UNIVERSAL")
                .font(.caption)
                .fontWeight(.bold)
                .foregroundColor(AppTheme.textSecondary)
                .padding(.leading, 10)
            
            let universalItems: [NavigationItem] = [.dashboard, .gravity, .duplicates, .updater]
            
            ForEach(universalItems) { item in
                SidebarButton(item: item, selection: $selection)
            }
            
            // Pro Workflow (Conditional)
            if appModel.activeMode == .expert {
                Spacer().frame(height: 20)
                
                Text("PRO WORKFLOW")
                    .font(.caption)
                    .fontWeight(.bold)
                    .foregroundColor(AppTheme.textSecondary)
                    .padding(.leading, 10)
                
                let proItems: [NavigationItem] = [.cloudCommander, .devStack, .nleCleaner, .metalLens]
                
                ForEach(proItems) { item in
                    SidebarButton(item: item, selection: $selection)
                }
            }
            
            Spacer()
            
            // Mode Toggle
            HStack(spacing: 0) {
                ModeToggleButton(title: "SMART", mode: .smart, activeMode: appModel.activeMode) {
                    withAnimation { appModel.activeMode = .smart }
                }
                
                ModeToggleButton(title: "EXPERT", mode: .expert, activeMode: appModel.activeMode) {
                    withAnimation { appModel.activeMode = .expert }
                }
            }
            .background(Color.black)
            .cornerRadius(8)
            .padding(.horizontal, 10)
            .padding(.bottom, 10)
            
            // Bottom Actions (Travel Mode)
            SidebarAction(icon: "battery.100", title: "Travel Mode", subtitle: "Performance")
                .padding(.horizontal, 10)
        }
        .padding(10)
        .background(AppTheme.sidebarBackground)
    }
}

struct SidebarButton: View {
    var item: NavigationItem
    @Binding var selection: NavigationItem?
    
    var body: some View {
        Button(action: { selection = item }) {
            HStack(spacing: 12) {
                Image(systemName: item.icon)
                    .font(.system(size: 16))
                    .frame(width: 24, height: 24)
                
                Text(item.rawValue)
                    .font(.system(size: 13, weight: .medium))
                
                Spacer()
            }
            .padding(.vertical, 8)
            .padding(.horizontal, 10)
            .foregroundColor(selection == item ? .white : AppTheme.textSecondary)
            .background(
                RoundedRectangle(cornerRadius: 8)
                    .fill(selection == item ? Color.white.opacity(0.1) : Color.clear)
            )
        }
        .buttonStyle(.plain)
    }
}

struct ModeToggleButton: View {
    var title: String
    var mode: AppMode
    var activeMode: AppMode
    var action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.caption)
                .fontWeight(.bold)
                .foregroundColor(activeMode == mode ? .white : AppTheme.textSecondary)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 8)
                .background(
                    RoundedRectangle(cornerRadius: 6)
                        .fill(activeMode == mode ? AppTheme.primary : Color.clear)
                        .padding(2)
                )
        }
        .buttonStyle(.plain)
    }
}

struct SidebarAction: View {
    var icon: String
    var title: String
    var subtitle: String
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .foregroundColor(AppTheme.textSecondary)
                .frame(width: 24, height: 24)
                .padding(6)
                .background(Color.white.opacity(0.05))
                .cornerRadius(6)
            
            VStack(alignment: .leading) {
                Text(title)
                    .font(.caption)
                    .fontWeight(.bold)
                    .foregroundColor(AppTheme.textPrimary)
                Text(subtitle)
                    .font(.caption2)
                    .foregroundColor(AppTheme.textSecondary)
            }
        }
    }
}
