import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../Models/journal_entry.dart';
import '../../Utils/journal_store.dart';

class PhotoPermissionDenied implements Exception {}

class AddPageController {
  AddPageController(this.original, {Uint8List? recoveredPhoto})
    : photoPath = original?.photoPath,
      newPhoto = recoveredPhoto;

  final JournalEntry? original;
  final _picker = ImagePicker();
  String? photoPath;
  Uint8List? newPhoto;

  Future<void> pickPhoto(ImageSource source) async {
    if (!kIsWeb) {
      final camera = source == ImageSource.camera;
      final platform = defaultTargetPlatform;
      final permission = platform == TargetPlatform.iOS
          ? (camera ? Permission.camera : Permission.photos)
          : platform == TargetPlatform.android && camera
          ? Permission.camera
          : null;
      if (permission != null) {
        final status = await permission.request();
        if (!status.isGranted && !status.isLimited) {
          throw PhotoPermissionDenied();
        }
      }
    }

    final image = await _picker.pickImage(
      source: source,
      maxWidth: 1600,
      maxHeight: 1600,
      imageQuality: 82,
      requestFullMetadata: false,
    );
    if (image != null) {
      newPhoto = await image.readAsBytes();
      photoPath = null;
    }
  }

  void removePhoto() {
    photoPath = null;
    newPhoto = null;
  }

  JournalDraft? draft(String rawTitle, String note) {
    final title = rawTitle.trim();
    if (title.isEmpty) return null;
    return JournalDraft(
      JournalEntry(
        id: original?.id ?? newStorageId(),
        title: title,
        note: note.trim(),
        createdAt: original?.createdAt ?? DateTime.now(),
        photoPath: photoPath,
      ),
      newPhoto: newPhoto,
    );
  }
}
