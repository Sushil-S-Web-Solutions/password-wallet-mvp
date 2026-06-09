import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:hive/hive.dart';

part 'password_entry.freezed.dart';
part 'password_entry.g.dart';

@freezed
class PasswordEntry with _$PasswordEntry {
  @HiveType(typeId: 1)
  const factory PasswordEntry({
    @HiveField(0) required String id,
    @HiveField(1) required String website,
    @HiveField(2) required String username,
    @HiveField(3) required String encryptedPassword,
    @HiveField(4) String? notes,
    @HiveField(5) String? category,
    @HiveField(6) @Default([]) List<String> tags,
    @HiveField(7) required DateTime createdAt,
    @HiveField(8) required DateTime updatedAt,
  }) = _PasswordEntry;

  factory PasswordEntry.fromJson(Map<String, dynamic> json) =>
      _$PasswordEntryFromJson(json);
}
