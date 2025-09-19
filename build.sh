#!/bin/bash

# Build script for SystemCleaner project

# Exit on any error
set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Print colored output
print_status() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Check if Swift is installed
if ! command -v swift &> /dev/null; then
    print_error "Swift is not installed. Please install Xcode or Swift toolchain."
    exit 1
fi

# Check if running on macOS
if [[ "$OSTYPE" != "darwin"* ]]; then
    print_error "This application only works on macOS."
    exit 1
fi

print_status "Building SystemCleaner project..."

# Create build directory
mkdir -p build

# Build the project
print_status "Building in release mode..."
swift build --configuration release

# Copy executable to build directory
print_status "Copying executable to build directory..."
cp -f .build/release/SystemCleaner build/

print_status "Build completed successfully!"
print_status "Executable is located at: build/SystemCleaner"

# Check if user wants to install
read -p "Do you want to install the application to /usr/local/bin? [y/N]: " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
    print_status "Installing SystemCleaner to /usr/local/bin..."

    # Create /usr/local/bin if it doesn't exist
    sudo mkdir -p /usr/local/bin

    # Copy executable
    sudo cp -f build/SystemCleaner /usr/local/bin/

    # Make executable
    sudo chmod +x /usr/local/bin/SystemCleaner

    print_status "SystemCleaner installed successfully!"
    print_status "You can now run it using: SystemCleaner"
fi

print_status "Build process finished."