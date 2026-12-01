import 'dart:typed_data';

class JournalEntry {
  const JournalEntry({
    required this.id,
    required this.title,
    required this.note,
    required this.createdAt,
    this.photoPath,
  });

  factory JournalEntry.fromJson(Map<String, dynamic> json) => JournalEntry(
    id: json['id'] as String,
    title: json['title'] as String,
    note: json['note'] as String,
    createdAt: DateTime.parse(json['createdAt'] as String),
    photoPath: json['photoPath'] as String?,
  );

  final String id;
  final String title;
  final String note;
  final DateTime createdAt;
  final String? photoPath;

  Map<String, Object?> toJson() => {
    'id': id,
    'title': title,
    'note': note,
    'createdAt': createdAt.toIso8601String(),
    'photoPath': photoPath,
  };

  JournalEntry withPhotoPath(String? path) => JournalEntry(
    id: id,
    title: title,
    note: note,
    createdAt: createdAt,
    photoPath: path,
  );
}

class JournalDraft {
  const JournalDraft(this.entry, {this.newPhoto});

  final JournalEntry entry;
  final Uint8List? newPhoto;
}
