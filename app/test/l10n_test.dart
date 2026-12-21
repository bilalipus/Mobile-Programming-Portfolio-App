import 'dart:ui' show Locale;

import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:riskfolio/l10n/l10n.dart';
import 'package:riskfolio/models/asset.dart';
import 'package:riskfolio/models/risk_question.dart';
import 'package:riskfolio/services/storage_service.dart';
import 'package:riskfolio/viewmodels/greeting.dart';
import 'package:riskfolio/viewmodels/settings_view_model.dart';
import 'package:riskfolio/views/formatters.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final turkish = lookupAppLocalizations(const Locale('tr'));

  // Formatting follows Intl.defaultLocale; put it back after each test.
  tearDown(() => Intl.defaultLocale = null);

  test('money and percentages use Turkish separators in Turkish', () {
    Intl.defaultLocale = 'tr';
    expect(formatTry(12345.6), '₺12.345,60');
    expect(formatSignedTry(-500), '-₺500,00');
    expect(formatPercent(4.5), '+%4,50');
    expect(formatQuantity(2.5), '2,5');
  });

  test('and English separators in English', () {
    Intl.defaultLocale = 'en';
    expect(formatTry(12345.6), '₺12,345.60');
    expect(formatPercent(-4.5), '-4.50%');
    expect(formatQuantity(0.02), '0.02');
  });

  test('Turkish risk questions keep the same points as English ones', () {
    final english = buildRiskQuestions(englishStrings);
    final translated = buildRiskQuestions(turkish);
    expect(translated, hasLength(english.length));
    for (var i = 0; i < english.length; i++) {
      expect(
        translated[i].options.map((o) => o.points),
        english[i].options.map((o) => o.points),
      );
      expect(translated[i].text, isNot(english[i].text));
    }
  });

  test('names and greetings are translated', () {
    const coins = Asset(
      id: '1',
      type: AssetType.gold,
      symbol: 'GOLD',
      quantity: 2,
      purchasePrice: 4000,
      goldUnit: GoldUnit.quarter,
    );
    expect(assetName(turkish, coins), 'Çeyrek Altın');
    expect(assetName(englishStrings, coins), 'Quarter Gold');
    expect(
      greetingFor(DateTime(2026, 1, 1, 9), 'Bilal Aytepe', turkish),
      'Günaydın, Bilal',
    );
    expect(formatShare(turkish, 0.45), '%45');
    expect(formatShare(englishStrings, 0.45), '45%');
  });

  test('the chosen language is saved and switches the texts', () async {
    SharedPreferences.setMockInitialValues({});
    final settings = SettingsViewModel(StorageService());
    await settings.load();

    await settings.setLanguage('tr');
    expect(settings.strings.navHome, 'Ana Sayfa');
    expect(Intl.defaultLocale, 'tr');

    final reopened = SettingsViewModel(StorageService());
    await reopened.load();
    expect(reopened.languageCode, 'tr');

    // Signing out forgets name and age, but not the language.
    await reopened.clear();
    expect(reopened.languageCode, 'tr');
  });
}
