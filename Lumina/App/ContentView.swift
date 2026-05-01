import SwiftUI

struct ContentView: View {
    @EnvironmentObject var appModel: AppModel
    @State private var selection: NavigationItem? = .dashboard
    
    var body: some View {
        HStack(spacing: 0) {
            // Permanent Sidebar
            SidebarView(selection: $selection)
                .frame(width: 250)
            
            // Main Content Area
            VStack(spacing: 0) {
                // Top Bar
                TopBar(title: selection?.rawValue ?? "Dashboard")
                    .border(width: 1, edges: [.bottom], color: Color.white.opacity(0.05))
                
                // Active View
                ZStack {
                    AppTheme.background.ignoresSafeArea()
                    
                    switch selection {
                    case .dashboard:
                        if appModel.activeMode == .smart {
                            SmartDashboardView()
                        } else {
                            ExpertDashboardView()
                        }
                    case .gravity:
                        GravityView()
                    case .duplicates:
                        DuplicateView()
                    case .updater:
                        UpdaterView()
                    
                    // Pro Workflow
                    case .cloudCommander:
                        CloudCommanderView()
                    case .devStack:
                        DevStackView()
                    case .nleCleaner:
                        NLECleanerView()
                    case .metalLens:
                        MetalDataLensView()
                        
                    case .none:
                        if appModel.activeMode == .smart {
                            SmartDashboardView()
                        } else {
                            ExpertDashboardView()
                        }
                    }
                }
            }
        }
        .frame(minWidth: 1000, minHeight: 700)
        .background(AppTheme.background)
    }
}

struct TopBar: View {
    var title: String
    
    var body: some View {
        HStack {
            HStack(spacing: 5) {
                Image(systemName: "macpro.gen3")
                    .foregroundColor(AppTheme.textSecondary)
                Text("Macintosh HD")
                    .foregroundColor(AppTheme.textSecondary)
                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundColor(AppTheme.textSecondary.opacity(0.5))
                Text(title)
                    .fontWeight(.semibold)
                    .foregroundColor(AppTheme.textPrimary)
            }
            .font(.system(size: 13))
            
            Spacer()
            
            // Neural Engine Tag
            HStack(spacing: 6) {
                Circle()
                    .fill(Color.green)
                    .frame(width: 6, height: 6)
                Text("Neural Engine Active")
                    .font(.caption2) // Monospacedish look
                    .fontWeight(.medium)
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
            .background(Color.white.opacity(0.1))
            .cornerRadius(20)
            .foregroundColor(AppTheme.textSecondary)
            
            // Search
            Image(systemName: "magnifyingglass")
                .foregroundColor(AppTheme.textSecondary)
                .padding(8)
                .background(Circle().fill(Color.white.opacity(0.1)))
        }
        .padding()
        .background(AppTheme.background)
    }
}
