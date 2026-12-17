import 'dart:math';

import 'price_service.dart';

/// Fixed sample prices, used when live prices are not available.
/// These are NOT real market prices.
class MockPriceService implements PriceService {
  static const _bistPrices = {'THYAO': 300.0, 'GARAN': 120.0, 'ASELS': 150.0};

  @override
  Future<double> bistPriceTry(String symbol) async =>
      _bistPrices[symbol] ?? 100.0; // any other symbol: ₺100

  @override
  Future<double> goldGramPriceTry() async => 3000.0;

  @override
  Future<double> fxRateTry(String currency) async =>
      currency == 'EUR' ? 37.0 : 34.0;

  @override
  Future<double> spyPriceUsd() async => 600.0;

  // Sample histories: a made-up random walk per symbol, always the same.
  // The daily swing sizes are rough guesses, only meant to look plausible.

  @override
  Future<DailyPrices> bistHistoryTry(String symbol) async =>
      _sampleHistory(symbol, start: 100, dailySwing: 0.020);

  @override
  Future<DailyPrices> goldGramHistoryTry() async =>
      _sampleHistory('GOLD', start: 3000, dailySwing: 0.010);

  @override
  Future<DailyPrices> fxHistoryTry(String currency) async => _sampleHistory(
    currency,
    start: currency == 'EUR' ? 37 : 34,
    dailySwing: currency == 'EUR' ? 0.005 : 0.004,
  );

  @override
  Future<DailyPrices> spyHistoryUsd() async =>
      _sampleHistory('SPY', start: 600, dailySwing: 0.011);

  @override
  bool get usingSampleData => true;

  @override
  void beginRefresh() {}

  /// 252 weekdays of prices that move randomly by about [dailySwing] a day.
  /// The seed comes from the symbol, so the same symbol always gets the
  /// same history.
  static DailyPrices _sampleHistory(
    String symbol, {
    required double start,
    required double dailySwing,
  }) {
    final random = Random(symbol.codeUnits.fold<int>(0, (a, b) => a + b));
    final prices = <String, double>{};
    var price = start;
    var day = DateTime.utc(2025, 12, 1);
    while (prices.length < 252) {
      if (day.weekday <= DateTime.friday) {
        prices[dayKey(day)] = price;
        price *= 1 + dailySwing * _standardNormal(random);
      }
      day = day.add(const Duration(days: 1));
    }
    return prices;
  }

  /// A normally distributed random number (Box–Muller method).
  static double _standardNormal(Random random) {
    final u1 = 1 - random.nextDouble(); // never 0, log(0) is undefined
    final u2 = random.nextDouble();
    return sqrt(-2 * log(u1)) * cos(2 * pi * u2);
  }
}
