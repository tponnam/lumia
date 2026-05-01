import SwiftUI

struct SmartDashboardView: View {
    @StateObject private var pulseEngine = SmartPulseEngine()
    
    var body: some View {
        VStack {
            Spacer()
            
            // Header Text
            VStack(spacing: 8) {
                Text("Your Mac is ")
                    .font(.brandLargeTitle)
                    .foregroundColor(.white)
                + Text("Optimized.")
                    .font(.brandLargeTitle)
                    .foregroundColor(AppTheme.secondary) // Greenish
                
                Text("Health Score: 98/100")
                    .font(.brandSubtitle)
                    .foregroundColor(AppTheme.textSecondary)
            }
            .padding(.top, 40)
            
            Spacer()
            
            // Central Pulse Element
            ZStack {
                // Outer Glow
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [AppTheme.primary.opacity(0.15), Color.clear],
                            center: .center,
                            startRadius: 0,
                            endRadius: 250
                        )
                    )
                    .frame(width: 500, height: 500)
                
                // Active Scan Ring
                Circle()
                    .stroke(
                        LinearGradient(
                            colors: [AppTheme.primary.opacity(0.5), AppTheme.primary.opacity(0.1)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 1
                    )
                    .frame(width: 320, height: 320)
                
                // Main Button
                Button(action: {
                    withAnimation {
                        pulseEngine.startSmartScan()
                    }
                }) {
                    ZStack {
                        Circle()
                            .fill(Color.black)
                            .frame(width: 220, height: 220)
                            .shadow(color: Color.black.opacity(0.5), radius: 20, x: 0, y: 10)
                        
                        VStack(spacing: 8) {
                            if pulseEngine.isScanning {
                                ProgressView()
                                    .progressViewStyle(.circular)
                                    .scaleEffect(1.5)
                                    .tint(.white)
                                Text("Scanning...")
                                    .font(.brandSubtitle)
                                    .foregroundColor(.white)
                            } else {
                                Image(systemName: "waveform.path.ecg")
                                    .font(.system(size: 64))
                                    .foregroundStyle(Color.white)
                                
                                Text("Smart Pulse")
                                    .font(.brandTitle)
                                    .foregroundColor(.white)
                                
                                Text("Scan System")
                                    .font(.brandBody)
                                    .foregroundColor(AppTheme.textSecondary)
                            }
                        }
                    }
                }
                .buttonStyle(.plain)
            }
            
            Spacer()
            
            // Stats Grid
            HStack(spacing: 60) {
                DashboardStat(icon: "photo.on.rectangle", value: "84 Dupes", label: "PHOTOS")
                DashboardStat(icon: "memorychip", value: "OK", label: "MEMORY")
                DashboardStat(icon: "internaldrive", value: "Clean", label: "DISK")
            }
            .padding(.bottom, 60)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(AppTheme.background)
    }
}

struct DashboardStat: View {
    var icon: String
    var value: String
    var label: String
    
    var body: some View {
        VStack(spacing: 10) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(AppTheme.textSecondary)
            
            Text(value)
                .font(.title3)
                .fontWeight(.bold)
                .foregroundColor(.white)
            
            Text(label)
                .font(.caption)
                .fontWeight(.bold)
                .foregroundColor(AppTheme.textSecondary.opacity(0.5))
                .tracking(1.5) // Spacing
        }
    }
}
