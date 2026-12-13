/// Where market prices come from. The app only talks to this interface,
/// so the source can change without touching the screens.
abstract class PriceService {
  /// Price of one BIST share in TRY, e.g. THYAO.
  Future<double> bistPriceTry(String symbol);

  /// Price of one gram of gold in TRY.
  Future<double> goldGramPriceTry();

  /// How many TRY one unit of the currency costs (USD or EUR).
  Future<double> fxRateTry(String currency);

  /// Price of one SPY share in USD.
  Future<double> spyPriceUsd();

  /// True when the prices are sample values, not live market prices.
  bool get usingSampleData;

  /// Called before the app prices all assets again.
  void beginRefresh() {}
}
