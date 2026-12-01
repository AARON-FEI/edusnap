import 'package:flutter/material.dart';

import '../../Models/journal_entry.dart';
import '../../Utils/journal_ui.dart';

class JournalCardController {
  const JournalCardController(this.entry, this.onOpen);

  final JournalEntry entry;
  final ValueChanged<JournalEntry> onOpen;

  void open() => onOpen(entry);

  String dateLabel(BuildContext context) => createdOn(context, entry.createdAt);
}
