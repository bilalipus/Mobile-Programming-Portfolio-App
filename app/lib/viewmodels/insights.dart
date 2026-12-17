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

/// Typical share of stocks in a portfolio at each risk level (1–7). The
/// rest is in lower-risk assets such as gold, foreign currency or deposits.
const typicalStockShare = [0.0, 0.10, 0.25, 0.45, 0.60, 0.75, 0.90];

/// A holding above this share of the portfolio counts as concentrated.
const concentrationLimit = 0.40;

/// Rule-based suggestions from the user's risk level, the measured
/// portfolio risk and how the money is spread. Most important first.
List<Insight> buildInsights({
  required int? profileLevel,
  required PortfolioRisk? risk,
  required Map<AssetType, double> valueByType,
  required List<AllocationSlice> holdings,
}) {
  final total = valueByType.values.fold(0.0, (sum, v) => sum + v);
  if (total <= 0) return [];

  final insights = <Insight>[];
  String pct(double share) => '${(share * 100).round()}%';

  // 1. Portfolio risk vs the user's profile.
  if (profileLevel != null && risk != null) {
    switch (compareRisk(profile: profileLevel, portfolio: risk.riskClass)) {
      case RiskFit.riskier:
        insights.add(
          Insight(
            InsightLevel.warning,
            'Riskier than your profile',
            'Your portfolio swings about '
                '${(risk.annualVolatility * 100).toStringAsFixed(0)}% a year '
                '(level ${risk.riskClass}), more than your level '
                '$profileLevel. Moving some money from stocks into gold or '
                'foreign currency would lower the swings.',
          ),
        );
      case RiskFit.safer:
        insights.add(
          Insight(
            InsightLevel.tip,
            'You could take more risk',
            'Your portfolio is at level ${risk.riskClass}, below your level '
                '$profileLevel. Over long periods, a larger share of stocks '
                'has usually grown more, with bigger swings on the way.',
          ),
        );
      case RiskFit.fits:
        break;
    }
  }

  // 2. One holding is too big a part of the portfolio.
  if (holdings.length > 1) {
    final top = holdings.first;
    final share = top.valueTry / total;
    if (share >= concentrationLimit) {
      insights.add(
        Insight(
          InsightLevel.warning,
          '${top.label} is ${pct(share)} of your portfolio',
          'If ${top.label} fell 20%, your whole portfolio would fall about '
              '${pct(share * 0.20)}. Spreading money over more holdings '
              'reduces the damage one of them can do.',
        ),
      );
    }
  }

  // 3. Everything in one kind of asset.
  final types = valueByType.entries.where((e) => e.value > 0).toList();
  if (types.length == 1) {
    final only = types.single.key;
    final suggestion = switch (only) {
      AssetType.bist || AssetType.us =>
        'gold or foreign currency, which often move differently from stocks',
      AssetType.gold => 'stocks or foreign currency',
      AssetType.forex => 'gold or stocks',
    };
    insights.add(
      Insight(
        InsightLevel.warning,
        'All your money is in ${_typeName(only)}',
        'Assets of one kind tend to rise and fall together. Consider '
            'spreading into $suggestion.',
      ),
    );
  }

  // 4. Share of stocks vs a typical mix for the user's level.
  if (profileLevel != null) {
    final stocks =
        ((valueByType[AssetType.bist] ?? 0) + (valueByType[AssetType.us] ?? 0)) /
        total;
    final target = typicalStockShare[profileLevel - 1];
    if (stocks > target + 0.20) {
      insights.add(
        Insight(
          InsightLevel.tip,
          '${pct(stocks)} of your money is in stocks',
          'A typical mix for level $profileLevel has about ${pct(target)} in '
              'stocks and the rest in lower-risk assets like gold or '
              'foreign currency.',
        ),
      );
    } else if (stocks < target - 0.25) {
      insights.add(
        Insight(
          InsightLevel.tip,
          'Only ${pct(stocks)} of your money is in stocks',
          'A typical mix for level $profileLevel has about ${pct(target)} in '
              'stocks, which has usually grown more over the long run.',
        ),
      );
    }
  }

  // 5. No protection against the lira losing value.
  final hedged =
      (valueByType[AssetType.gold] ?? 0) +
      (valueByType[AssetType.forex] ?? 0) +
      (valueByType[AssetType.us] ?? 0);
  if (hedged == 0 && types.length > 1) {
    insights.add(
      const Insight(
        InsightLevel.tip,
        'All your assets are priced in lira',
        'Gold, foreign currency or US stocks can protect part of your '
            'savings when the lira loses value.',
      ),
    );
  }

  if (insights.isEmpty) {
    insights.add(
      const Insight(
        InsightLevel.good,
        'Well spread for your profile',
        'Your portfolio matches your risk level and is not tied to a '
            'single holding.',
      ),
    );
  }

  insights.sort((a, b) => a.level.index.compareTo(b.level.index));
  return insights;
}

String _typeName(AssetType type) => switch (type) {
  AssetType.bist => 'BIST stocks',
  AssetType.us => 'US stocks',
  AssetType.gold => 'gold',
  AssetType.forex => 'foreign currency',
};
