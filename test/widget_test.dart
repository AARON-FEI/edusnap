import 'dart:typed_data';

import 'package:edusnap/Models/journal_entry.dart';
import 'package:edusnap/Utils/journal_store.dart';
import 'package:edusnap/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';

class _MemoryStore extends JournalStore {
  List<JournalEntry>? _entries;
  String? _locale;
  bool photosCleared = false;
  bool rejectWrites = false;

  @override
  Future<List<JournalEntry>?> loadEntries() async => _entries;

  @override
  Future<void> saveEntries(List<JournalEntry> entries) async {
    if (rejectWrites) throw StateError('Storage is unavailable');
    _entries = List.of(entries);
  }

  @override
  Future<String?> readLanguage() async => _locale;

  @override
  Future<void> saveLanguage(String language) async {
    _locale = language;
  }

  @override
  Future<int> storageBytes() async => _entries?.isNotEmpty == true ? 1024 : 0;

  @override
  Future<Uint8List?> readPhoto(String path) async => null;

  @override
  Future<void> clearPhotos() async {
    photosCleared = true;
  }
}

Future<void> _start(WidgetTester tester, _MemoryStore store) async {
  await tester.pumpWidget(MyApp(store: store));
  await tester.pumpAndSettle();
}

Future<void> _tap(WidgetTester tester, Finder target) async {
  await tester.tap(target);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('Validates, adds, edits, reloads, and swipe-deletes an entry', (
    tester,
  ) async {
    final store = _MemoryStore();
    await _start(tester, store);
    expect(find.byType(Dismissible), findsNWidgets(3));
    expect(
      tester.widget<AppBar>(find.byType(AppBar)).title,
      isA<Text>().having((text) => text.data, 'title', 'Journal'),
    );
    expect(
      Theme.of(tester.element(find.byType(AppBar))).appBarTheme.backgroundColor,
      const Color(0xFF14243A),
    );

    await _tap(tester, find.byTooltip('New entry'));
    await _tap(tester, find.text('Save'));
    expect(find.text('Enter a title to save this entry.'), findsOneWidget);
    await _tap(tester, find.text('OK'));
    await tester.enterText(find.byType(TextFormField).first, ' First entry ');
    await tester.enterText(find.byType(TextFormField).last, 'Original note');
    await _tap(tester, find.text('Save'));
    expect(find.text('First entry'), findsOneWidget);

    await _tap(tester, find.text('First entry'));
    expect(find.text('Original note'), findsOneWidget);
    expect(find.textContaining('Created on'), findsOneWidget);
    await _tap(tester, find.byTooltip('Edit'));
    expect(find.text('First entry'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField).first, 'Edited entry');
    await _tap(tester, find.text('Save'));
    expect(find.text('Edited entry'), findsOneWidget);
    await _tap(tester, find.byTooltip('Back'));
    expect(find.text('Edited entry'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    await _start(tester, store);
    expect(find.text('Edited entry'), findsOneWidget);
    final first = find.byType(Dismissible).first;
    await tester.drag(first, const Offset(-550, 0));
    await tester.pumpAndSettle();
    expect(find.text('Delete this entry?'), findsOneWidget);
    await _tap(tester, find.text('Delete'));
    expect(find.text('Edited entry'), findsNothing);
    expect(find.byType(Dismissible), findsNWidgets(3));
  });

  testWidgets('Keeps the edit draft open when storage rejects the write', (
    tester,
  ) async {
    final store = _MemoryStore();
    await _start(tester, store);
    await _tap(tester, find.text('Flutter workshop'));
    await _tap(tester, find.byTooltip('Edit'));
    await tester.enterText(find.byType(TextFormField).first, 'Keep this title');
    await tester.enterText(find.byType(TextFormField).last, 'Keep this note');

    store.rejectWrites = true;
    await _tap(tester, find.text('Save'));
    expect(find.text('Edit entry'), findsOneWidget);
    expect(find.text('Keep this title'), findsOneWidget);
    expect(find.text('Keep this note'), findsOneWidget);
    expect(
      find.textContaining('could not finish the storage operation'),
      findsOneWidget,
    );

    store.rejectWrites = false;
    await _tap(tester, find.text('Save'));
    expect(find.text('Entry'), findsOneWidget);
    expect(find.text('Keep this title'), findsOneWidget);
    await _tap(tester, find.byTooltip('Back'));
    expect(find.text('Keep this title'), findsOneWidget);
  });

  testWidgets('Persists language and clears storage after both confirmations', (
    tester,
  ) async {
    PackageInfo.setMockInitialValues(
      appName: 'EduSnap',
      packageName: 'com.example.edusnap',
      version: '1.1.0',
      buildNumber: '2',
      buildSignature: '',
    );
    final store = _MemoryStore();
    await _start(tester, store);
    await _tap(tester, find.byTooltip('Settings'));
    expect(find.text('1.1.0 (build 2)'), findsOneWidget);
    expect(find.text('1 KB used'), findsOneWidget);

    await _tap(tester, find.text('Clear all entries and photos'));
    await _tap(tester, find.text('Cancel'));
    expect(store.photosCleared, isFalse);
    expect(find.text('1 KB used'), findsOneWidget);

    await _tap(tester, find.text('Clear all entries and photos'));
    await _tap(tester, find.text('Continue'));
    await _tap(tester, find.text('Cancel'));
    expect(store.photosCleared, isFalse);
    await _tap(tester, find.text('Clear all entries and photos'));
    await _tap(tester, find.text('Continue'));
    await _tap(tester, find.text('Clear permanently'));
    expect(store.photosCleared, isTrue);
    expect(find.text('0 KB used'), findsOneWidget);

    await _tap(tester, find.text('English'));
    await _tap(tester, find.text('繁體中文').last);
    expect(find.text('設定'), findsOneWidget);
    expect(find.text('已使用 0 KB'), findsOneWidget);
    final theme = Theme.of(tester.element(find.text('已使用 0 KB')));
    expect(
      theme.textTheme.bodyMedium?.fontFamilyFallback,
      contains('Noto Sans TC'),
    );

    await tester.pumpWidget(const SizedBox());
    await _start(tester, store);
    expect(find.text('日記'), findsOneWidget);
    expect(find.text('還沒有日記。點選「＋」新增一則。'), findsOneWidget);
  });
}
