import Foundation
import Security

class SystemOperations {

    // MARK: - Authorization Methods
    static func requestAdminPrivileges() -> Bool {
        var authRef: AuthorizationRef?
        let status = AuthorizationCreate(nil, nil, [], &authRef)

        guard status == errAuthorizationSuccess, let authRef = authRef else {
            return false
        }

        // Define the rights needed
        let rightName = kAuthorizationRightExecute
        var result = false

        rightName.withCString { cString in
            var right = AuthorizationItem(name: cString, valueLength: 0, value: nil, flags: 0)
            withUnsafeMutablePointer(to: &right) { rightPointer in
                var rights = AuthorizationRights(count: 1, items: rightPointer)

                // Request authorization
                let status = AuthorizationCopyRights(authRef, &rights, nil, [], nil)

                result = status == errAuthorizationSuccess
            }
        }

        AuthorizationFree(authRef, [])
        return result
    }

    // MARK: - File Operations
    static func removeFile(at path: String) -> Bool {
        let fileManager = FileManager.default

        // Validate path - prevent dangerous operations
        if path.hasPrefix("/System") || path.hasPrefix("/usr/bin") || path.hasPrefix("/sbin") {
            print("Error: Cannot remove system critical files")
            return false
        }

        do {
            try fileManager.removeItem(atPath: path)
            return true
        } catch {
            print("Error removing file: \(error)")
            return false
        }
    }

    static func moveFileToTrash(at path: String) -> Bool {
        let fileURL = URL(fileURLWithPath: path)

        do {
            try FileManager.default.trashItem(at: fileURL, resultingItemURL: nil)
            return true
        } catch {
            print("Error moving file to trash: \(error)")
            return false
        }
    }

    // MARK: - Directory Operations
    static func cleanDirectory(at path: String, keepStructure: Bool = false) -> Bool {
        let fileManager = FileManager.default

        guard fileManager.fileExists(atPath: path) else {
            print("Directory not found: \(path)")
            return false
        }

        do {
            let contents = try fileManager.contentsOfDirectory(atPath: path)
            for item in contents {
                let itemPath = "\(path)/\(item)"
                if keepStructure && fileManager.isDirectory(atPath: itemPath) {
                    continue
                }
                try fileManager.removeItem(atPath: itemPath)
            }
            return true
        } catch {
            print("Error cleaning directory: \(error)")
            return false
        }
    }

    // MARK: - Utility Methods
    static func isDirectory(atPath path: String) -> Bool {
        var isDirectory: ObjCBool = false
        let fileManager = FileManager.default
        let exists = fileManager.fileExists(atPath: path, isDirectory: &isDirectory)
        return exists && isDirectory.boolValue
    }

    static func getFileSize(at path: String) -> Int64? {
        let fileManager = FileManager.default

        do {
            let attributes = try fileManager.attributesOfItem(atPath: path)
            return attributes[.size] as? Int64
        } catch {
            print("Error getting file size: \(error)")
            return nil
        }
    }
}

// MARK: - FileManager Extensions
extension FileManager {
    func isDirectory(atPath path: String) -> Bool {
        var isDirectory: ObjCBool = false
        let exists = fileExists(atPath: path, isDirectory: &isDirectory)
        return exists && isDirectory.boolValue
    }
}