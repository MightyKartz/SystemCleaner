import Foundation

class SafetyChecker {
    private let fileManager = FileManager.default

    // List of critical system paths that should never be deleted
    private let criticalSystemPaths = [
        "/System",
        "/usr",
        "/bin",
        "/sbin",
        "/Applications",
        "/Library",
        "/etc",
        "/var",
        "/private",
        "/cores",
        "/dev",
        "/net",
        "/Volumes",
        "/tmp",  // Even though this is temporary, we handle it separately
        "/var/tmp"  // Same as above
    ]

    // List of protected user paths
    private let protectedUserPaths = [
        "~/Desktop",
        "~/Documents",
        "~/Downloads",
        "~/Movies",
        "~/Music",
        "~/Pictures",
        "~/Public"
    ]

    // File extensions that are potentially dangerous to delete
    private let dangerousExtensions = [
        ".dylib", ".framework", ".kext", ".plugin", ".bundle", ".prefPane"
    ]

    /// Check if a path is safe to delete
    func isPathSafeToDelete(_ path: String) -> Bool {
        let expandedPath = (path as NSString).expandingTildeInPath
        let absolutePath = URL(fileURLWithPath: expandedPath).resolvingSymlinksInPath().path

        // Check if path is critical system path
        for criticalPath in criticalSystemPaths {
            if absolutePath.hasPrefix(criticalPath) && absolutePath != "/tmp" && absolutePath != "/var/tmp" {
                Logger.shared.warning("Path is a critical system path and cannot be deleted: \(absolutePath)")
                return false
            }
        }

        // Check if path is protected user path
        for protectedPath in protectedUserPaths {
            let expandedProtectedPath = (protectedPath as NSString).expandingTildeInPath
            if absolutePath == expandedProtectedPath {
                Logger.shared.warning("Path is a protected user path and cannot be deleted: \(absolutePath)")
                return false
            }
        }

        // Check if file has dangerous extension
        let fileExtension = (absolutePath as NSString).pathExtension
        if dangerousExtensions.contains(".\(fileExtension)") {
            Logger.shared.warning("File has a potentially dangerous extension: \(absolutePath)")
            return false
        }

        // Check if path contains important system files
        if isPathContainingSystemFiles(absolutePath) {
            Logger.shared.warning("Path contains important system files and cannot be deleted: \(absolutePath)")
            return false
        }

        Logger.shared.info("Path is safe to delete: \(absolutePath)")
        return true
    }

    /// Check if a directory contains important system files
    private func isPathContainingSystemFiles(_ path: String) -> Bool {
        // Don't check contents of these directories as they're expected to contain system files
        let skipContentCheckPaths = [
            "/System", "/usr", "/Library", "/Applications"
        ]

        for skipPath in skipContentCheckPaths {
            if path.hasPrefix(skipPath) {
                return false
            }
        }

        // Check if directory exists
        var isDirectory: ObjCBool = false
        guard fileManager.fileExists(atPath: path, isDirectory: &isDirectory) && isDirectory.boolValue else {
            return false
        }

        do {
            let contents = try fileManager.contentsOfDirectory(atPath: path)

            // Check each item in the directory
            for item in contents {
                let itemPath = "\(path)/\(item)"

                // Check if item is in critical system paths
                for criticalPath in criticalSystemPaths {
                    if itemPath.hasPrefix(criticalPath) {
                        return true
                    }
                }

                // Check if item has dangerous extension
                let fileExtension = (itemPath as NSString).pathExtension
                if dangerousExtensions.contains(".\(fileExtension)") {
                    return true
                }
            }
        } catch {
            Logger.shared.warning("Could not check contents of directory: \(path) - \(error.localizedDescription)")
            // If we can't check, err on the side of caution
            return true
        }

        return false
    }

    /// Check if a path requires administrator privileges to delete
    func requiresAdminPrivileges(_ path: String) -> Bool {
        let expandedPath = (path as NSString).expandingTildeInPath
        let absolutePath = URL(fileURLWithPath: expandedPath).resolvingSymlinksInPath().path

        // System paths typically require admin privileges
        let systemPaths = [
            "/System", "/usr", "/bin", "/sbin", "/Library", "/etc", "/var", "/private"
        ]

        for systemPath in systemPaths {
            if absolutePath.hasPrefix(systemPath) {
                Logger.shared.info("Path requires admin privileges: \(absolutePath)")
                return true
            }
        }

        // Check actual file permissions
        do {
            let fileAttributes = try fileManager.attributesOfItem(atPath: absolutePath)
            if let fileOwner = fileAttributes[.ownerAccountName] as? String {
                if fileOwner != NSUserName() {
                    Logger.shared.info("File owned by different user, requires admin privileges: \(absolutePath)")
                    return true
                }
            }
        } catch {
            Logger.shared.warning("Could not get file attributes for: \(absolutePath) - \(error.localizedDescription)")
        }

        return false
    }

    /// Validate a list of paths for safety
    func validatePaths(_ paths: [String]) -> ValidationResult {
        var safePaths: [String] = []
        var unsafePaths: [String] = []
        var adminRequiredPaths: [String] = []

        for path in paths {
            let expandedPath = (path as NSString).expandingTildeInPath

            if isPathSafeToDelete(expandedPath) {
                safePaths.append(expandedPath)
                if requiresAdminPrivileges(expandedPath) {
                    adminRequiredPaths.append(expandedPath)
                }
            } else {
                unsafePaths.append(expandedPath)
            }
        }

        return ValidationResult(
            safePaths: safePaths,
            unsafePaths: unsafePaths,
            adminRequiredPaths: adminRequiredPaths
        )
    }
}

struct ValidationResult {
    let safePaths: [String]
    let unsafePaths: [String]
    let adminRequiredPaths: [String]

    var isAllSafe: Bool {
        return unsafePaths.isEmpty
    }

    var requiresAdmin: Bool {
        return !adminRequiredPaths.isEmpty
    }
}