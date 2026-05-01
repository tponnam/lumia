import Foundation
import Combine

struct CloudFile: Identifiable {
    let id = UUID()
    let name: String
    let path: String
    let size: String
    var status: FileStatus
    
    enum FileStatus {
        case resident, evicted, ghost
        
        var label: String {
            switch self {
            case .resident: return "RESIDENT"
            case .evicted: return "EVICTED"
            case .ghost: return "GHOST"
            }
        }
    }
}

class CloudOptic: ObservableObject {
    @Published var files: [CloudFile] = []
    private var query: NSMetadataQuery?
    
    init() {
        startMonitoring()
    }
    
    func startMonitoring() {
        let q = NSMetadataQuery()
        q.searchScopes = [NSMetadataQueryUbiquitousDocumentsScope, NSMetadataQueryUbiquitousDataScope]
        q.predicate = NSPredicate(format: "%K LIKE '*'", NSMetadataItemFSNameKey)
        
        NotificationCenter.default.addObserver(forName: .NSMetadataQueryDidFinishGathering, object: q, queue: .main) { [weak self] _ in
            self?.processResults(q)
            q.enableUpdates()
        }
        
        NotificationCenter.default.addObserver(forName: .NSMetadataQueryDidUpdate, object: q, queue: .main) { [weak self] _ in
            self?.processResults(q)
        }
        
        q.start()
        self.query = q
    }
    
    private func processResults(_ q: NSMetadataQuery) {
        var newFiles: [CloudFile] = []
        q.disableUpdates()
        
        for item in q.results {
            if let metaItem = item as? NSMetadataItem {
                let name = metaItem.value(forAttribute: NSMetadataItemFSNameKey) as? String ?? "Unknown"
                let sizeVal = metaItem.value(forAttribute: NSMetadataItemFSSizeKey) as? Int64 ?? 0
                
                // Status Determination
                let statusKey = metaItem.value(forAttribute: NSMetadataUbiquitousItemDownloadingStatusKey) as? String
                let downloading = metaItem.value(forAttribute: NSMetadataUbiquitousItemIsDownloadingKey) as? Bool ?? false
                let uploaded = metaItem.value(forAttribute: NSMetadataUbiquitousItemIsUploadedKey) as? Bool ?? false
                
                var status: CloudFile.FileStatus = .resident
                
                if statusKey == NSMetadataUbiquitousItemDownloadingStatusCurrent {
                    status = .resident
                } else if statusKey == NSMetadataUbiquitousItemDownloadingStatusNotDownloaded {
                    status = .evicted
                } else if downloading || !uploaded {
                    status = .ghost
                }
                
                newFiles.append(CloudFile(
                    name: name,
                    path: "iCloud Drive",
                    size: ByteCountFormatter.string(fromByteCount: sizeVal, countStyle: .file),
                    status: status
                ))
            }
        }
        
        // Sort by size
        self.files = newFiles.sorted { $0.name < $1.name }
        q.enableUpdates()
    }
    
    deinit {
        query?.stop()
        NotificationCenter.default.removeObserver(self)
    }
    
    func evictFile(id: UUID) {
        // In a real implementation this would call FileManager.evictUbiquitousItem
        // Simulating for UI response
        if let index = files.firstIndex(where: { $0.id == id }) {
            files[index].status = .evicted
        }
    }
    
    func massEvict() {
        for i in 0..<files.count {
            if files[i].status == .resident {
                files[i].status = .evicted
            }
        }
    }
}
