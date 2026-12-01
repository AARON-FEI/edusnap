import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../Utils/journal_ui.dart';
import '../../l10n/app_localizations.dart';
import '../../theme.dart';
import 'settings_page_controller.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key, required this.controller});

  final SettingsPageController controller;

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  late Future<int> _storageBytes = widget.controller.storageBytes;
  late final Future<PackageInfo> _version = widget.controller.version;
  bool _busy = false;

  Future<void> _changeLanguage(Locale value) async {
    setState(() => _busy = true);
    try {
      await widget.controller.setLocale(value);
    } catch (_) {
      if (mounted) showStorageError(context);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _clear() async {
    final strings = AppLocalizations.of(context)!;
    final first = await confirmAction(
      context,
      title: strings.formatFirstTitle,
      message: strings.formatFirstBody,
      action: strings.continueAction,
    );
    if (!first || !mounted) return;
    final finalChoice = await confirmAction(
      context,
      title: strings.formatFinalTitle,
      message: strings.formatFinalBody,
      action: strings.clearPermanently,
    );
    if (!finalChoice || !mounted) return;
    setState(() => _busy = true);
    try {
      await widget.controller.clearJournal();
    } catch (_) {
      if (mounted) showStorageError(context);
    } finally {
      if (mounted) {
        setState(() {
          _busy = false;
          _storageBytes = widget.controller.storageBytes;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: eduSnapAppBar(context, title: strings.settings),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Card(
                  child: ListTile(
                    title: Text(strings.language),
                    trailing: DropdownButton<Locale>(
                      value: widget.controller.locale.value,
                      onChanged: _busy
                          ? null
                          : (value) {
                              if (value != null) _changeLanguage(value);
                            },
                      items: const [
                        DropdownMenuItem(
                          value: Locale('en'),
                          child: Text('English'),
                        ),
                        DropdownMenuItem(
                          value: traditionalChinese,
                          child: Text('繁體中文'),
                        ),
                      ],
                    ),
                  ),
                ),
                Card(
                  child: FutureBuilder<PackageInfo>(
                    future: _version,
                    builder: (context, snapshot) {
                      final info = snapshot.data;
                      return ListTile(
                        title: Text(strings.version),
                        subtitle: Text(
                          info != null
                              ? strings.versionLabel(
                                  info.version,
                                  info.buildNumber,
                                )
                              : snapshot.hasError
                              ? strings.versionUnavailable
                              : '…',
                        ),
                      );
                    },
                  ),
                ),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        FutureBuilder<int>(
                          future: _storageBytes,
                          builder: (context, snapshot) {
                            final bytes = snapshot.data;
                            final locale = Localizations.localeOf(context)
                                .toLanguageTag()
                                .replaceAll('-', '_');
                            final size = bytes == null
                                ? null
                                : NumberFormat(
                                    '0.##',
                                    locale,
                                  ).format(bytes / 1024);
                            return ListTile(
                              title: Text(strings.storage),
                              subtitle: Text(
                                size != null
                                    ? strings.storageUsed(size)
                                    : snapshot.hasError
                                    ? strings.versionUnavailable
                                    : '…',
                              ),
                            );
                          },
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: OutlinedButton.icon(
                            onPressed: _busy ? null : _clear,
                            icon: const Icon(Icons.delete_forever_outlined),
                            label: Text(strings.formatStorage),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
