import Foundation

class DiskScanner {
    static let shared = DiskScanner()
    
    enum FileCategory {
        case image, video, document, archive, other
    }
    
    func scanDirectory(at url: URL) -> [URL] {
        // Placeholder for recursive scan
        // In a real app, this would use FileManager.enumerator
        return []
    }
    
    func getFileCategory(url: URL) -> FileCategory {
        let ext = url.pathExtension.lowercased()
        switch ext {
        case "jpg", "png", "heic": return .image
        case "mov", "mp4": return .video
        case "zip", "rar": return .archive
        case "pdf", "docx": return .document
        default: return .other
        }
    }
}
