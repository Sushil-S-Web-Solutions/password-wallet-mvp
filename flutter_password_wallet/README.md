# Password Wallet - Flutter MVP

A secure, offline password manager for iOS and Android with AES-256 encryption, master password authentication, and intuitive password management UI.

## Features

✅ **Master Password Authentication** - Single strong password protects all entries
✅ **AES-256 Encryption** - Military-grade encryption for all stored passwords
✅ **Biometric Authentication** - Fingerprint/Face ID unlock (optional)
✅ **Password Generator** - Create strong random passwords with customizable rules
✅ **Password Strength Indicator** - Visual feedback on password strength
✅ **Search & Filter** - Quickly find passwords by website or username
✅ **Offline-First** - Works completely offline with local Hive database
✅ **Session Management** - Auto-lock after configurable timeout
✅ **Categories** - Organize passwords by type (email, banking, social, etc.)
✅ **Material Design 3** - Modern, responsive UI with dark mode support

## Architecture

This app follows Clean Architecture principles with:
- **Riverpod** for state management
- **Hive** for fast, efficient local storage
- **Freezed** for immutable data models
- **flutter_secure_storage** for cryptographic key storage
- **Fortify** for AES-256 encryption

```
lib/
├── main.dart
├── models/
│   └── password_entry.dart (Freezed data model)
├── providers/ (Riverpod state management)
│   ├── auth_provider.dart
│   └── password_provider.dart
├── services/ (Business logic)
│   ├── encryption_service.dart
│   ├── secure_storage_service.dart
│   ├── hive_service.dart
│   └── password_generator_service.dart
├── screens/ (UI)
│   ├── splash_screen.dart
│   ├── setup_screen.dart
│   ├── auth_screen.dart
│   ├── home_screen.dart
│   ├── add_password_screen.dart
│   ├── password_detail_screen.dart
│   └── settings_screen.dart
├── theme/
│   └── app_theme.dart
└── utils/
    ├── constants.dart
    └── validators.dart
```

## Setup Instructions

### Prerequisites
- Flutter SDK 3.10+
- Dart 3.0+
- iOS 12.0+ or Android 5.0+ (API 21+)

### Installation

1. **Clone the repository**
   ```bash
   cd flutter_password_wallet
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Generate code files** (Freezed and Hive adapters)
   ```bash
   flutter pub run build_runner build --delete-conflicting-outputs
   ```

4. **Run the app**
   ```bash
   flutter run
   ```

## Project Structure

### Models (`lib/models/`)
- **password_entry.dart**: Freezed data class representing a password entry with fields:
  - `id`: Unique identifier
  - `website`: Service/website name
  - `username`: Username or email
  - `encryptedPassword`: Encrypted password (stored in encrypted form)
  - `notes`: Optional notes
  - `category`: Organization category
  - `tags`: List of tags
  - `createdAt`/`updatedAt`: Timestamps

### Services (`lib/services/`)

#### `encryption_service.dart`
Handles all encryption/decryption operations:
- `deriveMasterKey()` - PBKDF2 key derivation from master password
- `encrypt()` - AES-256-CBC encryption
- `decrypt()` - AES-256-CBC decryption
- `hashPassword()` - SHA-256 hashing with salt
- `generateSalt()` - Random salt generation

#### `secure_storage_service.dart`
Manages secure credential storage:
- Stores master password hash and salt
- Manages biometric preferences
- Handles session timeout settings
- Uses `flutter_secure_storage` for platform-specific secure storage

#### `hive_service.dart`
Local database operations:
- Initializes Hive and registers adapters
- CRUD operations for password entries
- Search functionality
- Database management

#### `password_generator_service.dart`
Password generation and validation:
- Generates random passwords with custom rules
- Evaluates password strength (0-5 scale)
- Provides strength labels and colors

### Providers (`lib/providers/`)

#### `auth_provider.dart`
Authentication state management:
- Master password setup and verification
- Authentication logic
- Session management
- Logout functionality
- Master key derivation

#### `password_provider.dart`
Password CRUD operations:
- `passwordListProvider`: Fetches all passwords
- `filteredPasswordProvider`: Search/filter passwords
- `addPasswordProvider`: Creates new entry
- `updatePasswordProvider`: Updates existing entry
- `deletePasswordProvider`: Deletes entry
- `getDecryptedPasswordProvider`: Decrypts password on demand

### Screens (`lib/screens/`)

#### `splash_screen.dart`
App initialization screen that checks if master password is set.

#### `setup_screen.dart`
Initial master password configuration with validation and requirements display.

#### `auth_screen.dart`
Master password authentication for existing users.

#### `home_screen.dart`
Main password list with search functionality and floating action button for adding new entries.

#### `add_password_screen.dart`
Form for creating/editing password entries with:
- Website/service name
- Username/email
- Password with visibility toggle
- Password strength indicator
- Password generator button
- Category selection
- Optional notes

#### `password_detail_screen.dart`
Password entry details with:
- Website information
- Username display with copy button
- Password decryption and display
- Category and notes
- Creation/update timestamps
- Edit and delete options

#### `settings_screen.dart`
Application settings:
- Change master password
- Biometric authentication toggle
- Session timeout configuration
- About/version information
- Logout button

## Security Considerations

### Master Password
- Stored as SHA-256 hash with salt
- Never stored in plaintext
- Minimum 8 characters required
- Hashed with unique salt for additional security

### Encryption
- AES-256-CBC for password encryption
- PBKDF2 key derivation with 100,000 iterations
- Unique encryption key derived per app session
- Keys never persisted to disk

### Secure Storage
- Master password hash stored in platform secure storage
- `flutter_secure_storage` uses:
  - iOS: Keychain
  - Android: KeyStore/EncryptedSharedPreferences

### Local Database
- Hive stores encrypted password entries
- TypeAdapter serialization
- Optional Hive encryption at rest

### Session Management
- Auto-lock after configurable timeout
- Master key cleared from memory on logout
- Biometric unlock optional but secure

### Memory Safety
- Passwords decrypted on-demand only
- Encrypted stored in memory (consider additional clearance)
- Avoid keeping decrypted passwords in state

## Implementation Checklist

### Phase 1: Core Architecture ✓
- [x] Flutter project setup
- [x] Dependency installation
- [x] PasswordEntry model with Freezed
- [x] Hive database service
- [x] Encryption service (AES-256)
- [x] Secure storage service
- [x] Password generator service

### Phase 2: Authentication ✓
- [x] Auth provider with Riverpod
- [x] Master password setup flow
- [x] Master password verification
- [x] Secure storage integration
- [x] Session management
- [x] Biometric auth foundation

### Phase 3: Password Management ✓
- [x] Password provider for CRUD
- [x] Home screen with password list
- [x] Add/edit password screen
- [x] Password detail screen
- [x] Search functionality
- [x] Password strength indicator
- [x] Password generator UI

### Phase 4: Security Hardening
- [ ] Screenshot prevention (flutter_windowmanager)
- [ ] Clipboard auto-clear timer
- [ ] Input masking improvements
- [ ] Biometric auth integration (local_auth)
- [ ] Session timeout enforcement
- [ ] Encryption audit and testing

### Phase 5: Settings & Polish
- [x] Settings screen
- [x] Theme (Material Design 3)
- [x] Change master password
- [ ] App localization (i18n)
- [ ] Error handling improvements
- [ ] Performance optimization
- [ ] Testing (unit, widget, integration)

## Testing

### Unit Tests
```bash
flutter test test/services/encryption_service_test.dart
flutter test test/utils/validators_test.dart
```

### Widget Tests
```bash
flutter test test/screens/
```

### Integration Tests
```bash
flutter test integration_test/
```

## Building for Production

### Android
```bash
flutter build apk --release
# or
flutter build appbundle --release
```

### iOS
```bash
flutter build ios --release
```

### Enable Code Obfuscation
```bash
flutter build apk --obfuscate --split-debug-info=./android_symbols
```

## Performance Optimization

- Lazy loading of password entries
- Async encryption/decryption
- Efficient search with client-side filtering
- Memory management for sensitive data
- Database indexing for searches

## Future Enhancements

- Cloud sync with end-to-end encryption
- Multi-device support
- Biometric authentication
- Security audit logs
- Password breach checking
- Two-factor authentication support
- Dark mode animations
- Export/backup encrypted vault
- Touch ID/Face ID for iOS

## Dependencies

- `riverpod`: ^2.4.0 - State management
- `hive`: ^2.2.3 - Local database
- `freezed_annotation`: ^2.4.1 - Code generation
- `fortify`: ^0.0.9 - Encryption
- `flutter_secure_storage`: ^9.0.0 - Secure credential storage
- `local_auth`: ^2.1.0 - Biometric auth
- `uuid`: ^4.0.0 - ID generation

## License

This project is provided as-is for educational and personal use.

## Support

For issues, questions, or suggestions, please refer to the implementation guide and inline code documentation.

---

**Important**: This is an MVP. Before using in production, conduct a security audit and ensure all sensitive data handling follows best practices.
