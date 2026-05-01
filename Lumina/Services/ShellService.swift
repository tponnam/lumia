import Foundation

enum ShellError: Error {
    case commandNotFound
    case outputParsingFailed
    case permissionDenied
    case generic(String)
}

struct ShellService {
    static let shared = ShellService()
    
    @discardableResult
    func run(_ command: String, arguments: [String] = []) async throws -> String {
        return try await withCheckedThrowingContinuation { continuation in
            let task = Process()
            let pipe = Pipe()
            let errorPipe = Pipe()
            
            // Safe environment
            var env = ProcessInfo.processInfo.environment
            env["PATH"] = "/usr/local/bin:/usr/bin:/bin:/opt/homebrew/bin"
            task.environment = env
            
            task.standardOutput = pipe
            task.standardError = errorPipe
            task.executableURL = URL(fileURLWithPath: "/bin/zsh")
            task.arguments = ["-c", command]
            
            do {
                try task.run()
                task.waitUntilExit()
                
                let data = pipe.fileHandleForReading.readDataToEndOfFile()
                let output = String(data: data, encoding: .utf8)?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
                
                if task.terminationStatus == 0 {
                    continuation.resume(returning: output)
                } else {
                    let errorData = errorPipe.fileHandleForReading.readDataToEndOfFile()
                    let errorOutput = String(data: errorData, encoding: .utf8) ?? "Unknown Error"
                    continuation.resume(throwing: ShellError.generic("Command failed: \(errorOutput)"))
                }
            } catch {
                continuation.resume(throwing: ShellError.generic(error.localizedDescription))
            }
        }
    }
    
    func checkDependency(_ name: String) async -> Bool {
        do {
            let path = try await run("which \(name)")
            return !path.isEmpty
        } catch {
            return false
        }
    }
}
