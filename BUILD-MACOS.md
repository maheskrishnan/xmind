# Building XMind for macOS

This guide explains how to build XMind as a native macOS application bundle (.app).

## Prerequisites

Before building, ensure you have the following installed:

1. **Java Development Kit (JDK) 1.8 or higher**
   ```bash
   java -version
   ```
   Download from: https://www.oracle.com/java/technologies/downloads/

2. **Apache Maven 3.x**
   ```bash
   mvn -version
   ```
   Install via Homebrew:
   ```bash
   brew install maven
   ```
   Or download from: https://maven.apache.org/download.cgi

## Quick Start

### Option 1: Using the Build Script (Recommended)

The simplest way to build the macOS application:

```bash
./build-macos.sh
```

This will:
- Check prerequisites
- Build all modules
- Create the macOS .app bundle
- Generate a distribution ZIP archive

### Option 2: With Options

```bash
# Clean build (recommended for first build or after major changes)
./build-macos.sh --clean

# Skip tests (faster build)
./build-macos.sh --skip-tests

# Clean build without tests
./build-macos.sh --clean --skip-tests
```

### Option 3: Manual Maven Build

If you prefer to use Maven directly:

```bash
# Full build
mvn clean install

# Skip tests
mvn clean install -DskipTests
```

## Build Output

After a successful build, the macOS application will be located at:

```
releng/org.xmind.cathy.product/target/products/org.xmind.cathy.product-macosx.cocoa.x86_64/Eclipse/XMind.app
```

The exact path may vary slightly depending on the build configuration.

## Installation

### Installing to /Applications

Copy the built app to your Applications folder:

```bash
cp -R releng/org.xmind.cathy.product/target/products/*/XMind.app /Applications/
```

### Creating a DMG Installer

To create a distributable DMG file:

```bash
# Navigate to the products directory
cd releng/org.xmind.cathy.product/target/products

# Find the .app bundle
APP_PATH=$(find . -name "XMind.app" -type d | grep macosx | head -n 1)

# Create DMG
hdiutil create -volname "XMind" -srcfolder "$APP_PATH" -ov -format UDZO ~/xmind-installer.dmg
```

### Launching the Application

```bash
# From the build directory
open releng/org.xmind.cathy.product/target/products/*/XMind.app

# From /Applications (if installed)
open /Applications/XMind.app
```

## Build Times

- **First build**: 5-15 minutes (downloads dependencies)
- **Subsequent builds**: 2-5 minutes (with cache)
- **Clean builds**: 3-8 minutes

Build time varies based on your system performance and internet connection speed.

## Troubleshooting

### "Java version not supported"

Ensure you have JDK 1.8 or higher:
```bash
java -version
```

If using multiple Java versions, set JAVA_HOME:
```bash
export JAVA_HOME=$(/usr/libexec/java_home -v 1.8)
```

### Maven dependency download failures

If dependencies fail to download:
1. Check your internet connection
2. Try building again (sometimes repository servers are temporarily unavailable)
3. Clear Maven cache:
   ```bash
   rm -rf ~/.m2/repository/org/xmind
   rm -rf ~/.m2/repository/p2
   ```

### Build fails with "BUILD FAILURE"

1. Run a clean build:
   ```bash
   ./build-macos.sh --clean
   ```

2. Check that all modules are present:
   ```bash
   ls bundles/ features/ releng/
   ```

3. Verify the root pom.xml lists all modules

### App won't launch on macOS

If macOS blocks the app due to security settings:

1. Right-click (or Control+click) on XMind.app
2. Select "Open" from the context menu
3. Click "Open" in the security dialog

Or use the command line:
```bash
xattr -cr /Applications/XMind.app
```

### "Target platform not resolved"

This usually means Maven couldn't download Eclipse dependencies:
- Check your internet connection
- Wait and try again (Eclipse mirrors can be slow)
- The first build always takes longer

## Build Configuration

### Target Platform

The build targets macOS with the following configuration:
- **OS**: macOS (macosx)
- **Windowing System**: Cocoa
- **Architecture**: x86_64

### Eclipse Dependencies

- Eclipse SDK 4.6 (Neon)
- GEF 3.10.1
- XMind Orbit libraries 1.1.0

### Product Configuration

The product configuration is defined in:
```
releng/org.xmind.cathy.product/cathy.product
```

## Advanced Build Options

### Building Only Specific Modules

```bash
# Build only core modules
mvn clean install -pl bundles/org.xmind.core

# Build with dependencies
mvn clean install -pl bundles/org.xmind.core -am
```

### Changing Version

Edit the version in the root pom.xml:
```xml
<version>3.7.5-SNAPSHOT</version>
```

Then rebuild:
```bash
mvn clean install
```

### Building for Development

For faster iterative development, skip tests and use incremental builds:
```bash
mvn install -DskipTests
```

## Code Signing (Optional)

To sign the macOS application for distribution:

1. Obtain an Apple Developer Certificate
2. Configure Maven settings with your keystore details
3. Build with the `signjars` profile:
   ```bash
   mvn clean install -Psignjars \
     -Dxmind-keystore.storepath=/path/to/keystore \
     -Dxmind-keystore.storepass=password \
     -Dxmind-keystore.keyalias=alias \
     -Dxmind-keystore.keypass=password
   ```

## Continuous Integration

For CI/CD pipelines:

```bash
# Non-interactive build with all checks
mvn clean install -B -U

# With custom settings
mvn clean install -B -U -s settings.xml
```

## Additional Resources

- [XMind Wiki](https://github.com/xmindltd/xmind/wiki)
- [Eclipse Tycho Documentation](https://www.eclipse.org/tycho/)
- [Maven Documentation](https://maven.apache.org/guides/)

## Support

For build issues:
1. Check the [GitHub Issues](https://github.com/xmindltd/xmind/issues)
2. Review the build logs in `target/` directories
3. Enable Maven debug output: `mvn clean install -X`
