import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../HomePage/home_page_controller.dart';

const traditionalChinese = Locale.fromSubtags(
  languageCode: 'zh',
  scriptCode: 'Hant',
);

class SettingsPageController {
  const SettingsPageController(this.journal, this.locale);

  final HomePageController journal;
  final ValueNotifier<Locale> locale;

  Future<PackageInfo> get version => PackageInfo.fromPlatform();
  Future<int> get storageBytes => journal.store.storageBytes();

  Future<void> setLocale(Locale value) async {
    await journal.store.saveLanguage(value.toLanguageTag());
    locale.value = value;
  }

  Future<void> clearJournal() => journal.clear();
}
