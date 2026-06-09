import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import '../services/secure_storage_service.dart';
import '../services/encryption_service.dart';

part 'auth_provider.freezed.dart';

@freezed
class AuthState with _$AuthState {
  const factory AuthState.unauthenticated() = _Unauthenticated;
  const factory AuthState.authenticated({required String masterKey}) = _Authenticated;
  const factory AuthState.loading() = _Loading;
  const factory AuthState.error({required String message}) = _Error;
}

class AuthNotifier extends StateNotifier<AuthState> {
  final SecureStorageService _secureStorage;
  final EncryptionService _encryptionService;

  AuthNotifier(this._secureStorage, this._encryptionService)
      : super(const AuthState.unauthenticated());

  /// Initializes auth state on app startup
  Future<void> initialize() async {
    state = const AuthState.loading();
    try {
      final hasMasterPassword = await _secureStorage.hasMasterPassword();
      if (hasMasterPassword) {
        // Master password exists but user needs to authenticate
        state = const AuthState.unauthenticated();
      } else {
        // First time setup
        state = const AuthState.unauthenticated();
      }
    } catch (e) {
      state = AuthState.error(message: 'Initialization failed: $e');
    }
  }

  /// Sets up initial master password
  Future<bool> setupMasterPassword(String password) async {
    try {
      state = const AuthState.loading();

      if (password.length < 8) {
        state = const AuthState.error(
          message: 'Master password must be at least 8 characters',
        );
        return false;
      }

      // Generate salt and hash
      final salt = _encryptionService.generateSalt();
      final hash = _encryptionService.hashPassword(password, salt);

      // Store securely
      await _secureStorage.saveMasterPasswordHash(hash, salt);

      // Derive master key for encryption
      final masterKey = await _encryptionService.deriveMasterKey(password, salt);

      state = AuthState.authenticated(masterKey: masterKey);
      return true;
    } catch (e) {
      state = AuthState.error(message: 'Setup failed: $e');
      return false;
    }
  }

  /// Authenticates with existing master password
  Future<bool> authenticate(String password) async {
    try {
      state = const AuthState.loading();

      final storedHash = await _secureStorage.getMasterPasswordHash();
      final salt = await _secureStorage.getMasterPasswordSalt();

      if (storedHash == null || salt == null) {
        state = const AuthState.error(
          message: 'Master password not found. Please set up first.',
        );
        return false;
      }

      // Verify password
      final enteredHash = _encryptionService.hashPassword(password, salt);
      if (enteredHash != storedHash) {
        state = const AuthState.error(message: 'Incorrect master password');
        return false;
      }

      // Derive master key
      final masterKey = await _encryptionService.deriveMasterKey(password, salt);
      state = AuthState.authenticated(masterKey: masterKey);
      return true;
    } catch (e) {
      state = AuthState.error(message: 'Authentication failed: $e');
      return false;
    }
  }

  /// Logs out the user
  Future<void> logout() async {
    try {
      state = const AuthState.unauthenticated();
      await _secureStorage.clear();
    } catch (e) {
      state = AuthState.error(message: 'Logout failed: $e');
    }
  }

  /// Changes the master password
  Future<bool> changeMasterPassword(
    String currentPassword,
    String newPassword,
  ) async {
    try {
      state = const AuthState.loading();

      // First authenticate with current password
      final authSuccess = await authenticate(currentPassword);
      if (!authSuccess) {
        return false;
      }

      // Validate new password
      if (newPassword.length < 8) {
        state = const AuthState.error(
          message: 'New password must be at least 8 characters',
        );
        return false;
      }

      // Generate new salt and hash
      final newSalt = _encryptionService.generateSalt();
      final newHash = _encryptionService.hashPassword(newPassword, newSalt);

      // Update storage
      await _secureStorage.saveMasterPasswordHash(newHash, newSalt);

      // Re-derive master key with new password
      final newMasterKey =
          await _encryptionService.deriveMasterKey(newPassword, newSalt);

      state = AuthState.authenticated(masterKey: newMasterKey);
      return true;
    } catch (e) {
      state = AuthState.error(message: 'Password change failed: $e');
      return false;
    }
  }
}

// Providers
final secureStorageProvider = Provider<SecureStorageService>((ref) {
  return SecureStorageService();
});

final encryptionServiceProvider = Provider<EncryptionService>((ref) {
  return EncryptionService();
});

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  final secureStorage = ref.watch(secureStorageProvider);
  final encryptionService = ref.watch(encryptionServiceProvider);
  return AuthNotifier(secureStorage, encryptionService);
});

final isAuthenticatedProvider = Provider<bool>((ref) {
  final authState = ref.watch(authProvider);
  return authState.maybeWhen(
    authenticated: (_) => true,
    orElse: () => false,
  );
});

final masterKeyProvider = Provider<String?>((ref) {
  final authState = ref.watch(authProvider);
  return authState.maybeWhen(
    authenticated: (masterKey) => masterKey,
    orElse: () => null,
  );
});
