// Helpers around the generated AppLocalizations class: which language to
// use, and translated names for the app's enums.
//
// The texts themselves are in app_en.arb and app_tr.arb. Flutter turns
// them into app_localizations.dart when the app is built.

import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';

import '../models/asset.dart';
import '../models/return_period.dart';
import '../models/risk_question.dart';
import '../viewmodels/settings_view_model.dart';
import 'app_localizations.dart';

export 'app_localizations.dart';

/// English texts, for code that runs without a screen (tests, defaults).
final AppLocalizations englishStrings = lookupAppLocalizations(
  const Locale('en'),
);

extension L10nContext on BuildContext {
  /// The texts in the language chosen in Profile. Use it in build methods:
  /// the screen redraws when the language changes.
  AppLocalizations get l10n {
    try {
      return watch<SettingsViewModel>().strings;
    } on ProviderNotFoundException {
      return englishStrings; // e.g. a widget test without settings
    }
  }

  /// The same texts, read once: for button callbacks and other code that
  /// runs outside build.
  AppLocalizations get l10nOnce {
    try {
      return read<SettingsViewModel>().strings;
    } on ProviderNotFoundException {
      return englishStrings;
    }
  }
}

/// 0.45 -> "45%" in English, "%45" in Turkish.
String formatShare(AppLocalizations l, double share) {
  final number = (share * 100).round();
  return l.localeName.startsWith('tr') ? '%$number' : '$number%';
}

String assetTypeLabel(AppLocalizations l, AssetType type) => switch (type) {
  AssetType.bist => l.typeBist,
  AssetType.us => l.typeUs,
  AssetType.crypto => l.typeCrypto,
  AssetType.gold => l.typeGold,
  AssetType.silver => l.typeSilver,
  AssetType.forex => l.typeForex,
  AssetType.deposit => l.typeDeposit,
};

/// "BIST stocks", "gold"... as used inside a sentence.
String assetKindName(AppLocalizations l, AssetType type) => switch (type) {
  AssetType.bist => l.kindBist,
  AssetType.us => l.kindUs,
  AssetType.crypto => l.kindCrypto,
  AssetType.gold => l.kindGold,
  AssetType.silver => l.kindSilver,
  AssetType.forex => l.kindForex,
  AssetType.deposit => l.kindDeposit,
};

String goldUnitLabel(AppLocalizations l, GoldUnit unit) => switch (unit) {
  GoldUnit.gram => l.unitGram,
  GoldUnit.quarter => l.unitQuarter,
  GoldUnit.half => l.unitHalf,
  GoldUnit.full => l.unitFull,
};

/// How a holding is named on screen: "THYAO", "Quarter Gold", "Deposit 45%".
String assetName(AppLocalizations l, Asset asset) => switch (asset.type) {
  AssetType.bist || AssetType.us || AssetType.crypto => asset.symbol,
  AssetType.gold => l.goldName(goldUnitLabel(l, asset.goldUnit!)),
  AssetType.silver => l.silverName,
  AssetType.forex => asset.symbol,
  AssetType.deposit => l.depositName(
    _trimNumber(l, (asset.interestRate ?? 0) * 100),
  ),
};

/// The unit after the quantity: "10 shares", "4 pcs", "1500 USD".
String quantityUnitLabel(AppLocalizations l, Asset asset) => switch (asset.type) {
  AssetType.bist || AssetType.us => l.qtyShares,
  AssetType.crypto => asset.symbol,
  AssetType.gold => asset.goldUnit == GoldUnit.gram ? l.qtyGrams : l.qtyPieces,
  AssetType.silver => l.qtyGrams,
  AssetType.forex => asset.symbol,
  AssetType.deposit => 'TRY',
};

String returnPeriodLabel(AppLocalizations l, ReturnPeriod period) =>
    switch (period) {
      ReturnPeriod.day => l.period1D,
      ReturnPeriod.week => l.period1W,
      ReturnPeriod.all => l.periodAll,
    };

String riskDimensionLabel(AppLocalizations l, RiskDimension dimension) =>
    switch (dimension) {
      RiskDimension.capacity => l.dimensionCapacity,
      RiskDimension.tolerance => l.dimensionTolerance,
    };

/// How much portfolios at a risk level (1–7) typically swing in a year.
String riskLevelSwing(AppLocalizations l, int level) => [
  l.swing1,
  l.swing2,
  l.swing3,
  l.swing4,
  l.swing5,
  l.swing6,
  l.swing7,
][level - 1];

/// Full name of a currency code, e.g. USD -> US Dollar.
String currencyName(AppLocalizations l, String code) => switch (code) {
  'USD' => l.currencyUSD,
  'EUR' => l.currencyEUR,
  'GBP' => l.currencyGBP,
  'CHF' => l.currencyCHF,
  'JPY' => l.currencyJPY,
  'CAD' => l.currencyCAD,
  'AUD' => l.currencyAUD,
  'SAR' => l.currencySAR,
  _ => code,
};

/// 45.0 -> "45", 47.5 -> "47.5" (with a comma in Turkish: "47,5").
String _trimNumber(AppLocalizations l, double value) {
  final text = value == value.roundToDouble()
      ? value.toInt().toString()
      : value.toStringAsFixed(1);
  return l.localeName.startsWith('tr') ? text.replaceAll('.', ',') : text;
}
