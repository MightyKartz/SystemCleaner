import Foundation

class AppUninstaller {
    private let fileManager = FileManager.default

    func uninstallApplication(at path: String) -> Result<Bool, SystemCleanerError> {
        // Validate input
        guard path.hasSuffix(".app") else {
            return .failure(.invalidApplicationPath(path))
        }

        guard fileManager.fileExists(atPath: path) else {
            return .failure(.fileNotFound(path))
        }

        Logger.shared.info("Starting uninstallation of application at: \(path)")

        // Get app name for finding associated files
        let appName = (path as NSString).lastPathComponent.replacingOccurrences(of: ".app", with: "")

        // Perform uninstallation steps
        do {
            // 1. Move main app to trash
            try moveAppToTrash(at: path)

            // 2. Clean up associated files
            try cleanupAssociatedFiles(for: appName)

            // 3. Clean up preferences
            try cleanupPreferences(for: appName)

            Logger.shared.info("Successfully uninstalled application: \(appName)")
            return .success(true)
        } catch {
            if let systemCleanerError = error as? SystemCleanerError {
                return .failure(systemCleanerError)
            } else {
                return .failure(.systemOperationFailed("Uninstall application: \(error.localizedDescription)"))
            }
        }
    }

    private func moveAppToTrash(at path: String) throws {
        let appURL = URL(fileURLWithPath: path)

        do {
            try fileManager.trashItem(at: appURL, resultingItemURL: nil)
            Logger.shared.info("Moved application to trash: \(path)")
        } catch {
            Logger.shared.error("Failed to move application to trash: \(error.localizedDescription)")
            throw SystemCleanerError.systemOperationFailed("Move to trash: \(path)")
        }
    }

    private func cleanupAssociatedFiles(for appName: String) throws {
        // Common locations for application support files
        let supportLocations = [
            "~/Library/Application Support/\(appName)",
            "~/Library/Caches/\(appName)",
            "~/Library/Caches/com.\(appName)",
            "~/Library/Caches/com.*.\(appName)",
            "~/Library/Containers/\(appName)",
            "~/Library/Containers/com.\(appName)",
            "~/Library/Containers/com.*.\(appName)",
            "~/Library/Saved Application State/com.\(appName).savedState",
            "~/Library/WebKit/com.\(appName)"
        ]

        for location in supportLocations {
            let expandedPath = (location as NSString).expandingTildeInPath

            // Handle wildcard patterns
            if location.contains("*") {
                try cleanupWildcardPath(expandedPath)
            } else if fileManager.fileExists(atPath: expandedPath) {
                try removeItemAtPath(expandedPath)
            }
        }
    }

    private func cleanupWildcardPath(_ pattern: String) throws {
        // Simple wildcard handling for common patterns
        let components = pattern.split(separator: "*")
        if components.count == 2 {
            let prefix = String(components[0])
            let suffix = String(components[1])

            // Get parent directory
            let parentDir = (prefix as NSString).deletingLastPathComponent
            if fileManager.fileExists(atPath: parentDir) {
                let contents = try fileManager.contentsOfDirectory(atPath: parentDir)
                for item in contents {
                    if item.hasPrefix((prefix as NSString).lastPathComponent) && item.hasSuffix(suffix) {
                        let fullPath = "\(parentDir)/\(item)"
                        try removeItemAtPath(fullPath)
                    }
                }
            }
        }
    }

    private func cleanupPreferences(for appName: String) throws {
        let preferencesLocations = [
            "~/Library/Preferences/com.\(appName).plist",
            "~/Library/Preferences/com.*.\(appName).plist"
        ]

        for location in preferencesLocations {
            let expandedPath = (location as NSString).expandingTildeInPath

            // Handle wildcard patterns
            if location.contains("*") {
                try cleanupWildcardPath(expandedPath)
            } else if fileManager.fileExists(atPath: expandedPath) {
                try removeItemAtPath(expandedPath)
            }
        }
    }

    private func removeItemAtPath(_ path: String) throws {
        do {
            try fileManager.removeItem(atPath: path)
            Logger.shared.info("Removed item at path: \(path)")
        } catch {
            Logger.shared.warning("Failed to remove item at path: \(path) - \(error.localizedDescription)")
            // Don't throw error here as some files may be protected or already removed
        }
    }
}