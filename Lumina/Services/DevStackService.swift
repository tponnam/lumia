import Foundation
import Combine

struct DevToolStats: Identifiable {
    let id = UUID()
    let name: String
    let icon: String // SF Symbol
    let version: String
    var stats: [String: String]
    let actionName: String
    let color: String // "blue", "red", "orange"
}

class DevStackService: ObservableObject {
    @Published var tools: [DevToolStats] = []
    @Published var isLoading = false
    
    func refreshAll() async {
        await MainActor.run { isLoading = true }
        
        // Parallel fetching
        async let docker = fetchDockerStats()
        async let brew = fetchBrewStats()
        async let npm = fetchNPMStats()
        
        let results = await [docker, brew, npm]
        
        await MainActor.run {
            self.tools = results.compactMap { $0 }
            self.isLoading = false
        }
    }
    
    private func fetchDockerStats() async -> DevToolStats? {
        do {
            let version = try await ShellService.shared.run("/usr/local/bin/docker --version")
            // Parse: Docker version 24.0.2, build ...
            let verString = version.components(separatedBy: "version ")[1].components(separatedBy: ",")[0]
            
            // Reclaimable space
            // docker system df --format "{{.Reclaimable}}"
            let usage = try await ShellService.shared.run("/usr/local/bin/docker system df --format '{{.Type}}: {{.Reclaimable}}'")
            var stats: [String: String] = [:]
            
            let lines = usage.components(separatedBy: "\n")
            for line in lines {
                if line.contains("Images") { stats["Dangling Images"] = line.components(separatedBy: ": ")[1] }
                if line.contains("Build Cache") { stats["Build Cache"] = line.components(separatedBy: ": ")[1] }
            }
            
            return DevToolStats(name: "Docker", icon: "cube.fill", version: verString, stats: stats, actionName: "PRUNE", color: "blue")
            
        } catch {
            print("Docker fetch failed: \(error)")
            // Fallback for demo if tool not found
            return nil 
        }
    }
    
    private func fetchBrewStats() async -> DevToolStats? {
        do {
            let version = try await ShellService.shared.run("/opt/homebrew/bin/brew --version")
            let verString = version.components(separatedBy: "\n")[0].replacingOccurrences(of: "Homebrew ", with: "")
            
            // Check outdated
            // brew outdated --count
            // This can be slow, using quick check or cache size
            let cacheSize = try await ShellService.shared.run("du -sh ~/Library/Caches/Homebrew | cut -f1")
            
            return DevToolStats(name: "Homebrew", icon: "mug.fill", version: verString, stats: ["Cache Size": cacheSize], actionName: "CLEANUP", color: "orange")
        } catch {
            return nil
        }
    }
    
    private func fetchNPMStats() async -> DevToolStats? {
        // Mocking NPM for now as global scan is expensive
        // Real impl would scan specific user project roots
        return DevToolStats(name: "NPM / Yarn", icon: "shippingbox.fill", version: "Active", stats: ["node_modules": "Unknown"], actionName: "SCAN", color: "red")
    }
}
