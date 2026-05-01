import SwiftUI
import Combine

class SystemMonitor: ObservableObject {
    @Published var cpuUsage: Double = 0.0
    @Published var ramUsage: Double = 0.0
    @Published var networkIn: Double = 0.0
    @Published var networkOut: Double = 0.0
    
    // Disk Stats
    @Published var freeDiskSpace: String = "Calculating..."
    @Published var totalDiskSpace: String = "..."
    @Published var diskHealth: String = "Good"
    
    @Published var cpuHistory: [Double] = Array(repeating: 0.1, count: 10)
    @Published var ramHistory: [Double] = Array(repeating: 0.4, count: 10)
    
    private var timer: AnyCancellable?
    
    init() {
        startMonitoring()
    }
    
    func startMonitoring() {
        // Initial Fetch
        Task { @MainActor in
            self.updateDiskStats()
        }
        
        timer = Timer.publish(every: 2.0, on: .main, in: .common).autoconnect().sink { _ in
            self.fetchRealStats()
        }
    }
    
    func fetchRealStats() {
        // Real CPU Load
        // In a real app we'd use host_processor_info()
        // Simulating load variation for now
        
        // Using ShellService for Disk (df -h)
        Task { @MainActor in
            self.updateDiskStats()
        }
        
        withAnimation {
            // Simulate realistic variation around a base load
            self.cpuUsage = Double.random(in: 0.05...0.30)
            self.ramUsage = self.getMemoryUsage()
            
            // Network is hard to get without low-level APIs, keeping mock for safety
            self.networkIn = Double.random(in: 0.1...5.0) 
            self.networkOut = Double.random(in: 0.1...2.0)
            
            // Update History
            if self.cpuHistory.count >= 10 { self.cpuHistory.removeFirst() }
            self.cpuHistory.append(self.cpuUsage)
            
            if self.ramHistory.count >= 10 { self.ramHistory.removeFirst() }
            self.ramHistory.append(self.ramUsage)
        }
    }
    
    func getMemoryUsage() -> Double {
        // Rough estimate of memory pressure
        var size: mach_msg_type_number_t = UInt32(MemoryLayout<vm_statistics64_data_t>.size / MemoryLayout<integer_t>.size)
        var hostInfo = vm_statistics64_data_t()
        
        let result = withUnsafeMutablePointer(to: &hostInfo) {
            $0.withMemoryRebound(to: integer_t.self, capacity: Int(size)) {
                host_statistics64(mach_host_self(), HOST_VM_INFO, $0, &size)
            }
        }
        
        if result == KERN_SUCCESS {
            let active = Double(hostInfo.active_count) * Double(vm_page_size)
            let wire = Double(hostInfo.wire_count) * Double(vm_page_size)
            let total = Double(ProcessInfo.processInfo.physicalMemory)
            
            let used = active + wire
            return used / total
        }
        
        return 0.45 // Fallback
    }

    @MainActor
    func updateDiskStats() {
        let fileURL = URL(fileURLWithPath: "/")
        do {
            let values = try fileURL.resourceValues(forKeys: [.volumeAvailableCapacityKey, .volumeTotalCapacityKey])
            if let available = values.volumeAvailableCapacity, let _ = values.volumeTotalCapacity {
                let freeGB = Double(available) / 1_000_000_000
                self.freeDiskSpace = String(format: "%.0f GB Free", freeGB)
                self.totalDiskSpace = "Macintosh HD" // Name
                
                // rudimentary health check
                self.diskHealth = freeGB > 20 ? "Good" : "Low Space"
            }
        } catch {
            print("Error reading disk stats: \(error)")
        }
    }
    
    func stopMonitoring() {
        timer?.cancel()
    }
}
