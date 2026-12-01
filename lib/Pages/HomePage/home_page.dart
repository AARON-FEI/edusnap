import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../Component/JournalCard/journal_card.dart';
import '../../Component/JournalCard/journal_card_controller.dart';
import '../../Models/journal_entry.dart';
import '../../Utils/duo_layout.dart';
import '../../Utils/journal_ui.dart';
import '../../l10n/app_localizations.dart';
import '../../theme.dart';
import '../Add/add_page.dart';
import '../Detail/detail_page.dart';
import '../Detail/detail_page_controller.dart';
import '../Settings/settings_page.dart';
import '../Settings/settings_page_controller.dart';
import 'home_page_controller.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key, required this.controller, required this.locale});

  final HomePageController controller;
  final ValueNotifier<Locale> locale;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  HomePageController get _journal => widget.controller;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    await _journal.load();
    if (kIsWeb ||
        defaultTargetPlatform != TargetPlatform.android ||
        !mounted ||
        _journal.loadFailed) {
      return;
    }
    try {
      final lost = await ImagePicker().retrieveLostData();
      final image = lost.files?.firstOrNull;
      if (image == null) return;
      final bytes = await image.readAsBytes();
      if (mounted && ModalRoute.of(context)?.isCurrent == true) {
        await _add(recoveredPhoto: bytes);
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context)!.photoError)),
        );
      }
    }
  }

  void _open(JournalEntry entry) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) =>
            DetailPage(controller: DetailPageController(_journal, entry.id)),
      ),
    );
  }

  Future<void> _add({Uint8List? recoveredPhoto}) async {
    final draft = await Navigator.of(context).push<JournalDraft>(
      MaterialPageRoute(
        builder: (context) =>
            AddPage(store: _journal.store, recoveredPhoto: recoveredPhoto),
      ),
    );
    if (draft == null || !mounted) return;
    try {
      await _journal.save(draft);
    } catch (_) {
      if (mounted) showStorageError(context);
    }
  }

  Future<void> _delete(JournalEntry entry) async {
    try {
      await _journal.delete(entry);
    } catch (_) {
      if (mounted) showStorageError(context);
    }
  }

  void _openSettings() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => SettingsPage(
          controller: SettingsPageController(_journal, widget.locale),
        ),
      ),
    );
  }

  Widget _card(BuildContext context, JournalEntry entry) {
    final strings = AppLocalizations.of(context)!;
    final colors = Theme.of(context).colorScheme;
    return Dismissible(
      key: ValueKey(entry.id),
      direction: _journal.busy
          ? DismissDirection.none
          : DismissDirection.endToStart,
      background: Container(
        alignment: AlignmentDirectional.centerEnd,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        decoration: BoxDecoration(
          color: colors.errorContainer,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(Icons.delete_outline, color: colors.onErrorContainer),
      ),
      confirmDismiss: (direction) async {
        final confirmed = await confirmAction(
          context,
          title: strings.deleteTitle,
          message: strings.deleteBody,
          action: strings.delete,
        );
        if (confirmed && mounted) await _delete(entry);
        return false;
      },
      child: JournalCard(
        controller: JournalCardController(entry, _open),
        store: _journal.store,
      ),
    );
  }

  Widget _body(BuildContext context, AppLocalizations strings) {
    if (_journal.loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_journal.loadFailed) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(strings.storageError),
            ElevatedButton(onPressed: _load, child: Text(strings.retry)),
          ],
        ),
      );
    }
    final entries = _journal.entries;
    if (entries.isEmpty) return Center(child: Text(strings.emptyJournal));

    return SafeArea(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final expanded =
              DuoLayout.of(context).fullyOpen && constraints.maxWidth >= 640;
          final padding = const EdgeInsets.all(16);
          if (expanded) {
            return GridView.builder(
              padding: padding,
              itemCount: entries.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 8,
                mainAxisExtent: 88,
              ),
              itemBuilder: (context, index) => _card(context, entries[index]),
            );
          }
          return Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: ListView.builder(
                padding: padding,
                itemCount: entries.length,
                itemBuilder: (context, index) => _card(context, entries[index]),
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    return ListenableBuilder(
      listenable: _journal,
      builder: (context, child) {
        final ready =
            !_journal.loading && !_journal.loadFailed && !_journal.busy;
        return Scaffold(
          appBar: eduSnapAppBar(
            context,
            title: strings.journal,
            leading: IconButton(
              tooltip: strings.settings,
              onPressed: _journal.loading || _journal.busy
                  ? null
                  : _openSettings,
              icon: const Icon(Icons.settings_outlined),
            ),
            actions: [
              IconButton(
                tooltip: strings.newEntry,
                onPressed: ready ? _add : null,
                icon: const Icon(Icons.add),
              ),
            ],
          ),
          body: _body(context, strings),
        );
      },
    );
  }
}
