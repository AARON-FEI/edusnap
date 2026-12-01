import 'package:flutter/material.dart';

import '../../Component/journal_photo.dart';
import '../../Models/journal_entry.dart';
import '../../Utils/journal_ui.dart';
import '../../l10n/app_localizations.dart';
import '../../theme.dart';
import '../Add/add_page.dart';
import 'detail_page_controller.dart';

class DetailPage extends StatelessWidget {
  const DetailPage({super.key, required this.controller});

  final DetailPageController controller;

  Future<void> _edit(BuildContext context, JournalEntry entry) async {
    final draft = await Navigator.of(context).push<JournalDraft>(
      MaterialPageRoute(
        builder: (context) =>
            AddPage(store: controller.journal.store, entry: entry),
      ),
    );
    if (draft == null || !context.mounted) return;
    try {
      await controller.save(draft);
    } catch (_) {
      if (context.mounted) showStorageError(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    return ListenableBuilder(
      listenable: controller.journal,
      builder: (context, child) {
        final entry = controller.entry;
        return Scaffold(
          appBar: eduSnapAppBar(
            context,
            title: strings.detail,
            actions: [
              IconButton(
                tooltip: strings.edit,
                onPressed: entry == null || controller.journal.busy
                    ? null
                    : () => _edit(context, entry),
                icon: const Icon(Icons.edit_outlined),
              ),
            ],
          ),
          body: entry == null
              ? Center(child: Text(strings.emptyJournal))
              : SafeArea(
                  child: Align(
                    alignment: Alignment.topCenter,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 760),
                      child: ListView(
                        padding: const EdgeInsets.all(24),
                        children: [
                          Text(
                            entry.title,
                            style: Theme.of(context).textTheme.headlineMedium,
                          ),
                          const SizedBox(height: 6),
                          Text(createdOn(context, entry.createdAt)),
                          const SizedBox(height: 20),
                          SizedBox(
                            height: 260,
                            child: JournalPhoto(
                              store: controller.journal.store,
                              path: entry.photoPath,
                            ),
                          ),
                          if (entry.note.isNotEmpty) ...[
                            const SizedBox(height: 20),
                            SelectableText(entry.note),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
        );
      },
    );
  }
}
