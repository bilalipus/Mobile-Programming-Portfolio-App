import 'package:flutter/foundation.dart';

import 'price_service.dart';

/// Asks [primary] for each price and, if that fails (rate limit, no
/// internet), answers from [fallback] instead, so the app keeps working.
class FallbackPriceService implements PriceService {
  FallbackPriceService(this.primary, this.fallback);

  final PriceService primary;
  final PriceService fallback;

  bool _usedFallback = false;

  /// True when the last prices came, at least partly, from [fallback].
  @override
  bool get usingSampleData => _usedFallback || primary.usingSampleData;

  @override
  void beginRefresh() {
    _usedFallback = false;
    primary.beginRefresh();
    fallback.beginRefresh();
  }

  Future<T> _try<T>(Future<T> Function(PriceService s) ask, String what) async {
    try {
      return await ask(primary);
    } catch (e) {
      debugPrint('Live price for $what failed, using sample price: $e');
      _usedFallback = true;
      return ask(fallback);
    }
  }

  @override
  Future<double> bistPriceTry(String symbol) =>
      _try((s) => s.bistPriceTry(symbol), symbol);

  @override
  Future<double> goldGramPriceTry() =>
      _try((s) => s.goldGramPriceTry(), 'gold');

  @override
  Future<double> fxRateTry(String currency) =>
      _try((s) => s.fxRateTry(currency), currency);

  @override
  Future<double> usStockPriceUsd(String symbol) =>
      _try((s) => s.usStockPriceUsd(symbol), symbol);

  @override
  Future<double> cryptoPriceUsd(String symbol) =>
      _try((s) => s.cryptoPriceUsd(symbol), symbol);

  @override
  Future<double> silverGramPriceTry() =>
      _try((s) => s.silverGramPriceTry(), 'silver');

  @override
  Future<DailyPrices> bistHistoryTry(String symbol) =>
      _try((s) => s.bistHistoryTry(symbol), '$symbol history');

  @override
  Future<DailyPrices> goldGramHistoryTry() =>
      _try((s) => s.goldGramHistoryTry(), 'gold history');

  @override
  Future<DailyPrices> fxHistoryTry(String currency) =>
      _try((s) => s.fxHistoryTry(currency), '$currency history');

  @override
  Future<DailyPrices> usStockHistoryUsd(String symbol) =>
      _try((s) => s.usStockHistoryUsd(symbol), '$symbol history');

  @override
  Future<DailyPrices> cryptoHistoryUsd(String symbol) =>
      _try((s) => s.cryptoHistoryUsd(symbol), '$symbol history');

  @override
  Future<DailyPrices> silverGramHistoryTry() =>
      _try((s) => s.silverGramHistoryTry(), 'silver history');
}
