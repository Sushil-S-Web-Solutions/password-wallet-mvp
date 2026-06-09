import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecureStorageService {
  static const _masterPasswordHashKey = 'master_password_hash';
  static const _masterPasswordSaltKey = 'master_password_salt';
  static const _isBiometricEnabledKey = 'is_biometric_enabled';
  static const _sessionTimeoutKey = 'session_timeout_minutes';
  
  final _storage = const FlutterSecureStorage();

  /// Stores the hashed master password and salt
  Future<void> saveMasterPasswordHash(String hash, String salt) async {
    await Future.wait([
      _storage.write(key: _masterPasswordHashKey, value: hash),
      _storage.write(key: _masterPasswordSaltKey, value: salt),
    ]);
  }

  /// Retrieves the stored master password hash
  Future<String?> getMasterPasswordHash() async {
    return await _storage.read(key: _masterPasswordHashKey);
  }

  /// Retrieves the stored master password salt
  Future<String?> getMasterPasswordSalt() async {
    return await _storage.read(key: _masterPasswordSaltKey);
  }

  /// Checks if master password exists (app has been initialized)
  Future<bool> hasMasterPassword() async {
    final hash = await getMasterPasswordHash();
    return hash != null;
  }

  /// Saves biometric authentication preference
  Future<void> setBiometricEnabled(bool enabled) async {
    await _storage.write(
      key: _isBiometricEnabledKey,
      value: enabled.toString(),
    );
  }

  /// Checks if biometric authentication is enabled
  Future<bool> isBiometricEnabled() async {
    final value = await _storage.read(key: _isBiometricEnabledKey);
    return value == 'true';
  }

  /// Stores session timeout preference (in minutes)
  Future<void> setSessionTimeout(int minutes) async {
    await _storage.write(
      key: _sessionTimeoutKey,
      value: minutes.toString(),
    );
  }

  /// Retrieves session timeout preference (defaults to 15 minutes)
  Future<int> getSessionTimeout() async {
    final value = await _storage.read(key: _sessionTimeoutKey);
    return int.tryParse(value ?? '') ?? 15;
  }

  /// Clears all stored data (logout)
  Future<void> clear() async {
    await _storage.deleteAll();
  }

  /// Deletes specific key
  Future<void> delete(String key) async {
    await _storage.delete(key: key);
  }
}
