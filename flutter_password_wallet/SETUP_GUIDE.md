# Password Wallet Flutter MVP - Setup Guide

This guide walks you through setting up the Flutter Password Wallet MVP from scratch.

## Prerequisites

Before starting, ensure you have:

1. **Flutter SDK** (3.10 or later)
   - Download from https://flutter.dev/docs/get-started/install
   - Verify installation: `flutter --version`

2. **Dart SDK** (comes with Flutter, but ensure 3.0+)
   - Verify: `dart --version`

3. **IDE/Editor** (choose one)
   - Android Studio (with Flutter & Dart plugins)
   - VS Code (with Dart & Flutter extensions)
   - IntelliJ IDEA

4. **Device or Emulator**
   - iOS Simulator (macOS only) or physical iPhone (iOS 12+)
   - Android Emulator or physical device (Android 5.0+)

## Initial Setup (One-Time)

### Step 1: Verify Flutter Installation

```bash
flutter doctor
```

This command checks your Flutter setup. Output should show:
- Flutter SDK installed
- Dart SDK installed
- Android SDK configured (for Android development)
- Xcode configured (for iOS development on Mac)

Fix any issues indicated with red X marks.

### Step 2: Create or Navigate to Project

If starting fresh:
```bash
cd ~/projects/
mkdir password_wallet
cd password_wallet
```

Or use the existing `flutter_password_wallet` directory provided.

### Step 3: Install Dependencies

```bash
flutter pub get
```

This installs all dependencies listed in `pubspec.yaml`:
- riverpod, hive, freezed, etc.

### Step 4: Generate Code (Important!)

The project uses code generation for:
- **Freezed**: Immutable data model generation
- **Hive**: Database adapter generation
- **JsonSerializable**: JSON serialization (if used)

Run:
```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

This generates:
- `password_entry.freezed.dart`
- `password_entry.g.dart`
- Hive adapter files

**Note**: You'll need to run this again if you modify:
- `@freezed` classes
- `@JsonSerializable` classes
- Hive TypeAdapters

### Step 5: Verify Project Structure

Check that all generated files exist:
```bash
lib/models/
├── password_entry.dart
├── password_entry.freezed.dart  ← Generated
└── password_entry.g.dart        ← Generated
```

If missing, re-run build_runner.

## Running the App

### Start Your Device/Emulator

**For Android Emulator:**
```bash
emulator -avd Pixel_5_API_31
# or use Android Studio GUI
```

**For iOS Simulator (Mac only):**
```bash
open -a Simulator
```

### Run the App

```bash
flutter run
```

This:
1. Builds the app
2. Installs on the device/emulator
3. Launches the app
4. Watches for file changes (hot reload)

Press `r` in terminal for hot reload, `R` for full restart, `q` to quit.

### Alternative: Run with Specific Device

```bash
flutter devices                    # List available devices
flutter run -d <device_id>        # Run on specific device
flutter run -d all                 # Run on all devices
```

## First Launch Flow

When you first open the app:

1. **Splash Screen** - Checks if master password is set
2. **Setup Screen** - First time users see this
   - Create a strong master password (min 8 chars)
   - Confirm the password
   - Click "Create Master Password"
3. **Home Screen** - Empty password list (first time)
   - Click + button to add first password
4. **Add Password Screen**
   - Website: "Gmail"
   - Username: "your@email.com"
   - Password: Generate or enter
   - Category: Email
   - Click "Save Password"
5. **Success** - Return to home screen with 1 password

## Development Workflow

### Hot Reload (Fastest)

Modify a file and press `r` in terminal:
```bash
lib/screens/home_screen.dart  ← Edit and save
# Press 'r' in terminal
# Changes appear in ~1 second
```

Works for:
- UI changes
- Dart code changes
- Provider changes

Does NOT work for:
- Dependency changes
- Native code changes
- Generated code changes

### Full Rebuild

Press `R` in terminal when:
- You add dependencies
- You modify a @freezed class
- You change build_runner models

```bash
# Press 'R' in terminal (full rebuild)
```

### Rebuild on Code Generation Changes

When modifying models that need code generation:

```bash
# Edit your model
# Then regenerate
flutter pub run build_runner build --delete-conflicting-outputs

# Then hot reload or rebuild
```

## Project Structure Overview

```
flutter_password_wallet/
├── lib/
│   ├── main.dart                 # App entry point
│   ├── models/
│   │   └── password_entry.dart  # Data model (Freezed)
│   ├── providers/
│   │   ├── auth_provider.dart   # Auth state (Riverpod)
│   │   └── password_provider.dart # Password state (Riverpod)
│   ├── services/
│   │   ├── encryption_service.dart
│   │   ├── secure_storage_service.dart
│   │   ├── hive_service.dart
│   │   └── password_generator_service.dart
│   ├── screens/
│   │   ├── splash_screen.dart
│   │   ├── setup_screen.dart
│   │   ├── auth_screen.dart
│   │   ├── home_screen.dart
│   │   ├── add_password_screen.dart
│   │   ├── password_detail_screen.dart
│   │   └── settings_screen.dart
│   ├── theme/
│   │   └── app_theme.dart
│   └── utils/
│       ├── constants.dart
│       └── validators.dart
├── test/                         # Unit tests
├── integration_test/             # Integration tests
├── pubspec.yaml                  # Dependencies
└── README.md                     # Documentation
```

## Common Commands

### Package Management
```bash
flutter pub get              # Install dependencies
flutter pub upgrade          # Upgrade dependencies
flutter pub outdated         # Check for updates
flutter pub cache clean      # Clear pub cache
```

### Code Generation
```bash
# Build generated files
flutter pub run build_runner build

# Watch for changes and rebuild automatically
flutter pub run build_runner watch

# Delete generated files and rebuild
flutter pub run build_runner build --delete-conflicting-outputs
```

### Build Commands
```bash
flutter build apk              # Build Android APK
flutter build appbundle        # Build Android App Bundle
flutter build ios              # Build iOS app
flutter clean                  # Clean build artifacts
flutter pub get && flutter pub run build_runner build
```

### Testing
```bash
flutter test                   # Run all unit tests
flutter test test/services/    # Run specific test file
flutter test --coverage        # Generate coverage report
```

### Debugging
```bash
flutter run --verbose          # Verbose logging
flutter run --debug            # Debug build
flutter run --profile          # Profile build (optimized)
flutter run --release          # Release build (fastest)
```

## Troubleshooting

### Issue: "build_runner not found"
**Solution**: Ensure dev_dependencies are installed
```bash
flutter pub get
flutter pub run build_runner build --delete-conflicting-outputs
```

### Issue: Generated files missing (.freezed.dart, .g.dart)
**Solution**: Run build_runner again
```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

### Issue: "Unresolved reference" for generated code
**Solution**: 
1. Ensure build_runner has run: `flutter pub run build_runner build`
2. Rebuild: `flutter clean && flutter pub get`
3. Run app: `flutter run`

### Issue: Hot reload not working
**Solution**: Do a full rebuild
```bash
# In terminal with running app, press 'R' (capital R)
# Or stop and restart:
flutter clean
flutter pub get
flutter run
```

### Issue: Type errors in generated files
**Solution**: Regenerate with delete conflicting outputs
```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

### Issue: "Hive box not opened"
**Solution**: Ensure `HiveService.initialize()` runs in `main()` before building UI
- This is already done in provided `main.dart`
- Check that it hasn't been removed

### Issue: Encryption errors
**Solution**: Verify Fortify package is installed
```bash
flutter pub get
# If still issues, try:
flutter pub upgrade fortify
```

## Adding Dependencies

To add new packages:

1. Add to `pubspec.yaml`
   ```yaml
   dependencies:
     some_package: ^1.0.0
   ```

2. Install
   ```bash
   flutter pub get
   ```

3. If it's a build-time dependency, regenerate
   ```bash
   flutter pub run build_runner build --delete-conflicting-outputs
   ```

4. If issues, clean and rebuild
   ```bash
   flutter clean && flutter pub get && flutter run
   ```

## Performance Tips

### During Development
- Use `flutter run` (debug mode) for fastest builds
- Use hot reload for quick iterations
- Avoid `flutter run --release` unless profiling

### For Release
```bash
flutter build apk --release      # Android APK
flutter build appbundle --release # Android for Play Store
flutter build ios --release      # iOS for App Store
```

Enable code obfuscation for security:
```bash
flutter build apk --obfuscate --split-debug-info=./symbols
```

## Next Steps

1. **Read the README.md** for architecture and feature overview
2. **Explore the code** - Start with `lib/main.dart`
3. **Make a change** - Edit a screen and hot reload
4. **Run tests** - `flutter test`
5. **Build for release** when ready

## Resources

- [Flutter Documentation](https://flutter.dev/docs)
- [Dart Documentation](https://dart.dev/guides)
- [Riverpod Guide](https://riverpod.dev)
- [Hive Documentation](https://hive.dev)
- [Freezed Guide](https://pub.dev/packages/freezed)

## Quick Reference Card

```bash
# Start development
flutter run

# Code generation
flutter pub run build_runner build --delete-conflicting-outputs

# Testing
flutter test

# Build for Android
flutter build apk --release

# Build for iOS
flutter build ios --release

# Clean & reset
flutter clean && flutter pub get

# See devices
flutter devices

# Run on specific device
flutter run -d <device_id>
```

---

**Questions?** Check README.md or the inline code documentation in the project files.
