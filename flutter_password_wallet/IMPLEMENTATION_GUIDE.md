# Password Wallet MVP - Implementation Guide

This document provides detailed implementation notes for the Password Wallet MVP across all 5 phases.

## Phase 1: Project Setup & Core Architecture ✅ COMPLETE

### Completed Components:
- ✅ Flutter project initialization with Material Design 3
- ✅ `pubspec.yaml` with all dependencies
- ✅ `password_entry.dart` - Freezed data model with Hive support
- ✅ `encryption_service.dart` - AES-256 encryption with PBKDF2 key derivation
- ✅ `secure_storage_service.dart` - Secure credential storage
- ✅ `hive_service.dart` - Local database operations
- ✅ `password_generator_service.dart` - Password generation and strength evaluation
- ✅ Riverpod providers setup (`auth_provider.dart`, `password_provider.dart`)
- ✅ Material Design 3 theme (`app_theme.dart`)
- ✅ Utilities (constants, validators)

### Key Implementation Details:

#### Encryption Flow
1. **Master Password Setup**: User enters password → Salt generated → Hash computed
2. **Key Derivation**: Master password + salt → PBKDF2 (100k iterations) → Master encryption key
3. **Password Encryption**: Each password → AES-256-CBC with master key → Ciphertext stored
4. **Password Decryption**: Ciphertext + master key → AES-256-CBC decrypt → Plaintext (on-demand)

#### Database Schema
```dart
PasswordEntry {
  id: UUID
  website: String
  username: String
  encryptedPassword: String (base64 encoded)
  notes: String? (nullable)
  category: String?
  tags: List<String>
  createdAt: DateTime
  updatedAt: DateTime
}
```

#### State Management
- **Riverpod** providers for reactive state
- **Freezed** for immutable state objects
- **FutureProvider** for async operations (encryption, database)
- **StateNotifier** for mutable auth state

---

## Phase 2: Authentication & Master Password 🔄 IN PROGRESS

### Components to Verify/Complete:

#### 1. Splash Screen (`splash_screen.dart`)
**Status**: ✅ Implemented
- Checks if master password exists
- Routes to setup or auth based on state
- Shows loading indicator while initializing

**Usage**: App entry point after `main.dart`

#### 2. Setup Screen (`setup_screen.dart`)
**Status**: ✅ Implemented
- First-time master password creation
- Password requirements display
- Validation feedback
- Routes to home on success

**Features**:
- Password visibility toggle
- Confirmation matching
- Error messages
- Requirements checklist

#### 3. Auth Screen (`auth_screen.dart`)
**Status**: ✅ Implemented
- Master password authentication
- Incorrect password feedback
- Routes to home on success

**Features**:
- Biometric placeholder (ready for local_auth integration)
- Password masking
- Error handling

#### 4. Auth Provider (`auth_provider.dart`)
**Status**: ✅ Implemented with all methods:
- `initialize()` - Check initial app state
- `setupMasterPassword()` - First-time setup
- `authenticate()` - Master password verification
- `logout()` - Clear session
- `changeMasterPassword()` - Update master password

**Security Features**:
- SHA-256 hashing with salt
- PBKDF2 key derivation
- Secure password comparison

### Next Steps for Phase 2:

1. **Biometric Integration** (optional)
   ```dart
   // In auth_provider.dart, add to auth notifier:
   Future<bool> authenticateWithBiometrics() async {
     final localAuth = LocalAuthentication();
     bool authenticated = false;
     try {
       authenticated = await localAuth.authenticate(
         localizedReason: 'Authenticate to unlock Password Wallet',
         options: const AuthenticationOptions(
           stickyAuth: true,
           biometricOnly: false,
         ),
       );
     } on PlatformException catch (e) {
       print(e);
     }
     return authenticated;
   }
   ```

2. **Session Timeout Implementation**
   ```dart
   // In home_screen.dart, add timer for inactivity:
   Timer? _sessionTimer;
   
   void _resetSessionTimer() {
     _sessionTimer?.cancel();
     _sessionTimer = Timer(Duration(minutes: _sessionTimeout), () {
       ref.read(authProvider.notifier).logout();
       Navigator.pushReplacementNamed(context, '/auth');
     });
   }
   
   @override
   void initState() {
     super.initState();
     _resetSessionTimer();
   }
   
   @override
   void dispose() {
     _sessionTimer?.cancel();
     super.dispose();
   }
   ```

3. **Route Management**
   ```dart
   // In main.dart, set up named routes:
   home: const SplashScreen(),
   routes: {
     '/auth': (context) => const AuthScreen(),
     '/setup': (context) => const SetupScreen(),
     '/home': (context) => const HomeScreen(),
     '/add-password': (context) => const AddPasswordScreen(),
     '/password-detail': (context) => const PasswordDetailScreen(),
     '/settings': (context) => const SettingsScreen(),
   },
   ```

---

## Phase 3: Password Management UI ✅ COMPLETE

### Completed Components:

#### 1. Home Screen (`home_screen.dart`)
**Status**: ✅ Implemented
- Password list with search
- Floating action button to add
- Delete confirmation dialogs
- Empty state handling

**Features**:
- Search with Riverpod filtering
- Pop-up menu for edit/delete
- List tile cards
- Loading and error states

#### 2. Add Password Screen (`add_password_screen.dart`)
**Status**: ✅ Implemented
- Form for creating/editing passwords
- Password visibility toggle
- Generate button for random passwords
- Password strength indicator
- Category dropdown
- Notes field

**Features**:
- Form validation
- Password strength real-time feedback
- Generator integration
- Edit mode support

#### 3. Password Detail Screen (`password_detail_screen.dart`)
**Status**: ✅ Implemented
- Display password entry details
- Decrypt password on demand
- Copy to clipboard functionality
- Edit and delete options
- Metadata display (created/updated dates)

**Features**:
- Riverpod-powered decryption
- Copy button integration
- Loading states
- Error handling

#### 4. Password Provider (`password_provider.dart`)
**Status**: ✅ Implemented with:
- `passwordListProvider` - Fetch all
- `filteredPasswordProvider` - Search
- `addPasswordProvider` - Create
- `updatePasswordProvider` - Update
- `deletePasswordProvider` - Delete
- `getDecryptedPasswordProvider` - Decrypt on demand

### Security Implementation:

#### Encryption on Save
```dart
// In password_provider.dart - addPasswordProvider
final encryptedPassword = await encryptionService.encrypt(
  entry.encryptedPassword, 
  masterKey
);
```

#### Decryption on Demand
```dart
// In password_provider.dart - getDecryptedPasswordProvider
final decryptedPassword = await encryptionService.decrypt(
  entry.encryptedPassword,
  masterKey,
);
```

#### Search (Client-side, in-memory only)
```dart
// No plaintext search - filtered in-memory after loading
final passwords = await ref.watch(passwordListProvider.future);
return passwords.where((entry) =>
  entry.website.toLowerCase().contains(query.toLowerCase())
).toList();
```

---

## Phase 4: Security Hardening

### Components Not Yet Implemented:

#### 1. Screenshot Prevention
**Package**: `flutter_windowmanager`

```dart
// Add to pubspec.yaml:
dependencies:
  flutter_windowmanager: ^0.2.0

// Add to home_screen.dart:
import 'package:flutter_windowmanager/flutter_windowmanager.dart';

@override
void initState() {
  super.initState();
  _setupSecureScreen();
}

Future<void> _setupSecureScreen() async {
  await FlutterWindowManager.addFlags(
    FlutterWindowManager.FLAG_SECURE,
  );
}
```

#### 2. Clipboard Auto-Clear
```dart
// In password_detail_screen.dart, after copy:
void _copyToClipboard(String text, String label) async {
  // Copy to clipboard
  // Clipboard.setData(ClipboardData(text: text));
  
  // Auto-clear after 30 seconds
  Future.delayed(const Duration(seconds: 30), () async {
    // Clipboard.setData(ClipboardData(text: ''));
  });
  
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text('$label copied (clears in 30s)'),
      duration: const Duration(seconds: 2),
    ),
  );
}
```

#### 3. Enhanced Input Masking
```dart
// In add_password_screen.dart, already implemented:
obscureText: !_isPasswordVisible,
decoration: InputDecoration(
  suffixIcon: IconButton(
    icon: Icon(_isPasswordVisible 
      ? Icons.visibility_off 
      : Icons.visibility),
    onPressed: () => setState(
      () => _isPasswordVisible = !_isPasswordVisible
    ),
  ),
)
```

#### 4. Biometric Authentication
```dart
// Add to pubspec.yaml:
dependencies:
  local_auth: ^2.1.0

// In auth_provider.dart:
Future<bool> authenticateWithBiometrics() async {
  final localAuth = LocalAuthentication();
  try {
    final isDeviceSupported = await localAuth.canCheckBiometrics;
    final isAuthenticated = await localAuth.authenticate(
      localizedReason: 'Authenticate to unlock',
      options: const AuthenticationOptions(biometricOnly: true),
    );
    return isAuthenticated && isDeviceSupported;
  } catch (e) {
    return false;
  }
}
```

#### 5. Session Timeout Enforcement
```dart
// In home_screen.dart, add:
final sessionTimeout = await SecureStorageService().getSessionTimeout();

Timer? _sessionTimer;

void _resetSessionTimer() {
  _sessionTimer?.cancel();
  _sessionTimer = Timer(Duration(minutes: sessionTimeout), () {
    ref.read(authProvider.notifier).logout();
    Navigator.pushReplacementNamed(context, '/auth');
  });
}

// Call _resetSessionTimer() on all user interactions
```

#### 6. Security Audit Checklist
- [ ] No plaintext passwords logged
- [ ] Encryption keys never persisted
- [ ] Master password never stored unencrypted
- [ ] Sensitive data cleared from memory after use
- [ ] No sensitive data in app cache
- [ ] HTTPS only for future cloud features
- [ ] Input validation on all fields
- [ ] SQL injection prevention (using Hive, not SQL)

---

## Phase 5: Settings & Polish

### Completed Components:

#### 1. Settings Screen (`settings_screen.dart`)
**Status**: ✅ Implemented with:
- Change master password dialog
- Biometric toggle
- Session timeout settings
- Version info
- Privacy policy link
- Logout button

**Features**:
- Modal dialogs for sensitive operations
- Settings persistence
- Confirmation dialogs
- Error handling

#### 2. App Theme (`app_theme.dart`)
**Status**: ✅ Implemented
- Material Design 3 light theme
- Material Design 3 dark theme
- Consistent color palette
- Typography system
- Component theming

### Remaining Polish Tasks:

#### 1. Localization (i18n)
```dart
// Add to pubspec.yaml:
dependencies:
  intl: ^0.19.0

// Create lib/l10n/app_en.arb:
{
  "appName": "Password Wallet",
  "welcome": "Welcome",
  "masterPassword": "Master Password",
  // ... more translations
}

// Use in screens:
Text(AppLocalizations.of(context)!.appName)
```

#### 2. Error Handling Improvements
```dart
// Enhanced error UI
filteredPasswords.when(
  data: (passwords) => _buildPasswordList(passwords),
  loading: () => _buildLoadingState(),
  error: (error, stack) => _buildErrorState(error, stack),
)
```

#### 3. Performance Optimization
- Pagination for large password lists
- Image caching
- Lazy loading widgets
- Efficient search algorithm

#### 4. Testing Setup

**Unit Tests** (`test/services/encryption_service_test.dart`):
```dart
void main() {
  group('EncryptionService', () {
    late EncryptionService service;
    
    setUp(() {
      service = EncryptionService();
    });
    
    test('encrypt and decrypt roundtrip', () async {
      const plaintext = 'myPassword123';
      const salt = 'someSalt';
      
      final key = await service.deriveMasterKey(plaintext, salt);
      final encrypted = await service.encrypt(plaintext, key);
      final decrypted = await service.decrypt(encrypted, key);
      
      expect(decrypted, plaintext);
    });
  });
}
```

**Widget Tests** (`test/screens/add_password_screen_test.dart`):
```dart
void main() {
  testWidgets('Add password form validation', (WidgetTester tester) async {
    await tester.pumpWidget(const TestApp());
    
    // Find and interact with widgets
    final addButton = find.byType(ElevatedButton);
    await tester.tap(addButton);
    await tester.pumpAndSettle();
    
    // Verify validation
    expect(find.byType(TextField), findsWidgets);
  });
}
```

**Run Tests**:
```bash
flutter test                          # All tests
flutter test --coverage               # With coverage report
flutter test test/services/           # Specific directory
```

#### 5. Build & Release

**Debug Build**:
```bash
flutter build apk --debug
```

**Release Build**:
```bash
# Android
flutter build apk --release
flutter build appbundle --release

# iOS
flutter build ios --release

# With obfuscation
flutter build apk --obfuscate --split-debug-info=symbols/
```

#### 6. Deployment Checklist
- [ ] All tests passing
- [ ] Code review completed
- [ ] Security audit done
- [ ] Dependencies up to date
- [ ] Documentation complete
- [ ] Crash reporting configured
- [ ] Analytics configured (optional)
- [ ] Version bumped in pubspec.yaml
- [ ] Release notes prepared
- [ ] App signed for release

---

## Key Implementation Decisions

### 1. Encryption Strategy
- **Algorithm**: AES-256-CBC (via Fortify)
- **Key Derivation**: PBKDF2 with 100,000 iterations
- **Storage**: Encrypted passwords in Hive, encrypted keys in flutter_secure_storage
- **Decryption**: On-demand only (never cache plaintext)

### 2. Database Choice
- **Hive**: Fast, embedded, perfect for Flutter
- **Why not SQLite**: Requires additional setup, less performant for this use case
- **Why not Firebase/Cloud**: MVP is offline-first

### 3. State Management
- **Riverpod**: Modern, testable, zero-boilerplate
- **Why not Provider**: Riverpod is more powerful and easier to test
- **Why not Redux**: Overkill for this app's complexity

### 4. Authentication
- **Single Master Password**: Simplicity and security
- **Biometric**: Optional enhancement
- **No OAuth**: Not needed for local app

### 5. UI/UX
- **Material Design 3**: Modern, accessible, consistent
- **Offline-first**: All data local, instant response
- **Search**: Client-side filtering for privacy

---

## Common Extension Points

### Adding OAuth Login (Future)
1. Add `google_sign_in`, `firebase_auth` dependencies
2. Create `oauth_provider.dart`
3. Add login option to auth screen
4. Sync encrypted vault with cloud

### Adding Cloud Sync
1. Set up Firebase Firestore
2. Create sync service with conflict resolution
3. Add sync status to home screen
4. Encrypt sensitive data before upload

### Adding Export/Backup
```dart
// In password_provider.dart
Future<String> exportVault(String masterPassword) async {
  // Get all passwords
  // Encrypt with master password
  // Return JSON string or file
}

Future<void> importVault(String jsonData, String masterPassword) async {
  // Decrypt with master password
  // Validate data
  // Import to database
}
```

### Adding Password Breach Checking
```dart
// Integrate with Have I Been Pwned API
Future<bool> isPasswordBreach(String password) async {
  // Call API with hashed password
  // Return true if found in breach database
}
```

---

## Troubleshooting Guide

### Common Issues:

**Issue**: Generated files not created
```bash
flutter pub run build_runner build --delete-conflicting-outputs
flutter clean && flutter pub get
```

**Issue**: Hive box not opening
- Ensure `HiveService.initialize()` runs before widget build
- Check that generated adapter is properly created

**Issue**: Encryption/decryption failures
- Verify master key derivation is consistent
- Check that salt is stored and retrieved correctly
- Ensure same algorithm parameters used for both operations

**Issue**: Hot reload not applying changes
```bash
# Full rebuild instead
flutter clean && flutter pub get && flutter run
```

---

## Success Metrics

When complete, the app should:
- ✅ Set up master password on first launch
- ✅ Authenticate with master password
- ✅ Add/edit/delete passwords
- ✅ Search and filter passwords
- ✅ Encrypt all passwords with AES-256
- ✅ Work completely offline
- ✅ Auto-lock after timeout
- ✅ Display password strength indicator
- ✅ Generate strong passwords
- ✅ Have no plaintext passwords stored anywhere
- ✅ Pass security audit
- ✅ Have responsive, intuitive UI
- ✅ Support dark mode
- ✅ Have comprehensive error handling

---

## Next Steps After MVP

1. **Beta Testing** - Release to testers, gather feedback
2. **Security Audit** - Have security expert review code
3. **Cloud Sync** - Add optional cloud backup
4. **Biometric** - Implement fingerprint/Face ID
5. **Import/Export** - CSV, JSON export capabilities
6. **Teams** - Multi-user shared vaults
7. **Browser Extension** - Auto-fill integration
8. **iOS/Android Release** - Submit to App Stores

---

## Resources

- [Flutter Best Practices](https://flutter.dev/docs/testing/best-practices)
- [Dart Security Guide](https://dart.dev/guides/language/spec)
- [Riverpod Documentation](https://riverpod.dev)
- [OWASP Mobile Security](https://owasp.org/www-project-mobile-top-10/)
- [Cryptography Best Practices](https://cheatsheetseries.owasp.org/cheatsheets/Cryptographic_Storage_Cheat_Sheet.html)
