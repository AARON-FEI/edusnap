import 'dart:io';
import 'dart:typed_data';

import 'package:path_provider/path_provider.dart';

Future<Directory> _photoDirectory() async {
  final root = await getApplicationSupportDirectory();
  return Directory('${root.path}/edusnap_photos');
}

Future<File> _photoFile(String name) async {
  if (!RegExp(r'^[a-z0-9-]+\.photo$').hasMatch(name)) {
    throw FormatException('Invalid stored photo name', name);
  }
  return File('${(await _photoDirectory()).path}/$name');
}

Future<void> writePhoto(String name, Uint8List bytes) async {
  final file = await _photoFile(name);
  await file.parent.create(recursive: true);
  await file.writeAsBytes(bytes, flush: true);
}

Future<Uint8List?> readPhoto(String name) async {
  final file = await _photoFile(name);
  return await file.exists() ? file.readAsBytes() : null;
}

Future<void> deletePhoto(String name) async {
  final file = await _photoFile(name);
  if (await file.exists()) await file.delete();
}

Future<int> photoStorageBytes() async {
  final directory = await _photoDirectory();
  if (!await directory.exists()) return 0;
  var bytes = 0;
  await for (final item in directory.list(followLinks: false)) {
    if (item is File) bytes += await item.length();
  }
  return bytes;
}

Future<void> clearPhotos() async {
  final directory = await _photoDirectory();
  if (await directory.exists()) await directory.delete(recursive: true);
}
