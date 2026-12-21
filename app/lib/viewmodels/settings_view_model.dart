import 'dart:ui' show Locale, PlatformDispatcher;

import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';

import '../l10n/app_localizations.dart';
import '../models/user_settings.dart';
import '../services/storage_service.dart';

/// The user's own details from Settings (name and age) and the app's
/// language.
class SettingsViewModel extends ChangeNotifier {
  SettingsViewModel(this._storage) {
    Intl.defaultLocale = languageCode;
  }

  /// The languages the app has texts for.
  static const languages = ['tr', 'en'];

  final StorageService _storage;
  UserSettings _settings = const UserSettings();

  /// Null until the user picks a language: then the phone's language is used.
  String? _languageCode;

  String? get name => _settings.name;
  int? get age => _settings.age;

  /// 'tr' or 'en'.
  String get languageCode => _languageCode ?? phoneLanguage();

  /// The texts of the app in the current language.
  AppLocalizations get strings => lookupAppLocalizations(Locale(languageCode));

  /// Turkish if the phone is set to Turkish, otherwise English.
  static String phoneLanguage() =>
      PlatformDispatcher.instance.locale.languageCode == 'tr' ? 'tr' : 'en';

  Future<void> load() async {
    _settings = await _storage.loadSettings();
    _languageCode = await _storage.loadLanguage();
    // Numbers and money follow the language too: ₺12.345,60 in Turkish.
    Intl.defaultLocale = languageCode;
    notifyListeners();
  }

  Future<void> setLanguage(String code) async {
    if (!languages.contains(code)) return;
    _languageCode = code;
    Intl.defaultLocale = code;
    notifyListeners();
    await _storage.saveLanguage(code);
  }

  Future<void> save({String? name, int? age}) async {
    final trimmed = name?.trim();
    _settings = UserSettings(
      name: (trimmed == null || trimmed.isEmpty) ? null : trimmed,
      age: age,
    );
    await _storage.saveSettings(_settings);
    notifyListeners();
  }

  /// Forgets the details, e.g. when the user signs out, so the next
  /// person on this phone is not greeted with the old name.
  Future<void> clear() => save();
}

/// Checks the age typed in Settings. Empty is allowed (not given).
/// Messages are in English unless [strings] is given.
String? validateAge(String? value, [AppLocalizations? strings]) {
  final l = strings ?? lookupAppLocalizations(const Locale('en'));
  final text = value?.trim() ?? '';
  if (text.isEmpty) return null;
  final age = int.tryParse(text);
  if (age == null) return l.ageWholeNumber;
  if (age < UserSettings.minAge || age > UserSettings.maxAge) {
    return l.ageRange('${UserSettings.minAge}', '${UserSettings.maxAge}');
  }
  return null;
}
