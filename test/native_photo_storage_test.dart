import 'dart:io';

import 'package:edusnap/Utils/journal_store.dart';
import 'package:edusnap/Utils/photo_storage_native.dart' as photos;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'Persists photo files, counts their bytes, and clears only attachments',
    () async {
      final root = await Directory.systemTemp.createTemp('edusnap-photos-');
      const channel = MethodChannel('plugins.flutter.io/path_provider');
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(channel, (call) async {
        expect(call.method, 'getApplicationSupportDirectory');
        return root.path;
      });
      addTearDown(() async {
        messenger.setMockMethodCallHandler(channel, null);
        await root.delete(recursive: true);
      });

      final unrelated = await File('${root.path}/unrelated.txt')
          .writeAsString('keep');
      final first = Uint8List.fromList([1, 2, 3]);
      final second = Uint8List.fromList([4, 5, 6, 7]);
      final initialStore = JournalStore();
      final firstPath = await initialStore.savePhoto(first);
      final secondPath = await initialStore.savePhoto(second);

      final reopenedStore = JournalStore();
      expect(await reopenedStore.readPhoto(firstPath), first);
      expect(await reopenedStore.readPhoto(secondPath), second);
      expect(await photos.photoStorageBytes(), first.length + second.length);

      await reopenedStore.discardPhoto(firstPath);
      expect(await reopenedStore.readPhoto(firstPath), isNull);
      expect(await photos.photoStorageBytes(), second.length);

      await reopenedStore.clearPhotos();
      expect(await reopenedStore.readPhoto(secondPath), isNull);
      expect(await photos.photoStorageBytes(), 0);
      expect(await unrelated.readAsString(), 'keep');
      await reopenedStore.clearPhotos();
    },
  );
}
