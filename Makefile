# XMind Build Makefile
#
# Simple makefile for building XMind for different platforms
# Requires: JDK 1.8+, Maven 3.x

.PHONY: all macos clean help test install

# Default target
all: macos

# Build for macOS
macos:
	@echo "Building XMind for macOS..."
	@./build-macos.sh

# Build with clean
macos-clean:
	@echo "Clean build for macOS..."
	@./build-macos.sh --clean

# Fast build (skip tests)
macos-fast:
	@echo "Fast build for macOS (skipping tests)..."
	@./build-macos.sh --skip-tests

# Clean all build artifacts
clean:
	@echo "Cleaning build artifacts..."
	mvn clean
	rm -rf dist/

# Run tests
test:
	@echo "Running tests..."
	mvn test

# Install to /Applications (macOS)
install:
	@echo "Installing XMind to /Applications..."
	@APP=$$(find releng/org.xmind.cathy.product/target/products -name "XMind.app" -type d | grep macosx | head -n 1); \
	if [ -z "$$APP" ]; then \
		echo "Error: XMind.app not found. Please build first using 'make macos'"; \
		exit 1; \
	fi; \
	cp -R "$$APP" /Applications/ && \
	echo "XMind installed to /Applications/XMind.app"

# Create DMG installer
dmg:
	@echo "Creating DMG installer..."
	@APP=$$(find releng/org.xmind.cathy.product/target/products -name "XMind.app" -type d | grep macosx | head -n 1); \
	if [ -z "$$APP" ]; then \
		echo "Error: XMind.app not found. Please build first using 'make macos'"; \
		exit 1; \
	fi; \
	mkdir -p dist && \
	hdiutil create -volname "XMind" -srcfolder "$$APP" -ov -format UDZO dist/xmind-macos.dmg && \
	echo "DMG created: dist/xmind-macos.dmg"

# Check prerequisites
check:
	@echo "Checking prerequisites..."
	@command -v java >/dev/null 2>&1 || { echo "Error: Java not found"; exit 1; }
	@echo "Java: $$(java -version 2>&1 | head -n 1)"
	@command -v mvn >/dev/null 2>&1 || { echo "Error: Maven not found"; exit 1; }
	@echo "Maven: $$(mvn -version | grep "Apache Maven" | awk '{print $$3}')"
	@echo "All prerequisites satisfied ✓"

# Show help
help:
	@echo "XMind Build System"
	@echo ""
	@echo "Usage: make [target]"
	@echo ""
	@echo "Targets:"
	@echo "  all           Build for macOS (default)"
	@echo "  macos         Build XMind for macOS"
	@echo "  macos-clean   Clean build for macOS"
	@echo "  macos-fast    Fast build for macOS (skip tests)"
	@echo "  clean         Remove all build artifacts"
	@echo "  test          Run tests"
	@echo "  install       Install built app to /Applications"
	@echo "  dmg           Create DMG installer"
	@echo "  check         Check prerequisites"
	@echo "  help          Show this help message"
	@echo ""
	@echo "Examples:"
	@echo "  make macos         # Build for macOS"
	@echo "  make macos-fast    # Quick build without tests"
	@echo "  make install       # Install to /Applications"
	@echo "  make dmg           # Create DMG installer"
