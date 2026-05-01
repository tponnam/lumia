import SwiftUI

struct ExpertDashboardView: View {
    @StateObject private var systemMonitor = SystemMonitor()
    
    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // Top Row: Stats Cards
                LazyVGrid(columns: [
                    GridItem(.flexible()),
                    GridItem(.flexible()),
                    GridItem(.flexible()),
                    GridItem(.flexible())
                ], spacing: 16) {
                    
                    // CPU Card
                    StatsCard(
                        icon: "cpu",
                        title: "CPU LOAD",
                        value: "\(Int(systemMonitor.cpuUsage * 100))%",
                        subValue: "Chrome Helper\nHigh Usage",
                        color: AppTheme.secondary,
                        graphData: systemMonitor.cpuHistory
                    )
                    
                    // Memory Card
                    StatsCard(
                        icon: "memorychip",
                        title: "MEMORY PRESSURE",
                        value: "\(Int(systemMonitor.ramUsage * 100))%",
                        subValue: "12 GB Inactive\nCached Files",
                        color: AppTheme.caution,
                        graphData: systemMonitor.ramHistory
                    )
                    
                // Storage Card (Real Data)
                    StorageCard(monitor: systemMonitor)
                    
                    // Battery Card (Static Mock)
                    BatteryCard()
                }
                .padding(.horizontal, 20)
                .padding(.top, 20)
                
                // Bottom Section: Logs & Tools
                HStack(alignment: .top, spacing: 20) {
                    // Recent System Events
                    VStack(alignment: .leading, spacing: 15) {
                        HStack {
                            Text("Recent System Events")
                                .font(.title3)
                                .fontWeight(.bold)
                                .foregroundColor(AppTheme.textPrimary)
                            Spacer()
                            Button("View All Logs") { }
                                .font(.caption)
                                .foregroundColor(AppTheme.primary)
                                .buttonStyle(.plain)
                        }
                        
                        VStack(spacing: 0) {
                            EventRow(time: "10:42 AM", level: .warning, message: "High memory usage detected in 'Google Chrome Helper'")
                            Divider().background(Color.white.opacity(0.1))
                            EventRow(time: "09:15 AM", level: .success, message: "Automated backup to Time Machine completed")
                            Divider().background(Color.white.opacity(0.1))
                            EventRow(time: "08:30 AM", level: .info, message: "Lumina Neural Engine optimized 42 cache files")
                            Divider().background(Color.white.opacity(0.1))
                            EventRow(time: "Yesterday", level: .error, message: "Docker container 'redis-prod' failed to mount volume")
                        }
                        .background(AppTheme.cardBackground)
                        .cornerRadius(12)
                    }
                    .frame(maxWidth: .infinity)
                    
                    // Pro Tools (Quick Actions)
                    VStack(alignment: .leading, spacing: 15) {
                        Text("Pro Tools")
                            .font(.title3)
                            .fontWeight(.bold)
                            .foregroundColor(AppTheme.textPrimary)
                            
                        Text("Quick access to deep cleaning")
                            .font(.caption)
                            .foregroundColor(AppTheme.textSecondary)
                            
                        VStack(spacing: 12) {
                            ProToolButton(icon: "terminal.fill", title: "Prune Docker")
                            ProToolButton(icon: "cube.box.fill", title: "Clean npm cache")
                            ProToolButton(icon: "film.fill", title: "Wipe FCPX Renders")
                        }
                    }
                    .frame(width: 280)
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 20)
            }
        }
        .background(AppTheme.background)
        .onAppear {
            systemMonitor.startMonitoring()
        }
        .onDisappear {
            systemMonitor.stopMonitoring()
        }
    }
}

// MARK: - Components

struct StatsCard: View {
    var icon: String
    var title: String
    var value: String
    var subValue: String
    var color: Color
    var graphData: [Double]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: icon)
                    .foregroundColor(color)
                    .padding(8)
                    .background(color.opacity(0.1))
                    .cornerRadius(8)
                Spacer()
                Text(value)
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(AppTheme.textPrimary)
            }
            
            Text(title)
                .font(.caption)
                .fontWeight(.bold)
                .foregroundColor(AppTheme.textSecondary)
                
            // Mini Graph
            HStack(alignment: .bottom, spacing: 2) {
                ForEach(0..<10) { i in
                    RoundedRectangle(cornerRadius: 2)
                        .fill(dateIndex(i) ? color : Color.white.opacity(0.05))
                        .frame(height: CGFloat.random(in: 10...30))
                }
            }
            .frame(height: 30)
            
            Spacer()
            
            HStack {
                Text(subValue)
                    .font(.caption2)
                    .foregroundColor(AppTheme.textSecondary)
                    .lineLimit(2)
                Spacer()
                // Action Pill
                Text("THROTTLE")
                    .font(.system(size: 9, weight: .bold))
                    .foregroundColor(AppTheme.textSecondary)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 4)
                    .background(Color.white.opacity(0.05))
                    .cornerRadius(4)
            }
        }
        .padding(16)
        .frame(height: 180)
        .background(AppTheme.cardBackground)
        .cornerRadius(16)
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(AppTheme.cardBorder, lineWidth: 1)
        )
    }
    
    func dateIndex(_ i: Int) -> Bool {
        return i < graphData.count // Simple logical check
    }
}

struct StorageCard: View {
    @ObservedObject var monitor: SystemMonitor
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "internaldrive.fill")
                    .foregroundColor(.blue)
                    .padding(8)
                    .background(Color.blue.opacity(0.1))
                    .cornerRadius(8)
                Spacer()
                Text(monitor.diskHealth)
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(AppTheme.textPrimary)
            }
            
            Text("STORAGE HEALTH")
                .font(.caption)
                .fontWeight(.bold)
                .foregroundColor(AppTheme.textSecondary)
            
            Spacer()
            
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(monitor.totalDiskSpace)
                    Spacer()
                    Text(monitor.freeDiskSpace)
                }
                .font(.caption2)
                .foregroundColor(AppTheme.textSecondary)
                
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        Capsule().fill(Color.white.opacity(0.1))
                        Capsule().fill(Color.blue).frame(width: geo.size.width * 0.7) // Mock progress for now
                    }
                }
                .frame(height: 4)
            }
            
            Button("CLEAN JUNK") { }
                .font(.caption)
                .fontWeight(.bold)
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 8)
                .background(Color.blue.opacity(0.2))
                .cornerRadius(6)
        }
        .padding(16)
        .frame(height: 180)
        .background(AppTheme.cardBackground)
        .cornerRadius(16)
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(AppTheme.cardBorder, lineWidth: 1)
        )
    }
}

struct BatteryCard: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "battery.100")
                    .foregroundColor(.green)
                    .padding(8)
                    .background(Color.green.opacity(0.1))
                    .cornerRadius(8)
                Spacer()
                Text("92%")
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(AppTheme.textPrimary)
            }
            
            Text("BATTERY")
                .font(.caption)
                .fontWeight(.bold)
                .foregroundColor(AppTheme.textSecondary)
            
            Spacer()
            
            HStack {
                Text("Condition")
                    .font(.caption2)
                    .foregroundColor(AppTheme.textSecondary)
                Spacer()
                Text("Normal")
                    .font(.caption2)
                    .foregroundColor(.green)
            }
            
            HStack {
                Image(systemName: "exclamationmark.triangle.fill")
                    .foregroundColor(.orange)
                    .font(.caption2)
                Text("Chrome Draining")
                    .font(.caption2)
                    .foregroundColor(AppTheme.textSecondary)
                Spacer()
                Text("OPTIMIZE")
                    .font(.system(size: 9, weight: .bold))
                    .foregroundColor(AppTheme.textSecondary)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 4)
                    .background(Color.white.opacity(0.05))
                    .cornerRadius(4)
            }
        }
        .padding(16)
        .frame(height: 180)
        .background(AppTheme.cardBackground)
        .cornerRadius(16)
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(AppTheme.cardBorder, lineWidth: 1)
        )
    }
}

struct EventRow: View {
    var time: String
    var level: LogLevel
    var message: String
    
    enum LogLevel {
        case info, success, warning, error
        
        var color: Color {
            switch self {
            case .info: return .blue
            case .success: return .green
            case .warning: return .orange
            case .error: return .red
            }
        }
        
        var label: String {
            switch self {
            case .info: return "Info"
            case .success: return "Success"
            case .warning: return "Warning"
            case .error: return "Error"
            }
        }
    }
    
    var body: some View {
        HStack(spacing: 15) {
            Text(time)
                .font(.caption)
                .monospacedDigit()
                .foregroundColor(AppTheme.textSecondary)
                .frame(width: 60, alignment: .leading)
            
            Text(level.label)
                .font(.caption)
                .fontWeight(.bold)
                .foregroundColor(level.color)
                .frame(width: 60, alignment: .leading)
            
            Text(message)
                .font(.system(size: 13))
                .foregroundColor(AppTheme.textPrimary)
            
            Spacer()
        }
        .padding(16)
    }
}

struct ProToolButton: View {
    var icon: String
    var title: String
    
    var body: some View {
        Button(action: {}) {
            HStack {
                Image(systemName: icon)
                    .foregroundColor(AppTheme.textSecondary)
                Text(title)
                    .font(.system(size: 13))
                    .foregroundColor(AppTheme.textPrimary)
                Spacer()
            }
            .padding()
            .background(AppTheme.cardBackground)
            .cornerRadius(10)
            .overlay(
                RoundedRectangle(cornerRadius: 10)
                    .stroke(AppTheme.cardBorder, lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
    }
}
