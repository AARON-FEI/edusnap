import 'package:flutter/foundation.dart';

import '../../Models/journal_entry.dart';
import '../../Utils/journal_store.dart';

class HomePageController extends ChangeNotifier {
  HomePageController(this.store);

  final JournalStore store;
  List<JournalEntry> _entries = [];
  bool loading = true;
  bool loadFailed = false;
  bool busy = false;
  bool _disposed = false;

  List<JournalEntry> get entries => List.unmodifiable(_entries);

  JournalEntry? find(String id) =>
      _entries.where((entry) => entry.id == id).firstOrNull;

  Future<void> load() async {
    loading = true;
    loadFailed = false;
    _refresh();
    try {
      final saved = await store.loadEntries();
      final entries = saved ?? _sampleEntries();
      if (saved == null) await store.saveEntries(entries);
      _entries = entries;
    } catch (_) {
      loadFailed = true;
    } finally {
      loading = false;
      _refresh();
    }
  }

  Future<JournalEntry> save(JournalDraft draft) async {
    if (busy) throw StateError('A journal operation is in progress');
    busy = true;
    _refresh();
    final previous = find(draft.entry.id);
    String? newPath;
    try {
      var entry = draft.entry;
      if (draft.newPhoto case final bytes?) {
        newPath = await store.savePhoto(bytes);
        entry = entry.withPhotoPath(newPath);
      }
      final updated = previous == null
          ? [entry, ..._entries]
          : [
              for (final item in _entries)
                if (item.id == entry.id) entry else item,
            ];
      await store.saveEntries(updated);
      _entries = updated;
      if (previous?.photoPath != entry.photoPath) {
        await store.discardPhoto(previous?.photoPath);
      }
      return entry;
    } catch (_) {
      await store.discardPhoto(newPath);
      rethrow;
    } finally {
      busy = false;
      _refresh();
    }
  }

  Future<void> delete(JournalEntry entry) async {
    if (busy) return;
    busy = true;
    final before = _entries;
    _entries = before.where((item) => item.id != entry.id).toList();
    _refresh();
    try {
      await store.saveEntries(_entries);
      await store.discardPhoto(entry.photoPath);
    } catch (_) {
      _entries = before;
      rethrow;
    } finally {
      busy = false;
      _refresh();
    }
  }

  Future<void> clear() async {
    if (busy) return;
    busy = true;
    _refresh();
    try {
      await store.saveEntries([]);
      _entries = [];
      await store.clearPhotos();
    } finally {
      busy = false;
      _refresh();
    }
  }

  void _refresh() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}

List<JournalEntry> _sampleEntries() {
  final today = DateTime.now();
  return [
    JournalEntry(
      id: 'sample-1',
      title: 'Flutter workshop',
      note: 'Build a photo journal and try saving the first entry.',
      createdAt: today,
    ),
    JournalEntry(
      id: 'sample-2',
      title: 'Campus walk',
      note: 'Look for a new place to study between classes.',
      createdAt: today.subtract(const Duration(days: 1)),
    ),
    JournalEntry(
      id: 'sample-3',
      title: 'Study group',
      note: 'Bring one question for the next session.',
      createdAt: today.subtract(const Duration(days: 2)),
    ),
  ];
}
