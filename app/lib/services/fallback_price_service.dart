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

  Future<double> _try(
    Future<double> Function(PriceService s) ask,
    String what,
  ) async {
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
  Future<double> spyPriceUsd() => _try((s) => s.spyPriceUsd(), 'SPY');
}
