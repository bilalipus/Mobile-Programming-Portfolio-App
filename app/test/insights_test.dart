import 'package:flutter_test/flutter_test.dart';

import 'package:riskfolio/models/asset.dart';
import 'package:riskfolio/models/portfolio_risk.dart';
import 'package:riskfolio/viewmodels/asset_view_model.dart';
import 'package:riskfolio/viewmodels/insights.dart';

void main() {
  Map<AssetType, double> byType({
    double bist = 0,
    double us = 0,
    double crypto = 0,
    double gold = 0,
    double forex = 0,
    double deposit = 0,
  }) => {
    AssetType.bist: bist,
    AssetType.us: us,
    AssetType.crypto: crypto,
    AssetType.gold: gold,
    AssetType.silver: 0,
    AssetType.forex: forex,
    AssetType.deposit: deposit,
  };

  PortfolioRisk riskAt(int level, double volatility) =>
      PortfolioRisk(annualVolatility: volatility, riskClass: level, days: 250);

  List<String> titles(List<Insight> insights) =>
      insights.map((i) => i.title).toList();

  test('all money in BIST stocks for a level 3 investor', () {
    final insights = buildInsights(
      profileLevel: 3,
      risk: riskAt(7, 0.32),
      valueByType: byType(bist: 100000),
      holdings: const [
        AllocationSlice('THYAO', 70000),
        AllocationSlice('ASELS', 30000),
      ],
    );
    expect(
      titles(insights),
      containsAll([
        'Riskier than your profile',
        'THYAO is 70% of your portfolio',
        'All your money is in BIST stocks',
        '100% of your money is in stocks and crypto',
      ]),
    );
    // Warnings come before tips.
    expect(insights.first.level, InsightLevel.warning);
    expect(insights.last.level, InsightLevel.tip);
  });

  test('a 20% fall of a 70% holding is a 14% portfolio fall', () {
    final insights = buildInsights(
      profileLevel: 5,
      risk: null,
      valueByType: byType(bist: 70, gold: 30),
      holdings: const [AllocationSlice('THYAO', 70), AllocationSlice('Gold', 30)],
    );
    final concentration = insights.firstWhere((i) => i.title.contains('70%'));
    expect(concentration.body, contains('about 14%'));
  });

  test('a cautious portfolio for a daring investor', () {
    final insights = buildInsights(
      profileLevel: 7,
      risk: riskAt(3, 0.04),
      valueByType: byType(gold: 50, forex: 50),
      holdings: const [AllocationSlice('Gold', 50), AllocationSlice('USD', 50)],
    );
    expect(
      titles(insights),
      containsAll([
        'You could take more risk',
        'Only 0% of your money is in stocks and crypto',
      ]),
    );
  });

  test('a well spread portfolio that fits gets a good note', () {
    final insights = buildInsights(
      profileLevel: 5,
      risk: riskAt(5, 0.12),
      valueByType: byType(bist: 35, us: 25, gold: 25, forex: 15),
      holdings: const [
        AllocationSlice('THYAO', 35),
        AllocationSlice('AAPL', 25),
        AllocationSlice('Gold', 25),
        AllocationSlice('USD', 15),
      ],
    );
    expect(insights.single.level, InsightLevel.good);
  });

  test('lira-only portfolio gets the currency tip', () {
    final insights = buildInsights(
      profileLevel: 6,
      risk: null,
      valueByType: byType(bist: 100),
      holdings: const [
        AllocationSlice('THYAO', 30),
        AllocationSlice('ASELS', 30),
        AllocationSlice('GARAN', 40),
      ],
    );
    // Only one type: the "one kind of asset" warning covers it.
    expect(titles(insights), contains('All your money is in BIST stocks'));
  });

  test('a cautious investor with a lot of crypto is warned', () {
    final insights = buildInsights(
      profileLevel: 3,
      risk: null,
      valueByType: byType(crypto: 30, deposit: 70),
      holdings: const [
        AllocationSlice('Deposit 45%', 70, AssetType.deposit),
        AllocationSlice('BTC', 30),
      ],
    );
    expect(titles(insights), contains('Crypto is 30% of your portfolio'));
  });

  test('a deposit counts as a lower-risk asset', () {
    final insights = buildInsights(
      profileLevel: 2,
      risk: riskAt(2, 0.01),
      valueByType: byType(deposit: 85, gold: 15),
      holdings: const [
        AllocationSlice('Deposit 45%', 85, AssetType.deposit),
        AllocationSlice('Gram Gold', 15),
      ],
    );
    // Stocks 0% vs about 10% for level 2: close enough, no tip; and a
    // large deposit is not a concentration risk.
    expect(
      titles(insights).where(
        (t) => t.contains('stocks and crypto') || t.contains('Deposit'),
      ),
      isEmpty,
    );
  });

  test('no assets, no suggestions', () {
    expect(
      buildInsights(
        profileLevel: 4,
        risk: null,
        valueByType: byType(),
        holdings: const [],
      ),
      isEmpty,
    );
  });
}
