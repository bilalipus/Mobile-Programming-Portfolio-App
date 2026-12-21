import 'dart:ui' show Locale;

import '../l10n/l10n.dart';
import '../models/asset.dart';
import '../models/portfolio_risk.dart';
import 'asset_view_model.dart';
import 'risk_math.dart';

enum InsightLevel { warning, tip, good }

/// One suggestion about the portfolio, e.g. "Most of your money is in
/// one stock".
class Insight {
  const Insight(this.level, this.title, this.body);

  final InsightLevel level;
  final String title;
  final String body;
}

/// Typical share of growth assets (stocks and crypto) in a portfolio at
/// each risk level (1–7). The rest is in lower-risk assets such as
/// deposits, gold or foreign currency.
const typicalStockShare = [0.0, 0.10, 0.25, 0.45, 0.60, 0.75, 0.90];

/// Up to this risk level, crypto above [cryptoLimit] gets a warning.
const cryptoCautiousLevel = 4;
const cryptoLimit = 0.10;

/// A holding above this share of the portfolio counts as concentrated.
const concentrationLimit = 0.40;

/// Rule-based suggestions from the user's risk level, the measured
/// portfolio risk and how the money is spread. Most important first.
/// Texts are in English unless [strings] is given.
List<Insight> buildInsights({
  required int? profileLevel,
  required PortfolioRisk? risk,
  required Map<AssetType, double> valueByType,
  required List<AllocationSlice> holdings,
  AppLocalizations? strings,
}) {
  final total = valueByType.values.fold(0.0, (sum, v) => sum + v);
  if (total <= 0) return [];

  final l = strings ?? lookupAppLocalizations(const Locale('en'));
  final insights = <Insight>[];
  String pct(double share) => formatShare(l, share);
  // A holding's name in the user's language ("Quarter Gold", "Çeyrek Altın").
  String nameOf(AllocationSlice slice) => slice.asset != null
      ? assetName(l, slice.asset!)
      : slice.label == 'Other'
      ? l.otherSlice
      : slice.label;

  // 1. Portfolio risk vs the user's profile.
  if (profileLevel != null && risk != null) {
    switch (compareRisk(profile: profileLevel, portfolio: risk.riskClass)) {
      case RiskFit.riskier:
        insights.add(
          Insight(
            InsightLevel.warning,
            l.insRiskierTitle,
            l.insRiskierBody(
              pct(risk.annualVolatility),
              '${risk.riskClass}',
              '$profileLevel',
            ),
          ),
        );
      case RiskFit.safer:
        insights.add(
          Insight(
            InsightLevel.tip,
            l.insSaferTitle,
            l.insSaferBody('${risk.riskClass}', '$profileLevel'),
          ),
        );
      case RiskFit.fits:
        break;
    }
  }

  // 2. One market holding is too big a part of the portfolio. (A large
  // deposit cannot fall in price, so it does not count.)
  final market = holdings.where((h) => h.type != AssetType.deposit).toList();
  if (holdings.length > 1 && market.isNotEmpty) {
    final top = market.first;
    final share = top.valueTry / total;
    if (share >= concentrationLimit) {
      insights.add(
        Insight(
          InsightLevel.warning,
          l.insConcentrationTitle(nameOf(top), pct(share)),
          l.insConcentrationBody(nameOf(top), pct(share * 0.20)),
        ),
      );
    }
  }

  // 3. Everything in one kind of asset.
  final types = valueByType.entries.where((e) => e.value > 0).toList();
  if (types.length == 1) {
    final only = types.single.key;
    final suggestion = switch (only) {
      AssetType.bist || AssetType.us || AssetType.crypto => l.spreadFromStocks,
      AssetType.gold || AssetType.silver => l.spreadFromMetals,
      AssetType.forex => l.spreadFromForex,
      AssetType.deposit => l.spreadFromDeposit,
    };
    insights.add(
      Insight(
        InsightLevel.warning,
        l.insOneTypeTitle(assetKindName(l, only)),
        l.insOneTypeBody(suggestion),
      ),
    );
  }

  // 4. Crypto for a cautious investor.
  final crypto = (valueByType[AssetType.crypto] ?? 0) / total;
  if (profileLevel != null &&
      profileLevel <= cryptoCautiousLevel &&
      crypto > cryptoLimit) {
    insights.add(
      Insight(
        InsightLevel.warning,
        l.insCryptoTitle(pct(crypto)),
        l.insCryptoBody('$profileLevel', pct(cryptoLimit)),
      ),
    );
  }

  // 5. Share of growth assets vs a typical mix for the user's level.
  if (profileLevel != null) {
    final stocks =
        ((valueByType[AssetType.bist] ?? 0) +
            (valueByType[AssetType.us] ?? 0) +
            (valueByType[AssetType.crypto] ?? 0)) /
        total;
    final target = typicalStockShare[profileLevel - 1];
    if (stocks > target + 0.20) {
      insights.add(
        Insight(
          InsightLevel.tip,
          l.insStocksHighTitle(pct(stocks)),
          l.insStocksHighBody('$profileLevel', pct(target)),
        ),
      );
    } else if (stocks < target - 0.25) {
      insights.add(
        Insight(
          InsightLevel.tip,
          l.insStocksLowTitle(pct(stocks)),
          l.insStocksLowBody('$profileLevel', pct(target)),
        ),
      );
    }
  }

  // 6. No protection against the lira losing value.
  final hedged = [
    AssetType.gold,
    AssetType.silver,
    AssetType.forex,
    AssetType.us,
    AssetType.crypto,
  ].fold(0.0, (sum, type) => sum + (valueByType[type] ?? 0));
  if (hedged == 0 && types.length > 1) {
    insights.add(
      Insight(InsightLevel.tip, l.insLiraTitle, l.insLiraBody),
    );
  }

  if (insights.isEmpty) {
    insights.add(
      Insight(InsightLevel.good, l.insGoodTitle, l.insGoodBody),
    );
  }

  insights.sort((a, b) => a.level.index.compareTo(b.level.index));
  return insights;
}
