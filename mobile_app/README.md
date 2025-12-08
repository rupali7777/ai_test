# mobile_app

A Flutter mobile application.

## Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install) (latest stable version)
- [Dart SDK](https://dart.dev/get-dart) (comes with Flutter)
- For Android: [Android Studio](https://developer.android.com/studio) with Android SDK
- For iOS: [Xcode](https://developer.apple.com/xcode/) (macOS only)
- For Web: Chrome browser
- Git

## Setup

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd mobile_app
   ```

2. **Install Flutter dependencies**
   ```bash
   flutter pub get
   ```

3. **Verify Flutter setup**
   ```bash
   flutter doctor
   ```
   Follow any instructions to resolve issues.

4. **Enable platforms** (if needed)
   ```bash
   # Enable web support
   flutter config --enable-web

   # Enable desktop support
   flutter config --enable-macos-desktop
   flutter config --enable-windows-desktop
   flutter config --enable-linux-desktop
   ```

## Running the App

### Development Mode
```bash
# Run on connected device/emulator
flutter run

# Run on specific device
flutter devices  # List available devices
flutter run -d <device-id>

# Run on Chrome (web)
flutter run -d chrome

# Run on macOS
flutter run -d macos

# Run on Windows
flutter run -d windows

# Run on Linux
flutter run -d linux
```

## Building for Production

### Android

**Debug APK**
```bash
flutter build apk --debug
# Output: build/app/outputs/flutter-apk/app-debug.apk
```

**Release APK**
```bash
flutter build apk --release
# Output: build/app/outputs/flutter-apk/app-release.apk
```

**Split APKs per ABI** (smaller file sizes)
```bash
flutter build apk --split-per-abi --release
# Outputs multiple APKs in build/app/outputs/flutter-apk/
```

**App Bundle** (recommended for Play Store)
```bash
flutter build appbundle --release
# Output: build/app/outputs/bundle/release/app-release.aab
```

### iOS

**Debug Build**
```bash
flutter build ios --debug
```

**Release Build**
```bash
flutter build ios --release
# Output: build/ios/iphoneos/Runner.app
```

**IPA for App Store**
```bash
flutter build ipa --release
# Output: build/ios/ipa/mobile_app.ipa
```

### Web

**Release Build**
```bash
flutter build web --release
# Output: build/web/
```

**With specific renderer**
```bash
# HTML renderer (better compatibility)
flutter build web --web-renderer html --release

# CanvasKit renderer (better performance)
flutter build web --web-renderer canvaskit --release
```

### macOS

**Release Build**
```bash
flutter build macos --release
# Output: build/macos/Build/Products/Release/mobile_app.app
```

### Windows

**Release Build**
```bash
flutter build windows --release
# Output: build/windows/runner/Release/
```

### Linux

**Release Build**
```bash
flutter build linux --release
# Output: build/linux/x64/release/bundle/
```

## Build Optimization

### Obfuscate Code (recommended for production)
```bash
flutter build apk --release --obfuscate --split-debug-info=build/debug-info
flutter build appbundle --release --obfuscate --split-debug-info=build/debug-info
flutter build ios --release --obfuscate --split-debug-info=build/debug-info
```

### Reduce App Size
```bash
# Android - enable tree-shaking
flutter build apk --release --tree-shake-icons

# Build with specific target platform
flutter build apk --release --target-platform android-arm64
```

## Testing

```bash
# Run all tests
flutter test

# Run tests with coverage
flutter test --coverage

# Run integration tests
flutter drive --target=test_driver/app.dart
```

## Analyze Code

```bash
# Run Flutter analyzer
flutter analyze

# Format code
flutter format .
```

## Useful Commands

```bash
# Clean build cache
flutter clean

# Update dependencies
flutter pub upgrade

# Check for outdated packages
flutter pub outdated

# Generate app icons
flutter pub run flutter_launcher_icons

# Generate splash screens
flutter pub run flutter_native_splash:create
```

## Resources

- [Flutter Documentation](https://docs.flutter.dev/)
- [Dart Documentation](https://dart.dev/guides)
- [Flutter Cookbook](https://docs.flutter.dev/cookbook)
- [Deployment Guide - Android](https://docs.flutter.dev/deployment/android)
- [Deployment Guide - iOS](https://docs.flutter.dev/deployment/ios)
- [Deployment Guide - Web](https://docs.flutter.dev/deployment/web)
