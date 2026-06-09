import 'package:hive/hive.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/password_entry.dart';

class HiveService {
  static const String passwordsBoxName = 'passwords';
  static const int passwordEntryTypeId = 1;

  static Future<void> initialize() async {
    await Hive.initFlutter();
    
    // Register adapters for type-safe Hive operations
    try {
      Hive.registerAdapter(PasswordEntryAdapter());
    } catch (e) {
      // Adapter already registered
    }

    // Open the passwords box
    await _openPasswordsBox();
  }

  static Future<Box<PasswordEntry>> _openPasswordsBox() async {
    if (!Hive.isBoxOpen(passwordsBoxName)) {
      return await Hive.openBox<PasswordEntry>(passwordsBoxName);
    }
    return Hive.box<PasswordEntry>(passwordsBoxName);
  }

  static Box<PasswordEntry> getPasswordsBox() {
    return Hive.box<PasswordEntry>(passwordsBoxName);
  }

  /// Gets all password entries from the database
  static Future<List<PasswordEntry>> getAllPasswords() async {
    final box = getPasswordsBox();
    return box.values.toList();
  }

  /// Adds a new password entry
  static Future<void> addPassword(PasswordEntry entry) async {
    final box = getPasswordsBox();
    await box.put(entry.id, entry);
  }

  /// Updates an existing password entry
  static Future<void> updatePassword(PasswordEntry entry) async {
    final box = getPasswordsBox();
    await box.put(entry.id, entry);
  }

  /// Deletes a password entry by ID
  static Future<void> deletePassword(String id) async {
    final box = getPasswordsBox();
    await box.delete(id);
  }

  /// Gets a single password entry by ID
  static Future<PasswordEntry?> getPassword(String id) async {
    final box = getPasswordsBox();
    return box.get(id);
  }

  /// Searches passwords by website or username
  static Future<List<PasswordEntry>> searchPasswords(String query) async {
    final box = getPasswordsBox();
    final results = box.values
        .where((entry) =>
            entry.website.toLowerCase().contains(query.toLowerCase()) ||
            entry.username.toLowerCase().contains(query.toLowerCase()))
        .toList();
    return results;
  }

  /// Closes the Hive box
  static Future<void> closeBox() async {
    await Hive.box<PasswordEntry>(passwordsBoxName).close();
  }

  /// Clears all entries from the passwords box
  static Future<void> clearAllPasswords() async {
    final box = getPasswordsBox();
    await box.clear();
  }

  /// Gets count of password entries
  static Future<int> getPasswordCount() async {
    final box = getPasswordsBox();
    return box.length;
  }
}

/// Hive adapter for PasswordEntry model
class PasswordEntryAdapter extends TypeAdapter<PasswordEntry> {
  @override
  final int typeId = 1;

  @override
  PasswordEntry read(BinaryReader reader) {
    final id = reader.readString();
    final website = reader.readString();
    final username = reader.readString();
    final encryptedPassword = reader.readString();
    final notes = reader.readString();
    final category = reader.readString();
    final tags = reader.readList().cast<String>();
    final createdAt = reader.readDateTime();
    final updatedAt = reader.readDateTime();

    return PasswordEntry(
      id: id,
      website: website,
      username: username,
      encryptedPassword: encryptedPassword,
      notes: notes.isEmpty ? null : notes,
      category: category.isEmpty ? null : category,
      tags: tags,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  @override
  void write(BinaryWriter writer, PasswordEntry obj) {
    writer.writeString(obj.id);
    writer.writeString(obj.website);
    writer.writeString(obj.username);
    writer.writeString(obj.encryptedPassword);
    writer.writeString(obj.notes ?? '');
    writer.writeString(obj.category ?? '');
    writer.writeList(obj.tags);
    writer.writeDateTime(obj.createdAt);
    writer.writeDateTime(obj.updatedAt);
  }
}
