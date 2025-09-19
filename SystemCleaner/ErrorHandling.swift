import Foundation

enum SystemCleanerError: Error, LocalizedError {
    case invalidPath(String)
    case fileNotFound(String)
    case permissionDenied(String)
    case invalidApplicationPath(String)
    case systemOperationFailed(String)
    case helperToolNotInstalled
    case authorizationFailed

    var errorDescription: String? {
        switch self {
        case .invalidPath(let path):
            return "Invalid path: \(path)"
        case .fileNotFound(let path):
            return "File not found: \(path)"
        case .permissionDenied(let operation):
            return "Permission denied for operation: \(operation)"
        case .invalidApplicationPath(let path):
            return "Invalid application path: \(path)"
        case .systemOperationFailed(let operation):
            return "System operation failed: \(operation)"
        case .helperToolNotInstalled:
            return "Privileged helper tool is not installed"
        case .authorizationFailed:
            return "Failed to obtain required authorization"
        }
    }

    var failureReason: String? {
        switch self {
        case .invalidPath:
            return "The provided path is invalid"
        case .fileNotFound:
            return "The specified file or directory was not found"
        case .permissionDenied:
            return "Insufficient permissions to perform the operation"
        case .invalidApplicationPath:
            return "The path does not point to a valid application"
        case .systemOperationFailed:
            return "The system operation could not be completed"
        case .helperToolNotInstalled:
            return "The privileged helper tool is required but not installed"
        case .authorizationFailed:
            return "User authorization was denied or could not be obtained"
        }
    }

    var recoverySuggestion: String? {
        switch self {
        case .invalidPath:
            return "Please provide a valid file system path"
        case .fileNotFound:
            return "Please check that the file or directory exists"
        case .permissionDenied:
            return "Try running with elevated privileges or check file permissions"
        case .invalidApplicationPath:
            return "Please provide a path to a valid .app bundle"
        case .systemOperationFailed:
            return "Please check system logs for more details"
        case .helperToolNotInstalled:
            return "Please install the helper tool using the installation command"
        case .authorizationFailed:
            return "Please try again and grant the requested permissions"
        }
    }
}

class ErrorHandler {
    static func handle(_ error: Error, context: String = "") {
        Logger.shared.error("Error \(context): \(error.localizedDescription)")

        if let systemCleanerError = error as? SystemCleanerError {
            Logger.shared.error("Failure reason: \(systemCleanerError.failureReason ?? "Unknown")")
            if let recoverySuggestion = systemCleanerError.recoverySuggestion {
                Logger.shared.info("Recovery suggestion: \(recoverySuggestion)")
            }
        }
    }

    static func handleAndExit(_ error: Error, context: String = "") -> Never {
        handle(error, context: context)
        exit(1)
    }
}