# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

`smb_reader` is a Flutter application, likely intended as an SMB (Server Message Block) file sharing client for reading files from SMB/CIFS network shares.

## Flutter Commands

```bash
# Install dependencies
flutter pub get

# Run the app
flutter run

# Run on a specific device
flutter run -d <device_id>

# Build for release (Android APK)
flutter build apk --release

# Build for release (iOS)
flutter build ios --release

# Run static analysis
flutter analyze

# Run tests
flutter test

# Run a single test file
flutter test test/widget_test.dart
```

## Project Structure

```
lib/
  main.dart           # App entry point

android/              # Android native code
ios/                  # iOS native code
linux/                # Linux native code
macos/                # macOS native code
web/                  # Web assets
windows/              # Windows native code
```

## Code Conventions

- Uses `flutter_lints` with the recommended Flutter lint set
- Material Design with `uses-material-design: true`
- No custom architecture yet — this is a fresh project awaiting structure design

## Flutter/Dart Development Rules

**All Dart and Flutter code changes must follow the rules defined in `rules.md`.** This includes:
- Flutter and Dart best practices (SOLID principles, immutability, composition over inheritance)
- State management approaches (prefer Flutter's built-in solutions)
- Code quality standards (naming conventions, function length, error handling)
- Testing requirements and patterns
- UI/UX guidelines (theming, accessibility, responsive design)
- Documentation standards

## Note

The default `main.dart` has syntax issues that will cause analyzer warnings:
- Line 31: `ColorScheme.fromSeed` is called incorrectly (should be `ColorScheme.fromSeed`)
- Line 105: `MainAxisAlignment.center` is missing the class prefix

Dependencies should be added to `pubspec.yaml` under `dependencies` when needed.
