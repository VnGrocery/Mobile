import 'package:flutter/material.dart';

import 'package:vngrocery/core/storage/hive_storage_service.dart';

/// Manages application-wide locale state, synchronising changes with persistent
/// Hive storage so the user's chosen language survives restarts.
class LocaleController {
  LocaleController._();

  static final LocaleController instance = LocaleController._();

  /// Default to Vietnamese if no preference was stored.
  final ValueNotifier<Locale> locale = ValueNotifier<Locale>(
    const Locale('vi'),
  );

  /// Restores any previously saved language choice from storage.
  void init() {
    final saved = HiveStorageService.savedLocale;
    if (saved == 'en' || saved == 'vi') {
      locale.value = Locale(saved!);
    }
  }

  /// Changes the application language and saves the preference.
  void setLocale(Locale newLocale) {
    if (locale.value == newLocale) return;
    locale.value = newLocale;
    HiveStorageService.saveLocale(newLocale.languageCode);
  }

  bool get isVietnamese => locale.value.languageCode == 'vi';
  bool get isEnglish => locale.value.languageCode == 'en';
}
