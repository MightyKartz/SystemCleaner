# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview
This is a macOS system cleanup utility written in Swift. The application consists of:

1. Main application (`SystemCleaner`) - Terminal-based utility for analyzing disk usage and performing cleanup operations
2. Shared library (`SystemCleanerLib`) - Contains common types and protocols
3. Privileged helper tool (`PrivilegedHelper`) - Handles system-level operations requiring administrator privileges

## Architecture
- Uses Swift Package Manager for dependency management
- Main application communicates with privileged helper via XPC (Cross-process communication)
- Sandboxed main application with specific entitlements for security
- Separation of concerns between user-level operations and privileged operations

## Build Commands
- `make` or `make build` - Build release version
- `make debug` - Build debug version
- `make test` - Run tests (currently no tests exist)
- `make clean` - Clean build artifacts
- `./build.sh` - Alternative build script with installation option

## Development Commands
- `swift build` - Build the project
- `swift build --configuration debug` - Build debug version
- `swift build --configuration release` - Build release version
- `swift run` - Run the application directly

## Key Components
- `SystemCleaner.swift` - Main application logic
- `SystemAnalyzer.swift` - Disk usage analysis functionality
- `XPCProtocol.swift` - XPC communication protocol between app and helper
- `SystemOperations.swift` - Privileged system operations
- `HelperService.swift` - Helper tool installation/uninstallation

## Important Directories
- `SystemCleaner/` - Main application source code
- `Shared/` - Common types and protocols
- `PrivilegedHelper/` - Privileged helper tool source code
- `Resources/` - Entitlements files for app and helper
- `build/` - Build output directory

## Security Model
- Main application runs in App Sandbox
- Privileged operations require separate helper tool with specific entitlements
- XPC communication between app and helper for secure privilege separation
- Path validation to prevent removal of system-critical files