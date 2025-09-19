# Makefile for SystemCleaner project

# Variables
SWIFT = swift
BUILD_DIR = build
SRC_DIR = SystemCleaner
SHARED_DIR = Shared
HELPER_DIR = PrivilegedHelper

# Default target
all: build

# Build the main application
build:
	$(SWIFT) build --configuration release
	mkdir -p $(BUILD_DIR)
	cp -f .build/release/SystemCleaner $(BUILD_DIR)/

# Build for debugging
debug:
	$(SWIFT) build --configuration debug
	mkdir -p $(BUILD_DIR)
	cp -f .build/debug/SystemCleaner $(BUILD_DIR)/

# Clean build artifacts
clean:
	$(SWIFT) package clean
	rm -rf $(BUILD_DIR)

# Install the application
install: build
	cp -f $(BUILD_DIR)/SystemCleaner /usr/local/bin/

# Uninstall the application
uninstall:
	rm -f /usr/local/bin/SystemCleaner

# Run tests
test:
	$(SWIFT) test

# Help
help:
	@echo "Available targets:"
	@echo "  all       - Build the project (default)"
	@echo "  build     - Build the project in release mode"
	@echo "  debug     - Build the project in debug mode"
	@echo "  clean     - Clean build artifacts"
	@echo "  install   - Install the application to /usr/local/bin"
	@echo "  uninstall - Uninstall the application from /usr/local/bin"
	@echo "  test      - Run tests"
	@echo "  help      - Show this help message"

.PHONY: all build debug clean install uninstall test help