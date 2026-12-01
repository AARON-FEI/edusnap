import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:shared_preferences/shared_preferences.dart';

import '../Models/journal_entry.dart';
import 'photo_storage_native.dart'
    if (dart.library.js_interop) 'photo_storage_web.dart'
    as photos;

String newStorageId() {
  final time = DateTime.now().microsecondsSinceEpoch.toRadixString(36);
  final nonce = Random.secure().nextInt(1 << 30).toRadixString(36);
  return '$time-$nonce';
}

class JournalStore {
  static const _journalKey = 'edusnap.journal';
  static const _languageKey = 'edusnap.language';

  late final _preferences = SharedPreferencesAsync();

  Future<List<JournalEntry>?> loadEntries() async {
    final stored = await _preferences.getString(_journalKey);
    if (stored == null) return null;
    return (jsonDecode(stored) as List)
        .map((entry) => JournalEntry.fromJson(entry as Map<String, dynamic>))
        .toList();
  }

  Future<void> saveEntries(List<JournalEntry> entries) =>
      _preferences.setString(
        _journalKey,
        jsonEncode(entries.map((entry) => entry.toJson()).toList()),
      );

  Future<Uint8List?> readPhoto(String path) => photos.readPhoto(path);

  Future<String> savePhoto(Uint8List bytes) async {
    final path = '${newStorageId()}.photo';
    try {
      await photos.writePhoto(path, bytes);
    } catch (_) {
      await discardPhoto(path);
      rethrow;
    }
    return path;
  }

  Future<void> discardPhoto(String? path) async {
    if (path == null) return;
    try {
      await photos.deletePhoto(path);
    } catch (_) {
      // The entry was already committed. A later format can remove the file.
    }
  }

  Future<void> clearPhotos() => photos.clearPhotos();

  Future<int> storageBytes() async {
    final journal = await _preferences.getString(_journalKey);
    final journalBytes = journal == null || journal == '[]'
        ? 0
        : utf8.encode(journal).length;
    return journalBytes + await photos.photoStorageBytes();
  }

  Future<String?> readLanguage() => _preferences.getString(_languageKey);

  Future<void> saveLanguage(String language) =>
      _preferences.setString(_languageKey, language);
}
