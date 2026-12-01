import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../Component/journal_photo.dart';
import '../../Models/journal_entry.dart';
import '../../Utils/journal_store.dart';
import '../../Utils/journal_ui.dart';
import '../../l10n/app_localizations.dart';
import '../../theme.dart';
import 'add_page_controller.dart';

class AddPage extends StatefulWidget {
  const AddPage({
    super.key,
    required this.store,
    required this.saveDraft,
    this.entry,
    this.recoveredPhoto,
  });

  final JournalStore store;
  final Future<JournalEntry> Function(JournalDraft) saveDraft;
  final JournalEntry? entry;
  final Uint8List? recoveredPhoto;

  @override
  State<AddPage> createState() => _AddPageState();
}

class _AddPageState extends State<AddPage> {
  late final _controller = AddPageController(
    widget.entry,
    recoveredPhoto: widget.recoveredPhoto,
  );
  late final _title = TextEditingController(text: widget.entry?.title);
  late final _note = TextEditingController(text: widget.entry?.note);
  bool _picking = false;
  bool _saving = false;

  @override
  void dispose() {
    _title.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _choosePhoto() async {
    final strings = AppLocalizations.of(context)!;
    final canUseCamera =
        kIsWeb ||
        defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS;
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (canUseCamera)
              ListTile(
                leading: const Icon(Icons.camera_alt_outlined),
                title: Text(strings.camera),
                onTap: () => Navigator.pop(context, ImageSource.camera),
              ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: Text(strings.gallery),
              onTap: () => Navigator.pop(context, ImageSource.gallery),
            ),
          ],
        ),
      ),
    );
    if (source == null || !mounted) return;
    setState(() => _picking = true);
    try {
      await _controller.pickPhoto(source);
    } on PhotoPermissionDenied {
      if (!mounted) return;
      if (await confirmAction(
        context,
        title: strings.addPhoto,
        message: strings.photoPermission,
        action: strings.openSystemSettings,
      )) {
        await openAppSettings();
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(strings.photoError)));
      }
    } finally {
      if (mounted) setState(() => _picking = false);
    }
  }

  Future<void> _save() async {
    if (_saving || _picking) return;
    final draft = _controller.draft(_title.text, _note.text);
    if (draft != null) {
      setState(() => _saving = true);
      try {
        final saved = await widget.saveDraft(draft);
        if (!mounted) return;
        ScaffoldMessenger.of(context).hideCurrentSnackBar();
        Navigator.of(context).pop(saved);
      } catch (_) {
        if (mounted) showStorageError(context);
      } finally {
        if (mounted) setState(() => _saving = false);
      }
      return;
    }
    final strings = AppLocalizations.of(context)!;
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        content: Text(strings.missingTitle),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(strings.ok),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final hasPhoto =
        _controller.photoPath != null || _controller.newPhoto != null;
    final busy = _picking || _saving;
    final page = Scaffold(
      appBar: eduSnapAppBar(
        context,
        title: widget.entry == null ? strings.newEntry : strings.editEntry,
      ),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                TextFormField(
                  controller: _title,
                  readOnly: _saving,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: InputDecoration(labelText: strings.entryTitle),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _note,
                  readOnly: _saving,
                  textCapitalization: TextCapitalization.sentences,
                  minLines: 3,
                  maxLines: 8,
                  decoration: InputDecoration(labelText: strings.note),
                ),
                const SizedBox(height: 24),
                if (hasPhoto)
                  SizedBox(
                    height: 220,
                    child: JournalPhoto(
                      store: widget.store,
                      path: _controller.photoPath,
                      bytes: _controller.newPhoto,
                    ),
                  ),
                Wrap(
                  spacing: 8,
                  children: [
                    TextButton.icon(
                      onPressed: busy ? null : _choosePhoto,
                      icon: const Icon(Icons.add_a_photo_outlined),
                      label: Text(
                        hasPhoto ? strings.changePhoto : strings.addPhoto,
                      ),
                    ),
                    if (hasPhoto)
                      TextButton(
                        onPressed: busy
                            ? null
                            : () => setState(_controller.removePhoto),
                        child: Text(strings.removePhoto),
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: busy ? null : _save,
                  child: Text(strings.save),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    return PopScope<JournalEntry>(canPop: !_saving, child: page);
  }
}
