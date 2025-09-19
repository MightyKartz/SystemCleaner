import Foundation

class SystemAnalyzer {

    func analyzeDiskUsage() -> [DirectoryInfo] {
        var directories: [DirectoryInfo] = []

        // User directories analysis
        let userPaths = [
            ("~/Library/Caches", "User Cache Files"),
            ("~/Library/Logs", "User Log Files"),
            ("~/Downloads", "Downloaded Files")
        ]

        for (path, description) in userPaths {
            let expandedPath = (path as NSString).expandingTildeInPath
            if let size = getDirectorySize(at: expandedPath) {
                directories.append(DirectoryInfo(
                    path: expandedPath,
                    description: description,
                    size: size,
                    isSystem: false
                ))
            }
        }

        // System directories (require privileges)
        let systemPaths = [
            ("/private/var/log", "System Logs"),
            ("/private/tmp", "Temporary Files"),
            ("/private/var/db", "System Databases")
        ]

        for (path, description) in systemPaths {
            if let size = getDirectorySize(at: path) {
                directories.append(DirectoryInfo(
                    path: path,
                    description: description,
                    size: size,
                    isSystem: true
                ))
            }
        }

        return directories.sorted { $0.size > $1.size }
    }

    private func getDirectorySize(at path: String) -> Int64? {
        let task = Process()
        task.executableURL = URL(fileURLWithPath: "/usr/bin/du")
        task.arguments = ["-sk", path]

        let pipe = Pipe()
        task.standardOutput = pipe

        do {
            try task.run()
            task.waitUntilExit()

            if task.terminationStatus == 0 {
                let data = pipe.fileHandleForReading.readDataToEndOfFile()
                if let output = String(data: data, encoding: .utf8) {
                    let components = output.components(separatedBy: "\t")
                    if let sizeInKBString = components.first,
                       let sizeInKB = Int64(sizeInKBString) {
                        return sizeInKB * 1024  // Convert to bytes
                    }
                }
            }
        } catch {
            print("Error getting directory size: \(error)")
        }

        return nil
    }
}

struct DirectoryInfo {
    let path: String
    let description: String
    let size: Int64
    let isSystem: Bool

    var sizeFormatted: String {
        return formatBytes(size)
    }

    private func formatBytes(_ bytes: Int64) -> String {
        let sizes = ["B", "KB", "MB", "GB", "TB"]
        var size = Double(bytes)
        var index = 0

        while size >= 1024 && index < sizes.count - 1 {
            size /= 1024
            index += 1
        }

        return String(format: "%.1f %@", size, sizes[index])
    }
}