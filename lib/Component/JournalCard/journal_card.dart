import 'package:flutter/material.dart';

import '../../Utils/journal_store.dart';
import '../journal_photo.dart';
import 'journal_card_controller.dart';

class JournalCard extends StatelessWidget {
  const JournalCard({super.key, required this.controller, required this.store});

  final JournalCardController controller;
  final JournalStore store;

  @override
  Widget build(BuildContext context) {
    final entry = controller.entry;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        onTap: controller.open,
        leading: SizedBox.square(
          dimension: 54,
          child: JournalPhoto(
            store: store,
            path: entry.photoPath,
            compact: true,
          ),
        ),
        title: Text(entry.title, maxLines: 1, overflow: TextOverflow.ellipsis),
        subtitle: Text(
          entry.note.isEmpty ? controller.dateLabel(context) : entry.note,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: const Icon(Icons.chevron_right),
      ),
    );
  }
}
