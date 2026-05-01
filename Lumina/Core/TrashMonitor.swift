import Foundation
import Combine

class TrashMonitor: ObservableObject {
    @Published var foundLeftovers: Bool = false
    @Published var appName: String = ""
    
    private var fileDescriptor: CInt?
    private var source: DispatchSourceFileSystemObject?
    
    init() {
        startMonitoring()
    }
    
    func startMonitoring() {
        let trashURL = FileManager.default.urls(for: .trashDirectory, in: .userDomainMask).first!
        let path = trashURL.path
        
        // Open the directory
        fileDescriptor = open(path, O_EVTONLY)
        
        guard let fd = fileDescriptor else { return }
        
        // Create dispatch source
        source = DispatchSource.makeFileSystemObjectSource(fileDescriptor: fd, eventMask: .write, queue: .main)
        
        source?.setEventHandler { [weak self] in
            // Basic debounce or check logic would go here
            // For prototype: Simulate finding leftovers
            self?.simulateDetection()
        }
        
        source?.resume()
    }
    
    func simulateDetection() {
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            self.appName = "Slack.app"
            self.foundLeftovers = true
        }
    }
    
    deinit {
        source?.cancel()
        if let fd = fileDescriptor {
            close(fd)
        }
    }
}
