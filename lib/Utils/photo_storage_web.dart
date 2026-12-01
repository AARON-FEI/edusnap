import 'dart:convert';
import 'dart:typed_data';

import 'package:shared_preferences/shared_preferences.dart';

const _prefix = 'edusnap.photo.';
final _preferences = SharedPreferencesAsync();

Future<void> writePhoto(String name, Uint8List bytes) =>
    _preferences.setString('$_prefix$name', base64Encode(bytes));

Future<Uint8List?> readPhoto(String name) async {
  final value = await _preferences.getString('$_prefix$name');
  return value == null ? null : base64Decode(value);
}

Future<void> deletePhoto(String name) => _preferences.remove('$_prefix$name');

Future<Set<String>> _photoKeys() async => (await _preferences.getKeys())
    .where((key) => key.startsWith(_prefix))
    .toSet();

Future<int> photoStorageBytes() async {
  var bytes = 0;
  for (final key in await _photoKeys()) {
    final value = await _preferences.getString(key);
    if (value != null) bytes += utf8.encode(value).length;
  }
  return bytes;
}

Future<void> clearPhotos() async =>
    _preferences.clear(allowList: await _photoKeys());
