/// Daily closing prices, keyed by day ('2026-12-16' -> 312.5).
typedef DailyPrices = Map<String, double>;

/// '2026-12-16' for a date; the key used in [DailyPrices].
String dayKey(DateTime date) =>
    '${date.year.toString().padLeft(4, '0')}-'
    '${date.month.toString().padLeft(2, '0')}-'
    '${date.day.toString().padLeft(2, '0')}';

/// Combines two price series on the days both have a price,
/// e.g. SPY in USD × USD/TRY = SPY in TRY.
DailyPrices combineDaily(
  DailyPrices a,
  DailyPrices b,
  double Function(double a, double b) combine,
) => {
  for (final day in a.keys)
    if (b.containsKey(day)) day: combine(a[day]!, b[day]!),
};

/// Where market prices come from. The app only talks to this interface,
/// so the source can change without touching the screens.
abstract class PriceService {
  /// Price of one BIST share in TRY, e.g. THYAO.
  Future<double> bistPriceTry(String symbol);

  /// Price of one gram of gold in TRY.
  Future<double> goldGramPriceTry();

  /// How many TRY one unit of the currency costs (USD, EUR, GBP...).
  Future<double> fxRateTry(String currency);

  /// Price of one US-listed share or ETF in USD, e.g. AAPL or SPY.
  Future<double> usStockPriceUsd(String symbol);

  /// Price of one coin in USD, e.g. BTC.
  Future<double> cryptoPriceUsd(String symbol);

  /// Price of one gram of silver in TRY.
  Future<double> silverGramPriceTry();

  /// Last year of daily closes of one BIST share, in TRY.
  Future<DailyPrices> bistHistoryTry(String symbol);

  /// Last year of daily gram gold prices, in TRY.
  Future<DailyPrices> goldGramHistoryTry();

  /// Last year of daily exchange rates (TRY per 1 unit of the currency).
  Future<DailyPrices> fxHistoryTry(String currency);

  /// Last year of daily closes of one US-listed share or ETF, in USD.
  Future<DailyPrices> usStockHistoryUsd(String symbol);

  /// Last year of daily closes of one coin, in USD.
  Future<DailyPrices> cryptoHistoryUsd(String symbol);

  /// Last year of daily gram silver prices, in TRY.
  Future<DailyPrices> silverGramHistoryTry();

  /// True when the prices are sample values, not live market prices.
  bool get usingSampleData;

  /// Called before the app prices all assets again.
  void beginRefresh() {}
}
