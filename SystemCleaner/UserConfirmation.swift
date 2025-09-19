import Foundation

class UserConfirmation {
    /// Prompt user for confirmation with details about the operation
    static func confirmOperation(_ operation: String, details: [String]) -> Bool {
        print("\n=== CONFIRM OPERATION ===")
        print("Operation: \(operation)")
        print("\nDetails:")
        for detail in details {
            print("  - \(detail)")
        }

        print("\nAre you sure you want to proceed? (y/N): ", terminator: "")

        let input = readLine()?.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() ?? "n"

        return input == "y" || input == "yes"
    }

    /// Prompt user for confirmation with a simple yes/no question
    static func confirm(_ question: String) -> Bool {
        print("\n\(question) (y/N): ", terminator: "")

        let input = readLine()?.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() ?? "n"

        return input == "y" || input == "yes"
    }

    /// Prompt user for confirmation with detailed information about files to be deleted
    static func confirmDeletion(of paths: [String], operationType: String) -> Bool {
        guard !paths.isEmpty else {
            print("No files to \(operationType.lowercased()).")
            return true
        }

        print("\n=== CONFIRM \(operationType.uppercased()) ===")
        print("The following files will be \(operationType.lowercased()):")

        for path in paths {
            print("  - \(path)")
        }

        print("\nTotal files: \(paths.count)")

        // Calculate total size if possible
        let totalSize = calculateTotalSize(of: paths)
        if totalSize > 0 {
            print("Total size: \(formatBytes(totalSize))")
        }

        print("\nAre you sure you want to proceed? (y/N): ", terminator: "")

        let input = readLine()?.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() ?? "n"

        return input == "y" || input == "yes"
    }

    /// Calculate total size of files
    private static func calculateTotalSize(of paths: [String]) -> Int64 {
        let fileManager = FileManager.default
        var totalSize: Int64 = 0

        for path in paths {
            let expandedPath = (path as NSString).expandingTildeInPath

            if fileManager.fileExists(atPath: expandedPath) {
                do {
                    let attributes = try fileManager.attributesOfItem(atPath: expandedPath)
                    if let fileSize = attributes[.size] as? Int64 {
                        totalSize += fileSize
                    }
                } catch {
                    Logger.shared.warning("Could not get size for file: \(expandedPath)")
                }
            }
        }

        return totalSize
    }

    /// Format bytes into human-readable string
    private static func formatBytes(_ bytes: Int64) -> String {
        let sizes = ["B", "KB", "MB", "GB", "TB"]
        var size = Double(bytes)
        var index = 0

        while size >= 1024 && index < sizes.count - 1 {
            size /= 1024
            index += 1
        }

        return String(format: "%.1f %@", size, sizes[index])
    }

    /// Prompt user for admin password if needed
    static func requestAdminPassword() -> String? {
        print("\n=== ADMINISTRATOR PRIVILEGES REQUIRED ===")
        print("This operation requires administrator privileges.")
        print("Please enter your password: ", terminator: "")

        // Note: In a real application, you would use a secure method to get the password
        // This is just for demonstration purposes
        let password = readLine()?.trimmingCharacters(in: .whitespacesAndNewlines)

        return password
    }

    /// Show warning message and confirm user understands the risks
    static func confirmDangerousOperation(_ operation: String, risks: [String]) -> Bool {
        print("\n=== WARNING: DANGEROUS OPERATION ===")
        print("Operation: \(operation)")
        print("\nRisks:")
        for risk in risks {
            print("  ⚠️  \(risk)")
        }

        print("\nThis operation could cause system instability or data loss.")
        print("Only proceed if you understand the risks and have a backup.")

        print("\nDo you want to proceed? (type 'YES' to confirm): ", terminator: "")

        let input = readLine()?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""

        return input == "YES"
    }
}