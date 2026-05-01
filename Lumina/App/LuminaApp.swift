import SwiftUI

@main
struct LuminaApp: App {
    @StateObject private var appModel = AppModel()
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(appModel)
                .frame(minWidth: 800, minHeight: 600)
        }
        .windowStyle(.hiddenTitleBar) // Custom look
        .commands {
            // Add custom menu commands if needed
        }
    }
}
