#!/bin/bash

###############################################################################
# XMind macOS Build Script
#
# This script builds the XMind application for macOS (Cocoa/x86_64)
# and creates a native .app bundle.
#
# Prerequisites:
#   - JDK 1.8 or higher
#   - Apache Maven 3.x
#
# Usage:
#   ./build-macos.sh [options]
#
# Options:
#   -c, --clean          Clean build (delete target directories first)
#   -s, --skip-tests     Skip running tests
#   -h, --help           Show this help message
#
###############################################################################

set -e  # Exit on error

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Default options
CLEAN_BUILD=false
SKIP_TESTS=false

# Parse command line arguments
while [[ $# -gt 0 ]]; do
    case $1 in
        -c|--clean)
            CLEAN_BUILD=true
            shift
            ;;
        -s|--skip-tests)
            SKIP_TESTS=true
            shift
            ;;
        -h|--help)
            echo "XMind macOS Build Script"
            echo ""
            echo "Usage: $0 [options]"
            echo ""
            echo "Options:"
            echo "  -c, --clean          Clean build (delete target directories first)"
            echo "  -s, --skip-tests     Skip running tests"
            echo "  -h, --help           Show this help message"
            exit 0
            ;;
        *)
            echo -e "${RED}Unknown option: $1${NC}"
            exit 1
            ;;
    esac
done

###############################################################################
# Functions
###############################################################################

print_header() {
    echo -e "${BLUE}========================================${NC}"
    echo -e "${BLUE}$1${NC}"
    echo -e "${BLUE}========================================${NC}"
}

print_success() {
    echo -e "${GREEN}✓ $1${NC}"
}

print_error() {
    echo -e "${RED}✗ $1${NC}"
}

print_warning() {
    echo -e "${YELLOW}⚠ $1${NC}"
}

print_info() {
    echo -e "${BLUE}ℹ $1${NC}"
}

check_command() {
    if command -v $1 &> /dev/null; then
        return 0
    else
        return 1
    fi
}

###############################################################################
# Pre-build Checks
###############################################################################

print_header "Pre-build Checks"

# Check Java
if check_command java; then
    JAVA_VERSION=$(java -version 2>&1 | awk -F '"' '/version/ {print $2}')
    print_success "Java found: $JAVA_VERSION"

    # Extract major version
    JAVA_MAJOR=$(echo "$JAVA_VERSION" | sed 's/^1\.//' | cut -d'.' -f1)
    if [ "$JAVA_MAJOR" -lt 8 ]; then
        print_error "Java 8 or higher is required. Found: $JAVA_VERSION"
        exit 1
    fi
else
    print_error "Java not found. Please install JDK 1.8 or higher."
    exit 1
fi

# Check Maven
if check_command mvn; then
    MVN_VERSION=$(mvn -version | grep "Apache Maven" | awk '{print $3}')
    print_success "Maven found: $MVN_VERSION"
else
    print_error "Maven not found. Please install Apache Maven 3.x."
    exit 1
fi

# Check if we're in the right directory
if [ ! -f "pom.xml" ]; then
    print_error "pom.xml not found. Please run this script from the XMind root directory."
    exit 1
fi

print_success "All prerequisites satisfied"
echo ""

###############################################################################
# Clean Build (Optional)
###############################################################################

if [ "$CLEAN_BUILD" = true ]; then
    print_header "Cleaning Previous Build"
    print_info "Removing target directories..."
    mvn clean
    print_success "Clean completed"
    echo ""
fi

###############################################################################
# Build Configuration
###############################################################################

print_header "Build Configuration"
print_info "Target Platform: macOS (Cocoa/x86_64)"
print_info "Product: XMind 3.7.4"
print_info "Tycho Version: 0.23.0"

if [ "$SKIP_TESTS" = true ]; then
    print_warning "Tests will be skipped"
fi
echo ""

###############################################################################
# Maven Build
###############################################################################

print_header "Building XMind"
print_info "This may take several minutes on first build (downloading dependencies)..."
echo ""

# Build command
MVN_ARGS="clean install"

# Add skip tests flag if requested
if [ "$SKIP_TESTS" = true ]; then
    MVN_ARGS="$MVN_ARGS -DskipTests"
fi

# Run Maven build
if mvn $MVN_ARGS; then
    print_success "Build completed successfully"
    echo ""
else
    print_error "Build failed"
    exit 1
fi

###############################################################################
# Locate macOS Application
###############################################################################

print_header "Locating macOS Application Bundle"

PRODUCT_DIR="releng/org.xmind.cathy.product/target/products"
MACOS_APP=$(find "$PRODUCT_DIR" -name "*.app" -type d | grep macosx | head -n 1)

if [ -z "$MACOS_APP" ]; then
    print_error "macOS .app bundle not found in $PRODUCT_DIR"
    exit 1
fi

print_success "Found: $MACOS_APP"
echo ""

###############################################################################
# Build Summary
###############################################################################

print_header "Build Summary"

# Get application size
APP_SIZE=$(du -sh "$MACOS_APP" | awk '{print $1}')

echo -e "${GREEN}✓ Build successful!${NC}"
echo ""
echo "Application Details:"
echo "  Location: $MACOS_APP"
echo "  Size: $APP_SIZE"
echo ""
echo "Installation:"
echo "  1. Copy the .app bundle to /Applications:"
echo "     cp -R \"$MACOS_APP\" /Applications/"
echo ""
echo "  2. Or create a DMG installer:"
echo "     hdiutil create -volname \"XMind\" -srcfolder \"$MACOS_APP\" -ov -format UDZO xmind.dmg"
echo ""
echo "  3. Launch XMind:"
echo "     open \"$MACOS_APP\""
echo ""

###############################################################################
# Optional: Create ZIP Archive
###############################################################################

print_header "Creating Distribution Archive"

DIST_DIR="dist"
mkdir -p "$DIST_DIR"

ZIP_NAME="xmind-macos-3.7.4.zip"
ZIP_PATH="$DIST_DIR/$ZIP_NAME"

print_info "Creating archive: $ZIP_PATH"

# Create zip archive
(cd "$(dirname "$MACOS_APP")" && zip -r -q "$OLDPWD/$ZIP_PATH" "$(basename "$MACOS_APP")")

if [ -f "$ZIP_PATH" ]; then
    ZIP_SIZE=$(du -sh "$ZIP_PATH" | awk '{print $1}')
    print_success "Archive created: $ZIP_PATH ($ZIP_SIZE)"
else
    print_warning "Failed to create archive"
fi

echo ""
print_success "Build process complete!"
