import 'price_service.dart';

/// Fixed sample prices, used until the real price service is ready.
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

  @override
  bool get usingSampleData => true;

  @override
  void beginRefresh() {}
}
