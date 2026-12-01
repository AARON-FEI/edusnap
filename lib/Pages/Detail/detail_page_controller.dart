import '../../Models/journal_entry.dart';
import '../HomePage/home_page_controller.dart';

class DetailPageController {
  const DetailPageController(this.journal, this.entryId);

  final HomePageController journal;
  final String entryId;

  JournalEntry? get entry => journal.find(entryId);

  Future<JournalEntry> save(JournalDraft draft) => journal.save(draft);
}
