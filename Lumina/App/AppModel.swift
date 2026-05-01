import SwiftUI
import Combine

enum AppMode {
    case smart
    case expert
}

class AppModel: ObservableObject {
    @Published var activeMode: AppMode = .smart
    
    // Core Managers (Placeholders for now)
    // var smartPulseEngine: SmartPulseEngine?
    // var systemMonitor: SystemMonitor?
    
    init() {
        // Initialize managers here
        print("Lumina AppModel Initialized")
    }
    
    func toggleMode() {
        withAnimation(.spring(response: 0.5, dampingFraction: 0.7)) {
            activeMode = (activeMode == .smart) ? .expert : .smart
        }
    }
}
