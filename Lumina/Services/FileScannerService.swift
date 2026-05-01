import Foundation
import CryptoKit
import Combine

struct DuplicateGroup: Identifiable {
    let id = UUID()
    let hash: String
    let fileSize: Int64
    var files: [URL]
    
    var formattedSize: String {
        ByteCountFormatter.string(fromByteCount: fileSize, countStyle: .file)
    }
    
    var fileType: FileScannerService.FileType {
        // Infer from first file
        guard let url = files.first else { return .other }
        return FileScannerService.classifyType(for: url)
    }
}


struct MediaGroup: Identifiable {
    let id = UUID()
    let type: MediaType
    let files: [URL]
    
    enum MediaType {
        case burst
        case screenshot
        case largeVideo
    }
}

class FileScannerService: ObservableObject {
    
    enum FileType {
        case photo, video, audio, document, other
    }
    
    @Published var duplicates: [DuplicateGroup] = []
    @Published var mediaGroups: [MediaGroup] = []
    
    static func classifyType(for url: URL) -> FileType {
        let ext = url.pathExtension.lowercased()
        
        switch ext {
        case "jpg", "jpeg", "png", "heic", "gif", "tiff", "webp": return .photo
        case "mp4", "mov", "m4v", "avi", "mkv", "webm": return .video
        case "mp3", "wav", "m4a", "aac", "flac", "aiff": return .audio
        case "pdf", "doc", "docx", "txt", "rtf", "pages", "xls", "xlsx", "numbers", "ppt", "pptx", "key": return .document
        default: return .other
        }
    }
    
    @Published var isScanning = false
    @Published var progress: Double = 0.0
    @Published var statusMessage: String = "Idle"
    
    private var cancellables = Set<AnyCancellable>()
    
    // Scan a directory for duplicates
    func scanDirectory(_ url: URL) {
        guard url.startAccessingSecurityScopedResource() else {
            self.statusMessage = "Permission Denied"
            return
        }
        
        defer { url.stopAccessingSecurityScopedResource() }
        
        self.isScanning = true
        self.duplicates = []
        self.progress = 0.0
        self.statusMessage = "Scanning..."
        
        Task.detached(priority: .userInitiated) {
            let groups = await self.findDuplicates(in: url)
            
            await MainActor.run {
                self.duplicates = groups
                self.isScanning = false
                self.statusMessage = "Found \(groups.count) sets of duplicates."
            }
        }
    }
    

    
    // Scan a directory for Media (Vision AI)
    func scanMedia(_ url: URL) {
        guard url.startAccessingSecurityScopedResource() else {
            self.statusMessage = "Permission Denied"
            return
        }
        
        defer { url.stopAccessingSecurityScopedResource() }
        
        self.isScanning = true
        self.mediaGroups = []
        self.progress = 0.0
        self.statusMessage = "Analyzing Media..."
        
        Task.detached(priority: .userInitiated) {
            let groups = await self.analyzeMedia(in: url)
            
            await MainActor.run {
                self.mediaGroups = groups
                self.isScanning = false
                self.statusMessage = "Analysis Complete."
            }
        }
    }
    
    private func analyzeMedia(in directory: URL) async -> [MediaGroup] {
        let fileManager = FileManager.default
        var images: [URL] = []
        var screenshots: [URL] = []
        var largeVideos: [URL] = []
        
        // 1. Enumeration
        if let enumerator = fileManager.enumerator(at: directory, includingPropertiesForKeys: [.fileSizeKey, .contentTypeKey], options: [.skipsHiddenFiles, .skipsPackageDescendants]) {
            for case let fileURL as URL in enumerator {
                guard let resources = try? fileURL.resourceValues(forKeys: [.contentTypeKey, .fileSizeKey]),
                      let type = resources.contentType else { continue }
                
                if type.conforms(to: .image) {
                    images.append(fileURL)
                    
                    // Simple Screenshot Check (Filename/Ext fallback if Vision fails or for speed)
                    if fileURL.lastPathComponent.contains("Screenshot") || fileURL.lastPathComponent.contains("Screen Shot") {
                        screenshots.append(fileURL)
                    }
                } else if type.conforms(to: .movie) {
                    if let size = resources.fileSize, size > 500 * 1024 * 1024 { // > 500MB
                        largeVideos.append(fileURL)
                    }
                }
            }
        }
        
        var groups: [MediaGroup] = []
        
        // 2. Vision Analysis for Similar Photos (Bursts)
        // Only run on a subset to prevent explosion
        let candidates = Array(images.prefix(50)) // Limit for demo speed
        let similarSets = await VisionService.shared.groupSimilarImages(urls: candidates)
        
        for set in similarSets {
            groups.append(MediaGroup(type: .burst, files: set))
        }
        
        if !screenshots.isEmpty {
            groups.append(MediaGroup(type: .screenshot, files: screenshots))
        }
        
        if !largeVideos.isEmpty {
             groups.append(MediaGroup(type: .largeVideo, files: largeVideos))
        }
        
        return groups
    }
    
    private func findDuplicates(in directory: URL) async -> [DuplicateGroup] {
        let fileManager = FileManager.default
        var filesBySize: [Int64: [URL]] = [:]
        
        // 1. Enumeration & Size Grouping
        if let enumerator = fileManager.enumerator(at: directory, includingPropertiesForKeys: [.fileSizeKey, .isDirectoryKey], options: [.skipsHiddenFiles, .skipsPackageDescendants]) {
            for case let fileURL as URL in enumerator {
                // Check if directory
                if let resourceValues = try? fileURL.resourceValues(forKeys: [.isDirectoryKey]), resourceValues.isDirectory == true {
                    continue
                }
                
                // Get size
                if let resourceValues = try? fileURL.resourceValues(forKeys: [.fileSizeKey]), let size = resourceValues.fileSize {
                    let size64 = Int64(size)
                    if size64 > 1024 { // Ignore tiny files < 1KB
                        filesBySize[size64, default: []].append(fileURL)
                    }
                }
            }
        }
        
        // Filter out unique sizes
        let potentialDuplicates = filesBySize.filter { $0.value.count > 1 }
        
        // 2. Hash Comparison
        var confirmedDuplicates: [DuplicateGroup] = []
        let totalGroups = Double(potentialDuplicates.count)
        var processed = 0.0
        
        for (size, urls) in potentialDuplicates {
            var filesByHash: [String: [URL]] = [:]
            
            for url in urls {
                if let hash = self.calculateFileHash(url: url) {
                    filesByHash[hash, default: []].append(url)
                }
            }
            
            for (hash, dupFiles) in filesByHash where dupFiles.count > 1 {
                confirmedDuplicates.append(DuplicateGroup(hash: hash, fileSize: size, files: dupFiles))
            }
            
            processed += 1
            let currentProgress = processed / totalGroups
            await MainActor.run {
                self.progress = currentProgress
            }
        }
        
        return confirmedDuplicates.sorted { $0.fileSize > $1.fileSize }
    }
    
    private func calculateFileHash(url: URL) -> String? {
        do {
            let data = try Data(contentsOf: url) // For huge files, we should stream, but keeping simple for now
            let hash = SHA256.hash(data: data)
            return hash.compactMap { String(format: "%02x", $0) }.joined()
        } catch {
            return nil
        }
    }
    
    func deleteFiles(_ urls: [URL]) {
        for url in urls {
            do {
                try FileManager.default.trashItem(at: url, resultingItemURL: nil)
                
                // Update Model
                DispatchQueue.main.async {
                    for i in 0..<self.duplicates.count {
                        self.duplicates[i].files.removeAll { $0 == url }
                    }
                    self.duplicates.removeAll { $0.files.count < 2 }
                }
            } catch {
                print("Failed to delete \(url): \(error)")
            }
        }
    }
}
