import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../models/password_entry.dart';
import '../services/hive_service.dart';
import '../services/encryption_service.dart';
import 'auth_provider.dart';

// Password list provider
final passwordListProvider =
    FutureProvider<List<PasswordEntry>>((ref) async {
  return await HiveService.getAllPasswords();
});

// Search provider
final searchQueryProvider = StateProvider<String>((ref) => '');

final filteredPasswordProvider = FutureProvider<List<PasswordEntry>>((ref) async {
  final query = ref.watch(searchQueryProvider);
  final passwords = await ref.watch(passwordListProvider.future);

  if (query.isEmpty) {
    return passwords;
  }

  return passwords
      .where((entry) =>
          entry.website.toLowerCase().contains(query.toLowerCase()) ||
          entry.username.toLowerCase().contains(query.toLowerCase()))
      .toList();
});

// Add password provider
final addPasswordProvider =
    FutureProvider.family<void, PasswordEntry>((ref, entry) async {
  final masterKey = ref.watch(masterKeyProvider);

  if (masterKey == null) {
    throw Exception('User not authenticated');
  }

  final encryptionService = ref.watch(encryptionServiceProvider);

  // Encrypt the password
  final encryptedPassword =
      await encryptionService.encrypt(entry.encryptedPassword, masterKey);

  // Create new entry with encrypted password
  final encryptedEntry = entry.copyWith(
    encryptedPassword: encryptedPassword,
    updatedAt: DateTime.now(),
  );

  // Save to database
  await HiveService.addPassword(encryptedEntry);

  // Invalidate cache
  ref.invalidate(passwordListProvider);
});

// Update password provider
final updatePasswordProvider =
    FutureProvider.family<void, PasswordEntry>((ref, entry) async {
  final masterKey = ref.watch(masterKeyProvider);

  if (masterKey == null) {
    throw Exception('User not authenticated');
  }

  final encryptionService = ref.watch(encryptionServiceProvider);

  // Encrypt the password
  final encryptedPassword =
      await encryptionService.encrypt(entry.encryptedPassword, masterKey);

  // Create updated entry
  final updatedEntry = entry.copyWith(
    encryptedPassword: encryptedPassword,
    updatedAt: DateTime.now(),
  );

  // Update in database
  await HiveService.updatePassword(updatedEntry);

  // Invalidate cache
  ref.invalidate(passwordListProvider);
});

// Delete password provider
final deletePasswordProvider =
    FutureProvider.family<void, String>((ref, id) async {
  await HiveService.deletePassword(id);
  ref.invalidate(passwordListProvider);
});

// Get single password with decryption provider
final getDecryptedPasswordProvider =
    FutureProvider.family<String, String>((ref, id) async {
  final masterKey = ref.watch(masterKeyProvider);

  if (masterKey == null) {
    throw Exception('User not authenticated');
  }

  final entry = await HiveService.getPassword(id);
  if (entry == null) {
    throw Exception('Password entry not found');
  }

  final encryptionService = ref.watch(encryptionServiceProvider);
  final decryptedPassword = await encryptionService.decrypt(
    entry.encryptedPassword,
    masterKey,
  );

  return decryptedPassword;
});

// Password validation provider
final validatePasswordProvider = Provider<(bool, String)>((ref) {
  // This would be used with a watch of a password strength check
  return (true, '');
});
