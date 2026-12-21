import 'package:flutter/foundation.dart';

import '../models/user_settings.dart';
import '../services/storage_service.dart';

/// The user's own details from Settings: name and age.
class SettingsViewModel extends ChangeNotifier {
  SettingsViewModel(this._storage);

  final StorageService _storage;
  UserSettings _settings = const UserSettings();

  String? get name => _settings.name;
  int? get age => _settings.age;

  Future<void> load() async {
    _settings = await _storage.loadSettings();
    notifyListeners();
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
String? validateAge(String? value) {
  final text = value?.trim() ?? '';
  if (text.isEmpty) return null;
  final age = int.tryParse(text);
  if (age == null) return 'Enter a whole number';
  if (age < UserSettings.minAge || age > UserSettings.maxAge) {
    return 'Between ${UserSettings.minAge} and ${UserSettings.maxAge}';
  }
  return null;
}
