import Foundation

// MARK: - Main Application Entry
func main() {
    let cleaner = SystemCleaner()

    // Parse command line arguments
    let arguments = CommandLine.arguments

    if arguments.count < 2 {
        printUsage()
        exit(1)
    }

    let command = arguments[1]

    switch command {
    case "analyze":
        cleaner.analyzeSystem()
    case "clean":
        let targets = Array(arguments.dropFirst(2))
        cleaner.performCleanup(targets: targets)
    case "uninstall":
        if arguments.count > 2 {
            cleaner.uninstallApplication(at: arguments[2])
        } else {
            print("Error: Application path required for uninstall")
        }
    default:
        printUsage()
    }
}

func printUsage() {
    print("SystemCleaner - macOS Terminal Cleanup Utility")
    print("Usage:")
    print("  SystemCleaner analyze               - Analyze disk usage")
    print("  SystemCleaner clean [targets]       - Clean specified targets")
    print("  SystemCleaner uninstall [app-path]  - Uninstall application")
    print("\nTargets:")
    print("  user-caches, system-logs, temp-files")
}

main()