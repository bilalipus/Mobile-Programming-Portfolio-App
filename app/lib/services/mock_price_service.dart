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

  /// Sample TRY price of one unit of each currency.
  static const _fxRates = {
    'USD': 34.0,
    'EUR': 37.0,
    'GBP': 44.0,
    'CHF': 39.0,
    'JPY': 0.23,
    'CAD': 25.0,
    'AUD': 22.0,
    'SAR': 9.0,
  };

  static const _usPrices = {
    'SPY': 600.0,
    'AAPL': 230.0,
    'MSFT': 450.0,
    'NVDA': 140.0,
  };

  @override
  Future<double> fxRateTry(String currency) async =>
      _fxRates[currency] ?? 10.0;

  static const _cryptoPrices = {'BTC': 90000.0, 'ETH': 3000.0, 'SOL': 150.0};

  @override
  Future<double> usStockPriceUsd(String symbol) async =>
      _usPrices[symbol] ?? 100.0; // any other symbol: $100

  @override
  Future<double> cryptoPriceUsd(String symbol) async =>
      _cryptoPrices[symbol] ?? 1.0;

  @override
  Future<double> silverGramPriceTry() async => 40.0;

  // Sample histories: a made-up random walk per symbol, always the same.
  // The daily swing sizes are rough guesses, only meant to look plausible.

  @override
  Future<DailyPrices> bistHistoryTry(String symbol) async =>
      _sampleHistory(symbol, end: _bistPrices[symbol] ?? 100, dailySwing: 0.020);

  @override
  Future<DailyPrices> goldGramHistoryTry() async =>
      _sampleHistory('GOLD', end: 3000, dailySwing: 0.010);

  @override
  Future<DailyPrices> fxHistoryTry(String currency) async => _sampleHistory(
    currency,
    end: _fxRates[currency] ?? 10,
    dailySwing: currency == 'USD' ? 0.004 : 0.005,
  );

  @override
  Future<DailyPrices> cryptoHistoryUsd(String symbol) async => _sampleHistory(
    'crypto $symbol',
    end: _cryptoPrices[symbol] ?? 1,
    dailySwing: 0.035,
  );

  @override
  Future<DailyPrices> silverGramHistoryTry() async =>
      _sampleHistory('SILVER', end: 40, dailySwing: 0.015);

  @override
  Future<DailyPrices> usStockHistoryUsd(String symbol) async =>
      _sampleHistory(
        symbol,
        end: _usPrices[symbol] ?? 100,
        dailySwing: 0.011,
      );

  @override
  bool get usingSampleData => true;

  @override
  void beginRefresh() {}

  /// The last 252 weekdays of prices that move randomly by about
  /// [dailySwing] a day and end at [end].
  /// The seed comes from the symbol, so the same symbol always gets the
  /// same history.
  static DailyPrices _sampleHistory(
    String symbol, {
    required double end,
    required double dailySwing,
  }) {
    final random = Random(symbol.codeUnits.fold<int>(0, (a, b) => a + b));
    final walk = <double>[];
    var price = 1.0;
    // The 252 weekdays up to today, oldest first.
    final now = DateTime.now().toUtc();
    var day = DateTime.utc(now.year, now.month, now.day);
    final days = <DateTime>[];
    while (days.length < 252) {
      if (day.weekday <= DateTime.friday) days.add(day);
      day = day.subtract(const Duration(days: 1));
    }
    for (var i = 0; i < days.length; i++) {
      walk.add(price);
      price *= 1 + dailySwing * _standardNormal(random);
    }
    // Scale the walk so today's sample price matches the current one.
    final scale = end / walk.last;
    final ordered = days.reversed.toList();
    return {
      for (var i = 0; i < ordered.length; i++)
        dayKey(ordered[i]): walk[i] * scale,
    };
  }

  /// A normally distributed random number (Box–Muller method).
  static double _standardNormal(Random random) {
    final u1 = 1 - random.nextDouble(); // never 0, log(0) is undefined
    final u2 = random.nextDouble();
    return sqrt(-2 * log(u1)) * cos(2 * pi * u2);
  }
}
