import Foundation
import Vision
import AppKit

enum ImageCategory {
    case screenshot
    case photo
    case meme
    case document
    case unknown
}

class VisionService {
    static let shared = VisionService()
    
    // Feature Print for Similarity
    func computeFeaturePrint(for url: URL) async throws -> VNFeaturePrintObservation? {
        guard let image = NSImage(contentsOf: url),
              let cgImage = image.cgImage(forProposedRect: nil, context: nil, hints: nil) else {
            return nil
        }
        
        let request = VNGenerateImageFeaturePrintRequest()
        request.revision = VNGenerateImageFeaturePrintRequestRevision1
        
        let handler = VNImageRequestHandler(cgImage: cgImage, options: [:])
        try handler.perform([request])
        
        return request.results?.first as? VNFeaturePrintObservation
    }
    
    // Similarity Score (0.0 to 1.0, lower is more similar)
    func computeDistance(between observation1: VNFeaturePrintObservation, and observation2: VNFeaturePrintObservation) -> Float {
        var distance: Float = 0
        try? observation1.computeDistance(&distance, to: observation2)
        return distance
    }
    
    // Basic Classification Heuristics
    func classifyImage(url: URL) -> ImageCategory {
        guard let image = NSImage(contentsOf: url) else { return .unknown }
        
        // Screenshot Detection (Heuristic: Aspect Ratio + PNG)
        if url.pathExtension.lowercased() == "png" {
            let ratio = image.size.width / image.size.height
            // Common screen ratios (16:9, 16:10, etc.)
            if (1.5...2.5).contains(ratio) || (0.4...0.7).contains(ratio) {
                return .screenshot
            }
        }
        
        // Text Density Check (Meme/Document) - Simplified
        // Real impl would use VNRecognizeTextRequest
        
        return .photo
    }
    
    // Group images by similarity
    func groupSimilarImages(urls: [URL]) async -> [[URL]] {
        var prints: [URL: VNFeaturePrintObservation] = [:]
        
        // 1. Generate Prints
        for url in urls {
            if let print = try? await computeFeaturePrint(for: url) {
                prints[url] = print
            }
        }
        
        // 2. Cluster
        var groups: [[URL]] = []
        var visited: Set<URL> = []
        let threshold: Float = 10.0 // Distance threshold
        
        let sortedURLs = prints.keys.sorted { $0.path < $1.path }
        
        for url in sortedURLs {
            if visited.contains(url) { continue }
            
            var currentGroup = [url]
            visited.insert(url)
            
            guard let rootPrint = prints[url] else { continue }
            
            for otherURL in sortedURLs {
                if visited.contains(otherURL) { continue }
                
                if let otherPrint = prints[otherURL] {
                    let dist = computeDistance(between: rootPrint, and: otherPrint)
                    if dist < threshold {
                        currentGroup.append(otherURL)
                        visited.insert(otherURL)
                    }
                }
            }
            
            if currentGroup.count > 1 {
                groups.append(currentGroup)
            }
        }
        
        return groups
    }
}
