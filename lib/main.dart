import 'dart:async';

import 'package:flutter/material.dart';

import 'Pages/HomePage/home_page.dart';
import 'Pages/HomePage/home_page_controller.dart';
import 'Pages/Settings/settings_page_controller.dart';
import 'Utils/duo_layout.dart';
import 'Utils/journal_store.dart';
import 'l10n/app_localizations.dart';
import 'theme.dart';

void main() => runApp(const MyApp());

class MyApp extends StatefulWidget {
  const MyApp({super.key, this.store});

  final JournalStore? store;

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late final _store = widget.store ?? JournalStore();
  late final _journal = HomePageController(_store);
  final _locale = ValueNotifier(const Locale('en'));
  late final _duo = DuoLayoutController();

  @override
  void initState() {
    super.initState();
    unawaited(_loadLanguage());
  }

  Future<void> _loadLanguage() async {
    try {
      final saved = await _store.readLanguage();
      if (mounted && saved == traditionalChinese.toLanguageTag()) {
        _locale.value = traditionalChinese;
      }
    } catch (_) {
      // Use English if the saved preference cannot be read.
    }
  }

  @override
  void dispose() {
    _journal.dispose();
    _duo.dispose();
    _locale.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: _locale,
      builder: (context, locale, child) => MaterialApp(
        title: 'EduSnap',
        debugShowCheckedModeBanner: false,
        theme: eduSnapTheme,
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: const [Locale('en'), traditionalChinese],
        navigatorObservers: [_duo],
        builder: (context, child) {
          _duo.updateBackLabel(
            MaterialLocalizations.of(context).backButtonTooltip,
          );
          return ListenableBuilder(
            listenable: _duo,
            child: child,
            builder: (context, navigator) => DuoLayout(
              railBackVisible: _duo.railBackVisible,
              fullyOpen: _duo.fullyOpen,
              child: navigator!,
            ),
          );
        },
        home: HomePage(controller: _journal, locale: _locale),
      ),
    );
  }
}
