import 'dart:async';

import 'package:edusnap/Models/journal_entry.dart';
import 'package:edusnap/Utils/journal_store.dart';
import 'package:edusnap/main.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

class _DuoTestStore extends JournalStore {
  @override
  Future<List<JournalEntry>?> loadEntries() async => [
    JournalEntry(
      id: 'duo',
      title: 'Duo sample',
      note: '',
      createdAt: DateTime(2026),
    ),
  ];

  @override
  Future<String?> readLanguage() async => null;

  @override
  Future<void> saveLanguage(String language) async {}

  @override
  Future<int> storageBytes() async => 0;
}

void main() {
  testWidgets(
    'Duo fold, native Back, and Flutter fallback follow the app locale',
    (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(900, 760);
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      const rail = MethodChannel('itchi_flutter_duo_layout/side_back');
      const fold = MethodChannel('itchi_flutter_duo_layout/fold');
      const codec = StandardMethodCodec();
      var railAvailable = false;
      List<Object?> items = [];
      messenger.setMockMethodCallHandler(rail, (call) async {
        items = (call.arguments as Map)['items'] as List<Object?>;
        return {'status': railAvailable ? 'available' : 'unsupportedPlatform'};
      });
      messenger.setMockMethodCallHandler(fold, (call) async => null);

      Future<void> tap(Finder target) async {
        await tester.tap(target);
        await tester.pumpAndSettle();
      }

      try {
        await tester.pumpWidget(MyApp(store: _DuoTestStore()));
        await tester.pumpAndSettle();
        expect(find.byType(GridView), findsNothing);
        await tap(find.text('Duo sample'));
        expect(find.byType(BackButton), findsOneWidget);
        await tap(find.byType(BackButton));

        railAvailable = true;
        unawaited(
          messenger.handlePlatformMessage(
            fold.name,
            codec.encodeSuccessEnvelope({
              'version': 1,
              'availability': 'available',
              'pose': 'fullyOpen',
            }),
            (_) {},
          ),
        );
        await tester.pumpAndSettle();
        expect(find.byType(GridView), findsOneWidget);
        await tap(find.text('Duo sample'));
        expect(find.byType(BackButton), findsNothing);
        expect((items.single as Map)['placement'], 'trailing');

        unawaited(
          messenger.handlePlatformMessage(
            rail.name,
            codec.encodeMethodCall(
              const MethodCall('onItemTap', {'id': 'back'}),
            ),
            (_) {},
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('Journal'), findsOneWidget);
        expect(items, isEmpty);

        await tap(find.byTooltip('Settings'));
        expect((items.single as Map)['accessibilityLabel'], 'Back');
        await tap(find.text('English'));
        await tap(find.text('繁體中文').last);
        final context = tester.element(find.byType(AppBar));
        final translated = MaterialLocalizations.of(context).backButtonTooltip;
        expect(translated, isNot('Back'));
        expect((items.single as Map)['accessibilityLabel'], translated);
      } finally {
        await tester.pumpWidget(const SizedBox());
        await tester.pumpAndSettle();
        messenger.setMockMethodCallHandler(rail, null);
        messenger.setMockMethodCallHandler(fold, null);
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
        debugDefaultTargetPlatformOverride = null;
      }
    },
  );
}
