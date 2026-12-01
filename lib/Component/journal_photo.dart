import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../Utils/journal_store.dart';
import '../l10n/app_localizations.dart';

class JournalPhoto extends StatefulWidget {
  const JournalPhoto({
    super.key,
    required this.store,
    required this.path,
    this.bytes,
    this.compact = false,
  });

  final JournalStore store;
  final String? path;
  final Uint8List? bytes;
  final bool compact;

  @override
  State<JournalPhoto> createState() => _JournalPhotoState();
}

class _JournalPhotoState extends State<JournalPhoto> {
  Future<Uint8List?>? _storedPhoto;

  @override
  void initState() {
    super.initState();
    _loadPhoto();
  }

  @override
  void didUpdateWidget(covariant JournalPhoto oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.path != oldWidget.path || widget.store != oldWidget.store) {
      _loadPhoto();
    }
  }

  void _loadPhoto() {
    final path = widget.path;
    _storedPhoto = path == null ? null : widget.store.readPhoto(path);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final strings = AppLocalizations.of(context)!;
    final placeholder = ColoredBox(
      color: theme.colorScheme.primary.withValues(alpha: 0.07),
      child: Center(
        child: widget.compact
            ? Icon(Icons.photo_outlined, semanticLabel: strings.noPhoto)
            : Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.photo_outlined, size: 32),
                  const SizedBox(height: 8),
                  Text(strings.noPhoto),
                ],
              ),
      ),
    );
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: FutureBuilder<Uint8List?>(
        future: _storedPhoto,
        builder: (context, snapshot) {
          final bytes = widget.bytes ?? snapshot.data;
          if (bytes == null) return placeholder;
          return Image.memory(
            bytes,
            fit: BoxFit.cover,
            width: double.infinity,
            height: double.infinity,
            errorBuilder: (context, error, stackTrace) => placeholder,
          );
        },
      ),
    );
  }
}
