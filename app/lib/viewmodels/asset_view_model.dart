import 'dart:ui' show Locale;

import 'package:flutter/foundation.dart';

import '../l10n/app_localizations.dart';
import '../models/asset.dart';
import '../models/portfolio_risk.dart';
import '../models/return_period.dart';
import '../services/price_service.dart';
import '../services/storage_service.dart';
import 'risk_math.dart';

/// One slice of the allocation chart: a holding (or "Other") and its value.
class AllocationSlice {
  const AllocationSlice(this.label, this.valueTry, [this.type, this.asset]);

  /// The holding's English name; also what groups the same holding.
  final String label;
  final double valueTry;

  /// Null for "Other".
  final AssetType? type;

  /// One of the holdings in this slice, to name it in the user's language.
  /// Null for "Other".
  final Asset? asset;
}

/// Why the portfolio's risk could not be measured.
enum RiskProblem { noHistory, notEnoughHistory }

/// The portfolio's value on one day, for the value chart.
class ValuePoint {
  const ValuePoint(this.day, this.valueTry);
  final DateTime day;
  final double valueTry;
}

/// Holds the user's assets, prices them and calculates gains and risk.
///
/// US stocks are tracked in dollars: their value and gain are in USD, and
/// they are converted to TRY at today's rate only for the totals.
class AssetViewModel extends ChangeNotifier {
  AssetViewModel(this._storage, this._prices);

  final StorageService _storage;
  final PriceService _prices;

  /// Holdings shown one by one in the chart; the rest become "Other".
  static const maxChartSlices = 6;

  List<Asset> _assets = [];
  bool _isLoading = true;

  /// Asset id -> price of one unit now, in the asset's currency.
  final Map<String, double> _unitPrice = {};

  /// Asset id -> last year of daily unit prices, in the asset's currency.
  final Map<String, DailyPrices> _history = {};

  /// TRY per 1 USD today, to convert US stocks for the totals.
  double _usdTry = 0;

  ReturnPeriod _period = ReturnPeriod.all;

  PortfolioRisk? _portfolioRisk;
  bool _isCalculatingRisk = false;
  RiskProblem? _riskProblem;

  /// Portfolio value in TRY on each day of the last year, oldest first.
  List<ValuePoint> _valueHistory = [];

  List<Asset> get assets => List.unmodifiable(_assets);
  bool get isLoading => _isLoading;

  /// When prices were last loaded; shown on Home. Null before the first load.
  DateTime? get lastUpdated => _lastUpdated;
  DateTime? _lastUpdated;
  ReturnPeriod get period => _period;

  PortfolioRisk? get portfolioRisk => _portfolioRisk;
  bool get isCalculatingRisk => _isCalculatingRisk;
  RiskProblem? get riskProblem => _riskProblem;

  /// [riskProblem] as a message in [l]'s language.
  String? riskErrorIn(AppLocalizations l) => switch (_riskProblem) {
    null => null,
    RiskProblem.noHistory => l.riskErrorNoHistory,
    RiskProblem.notEnoughHistory => l.riskErrorNotEnough,
  };

  /// [riskProblem] in English, e.g. for logs and tests.
  String? get riskError =>
      riskErrorIn(lookupAppLocalizations(const Locale('en')));

  /// What today's holdings were worth on each day of the last year, in
  /// TRY, oldest first. Empty until price histories are loaded.
  List<ValuePoint> get valueHistory => List.unmodifiable(_valueHistory);

  /// True when live prices could not be loaded and sample prices are shown.
  bool get usingSamplePrices => _prices.usingSampleData;

  void selectPeriod(ReturnPeriod period) {
    _period = period;
    notifyListeners();
  }

  // ---- Values ----

  /// Current value in the asset's own currency (USD for US stocks).
  double valueInCurrency(Asset asset) =>
      asset.units * (_unitPrice[asset.id] ?? 0);

  /// Today's price of one quantity unit (a share, a coin, a gram, a dollar)
  /// in the asset's currency, to show next to what was paid for it.
  double currentPriceOf(Asset asset) =>
      asset.quantity <= 0 ? 0 : valueInCurrency(asset) / asset.quantity;

  /// Current value in TRY.
  double valueOf(Asset asset) => asset.isUsd
      ? valueInCurrency(asset) * _usdTry
      : valueInCurrency(asset);

  double get totalValueTry =>
      _assets.fold(0.0, (sum, asset) => sum + valueOf(asset));

  // ---- Gains ----

  /// Gain over [period] (the selected one by default), in the asset's own
  /// currency. Null while its past prices are not known yet.
  double? profitOf(Asset asset, [ReturnPeriod? period]) {
    final start = _startValue(asset, period ?? _period);
    return start == null ? null : valueInCurrency(asset) - start;
  }

  /// [profitOf] as a percentage of the value at the start of the period.
  double? profitPercentOf(Asset asset, [ReturnPeriod? period]) {
    final start = _startValue(asset, period ?? _period);
    if (start == null || start <= 0) return null;
    return (valueInCurrency(asset) - start) / start * 100;
  }

  /// Gain in TRY, for the totals. A US stock's dollar gain is converted at
  /// today's rate, so exchange rate moves do not count as stock gains.
  double? profitTryOf(Asset asset, [ReturnPeriod? period]) {
    final profit = profitOf(asset, period);
    if (profit == null) return null;
    return asset.isUsd ? profit * _usdTry : profit;
  }

  /// Total gain over the selected period, in TRY. Assets whose past
  /// prices are not known yet are left out.
  double get totalProfitTry => _assets.fold(
    0.0,
    (sum, asset) => sum + (profitTryOf(asset) ?? 0),
  );

  /// Total gain as a percentage of the portfolio's value at the start of
  /// the period (for "All": what was paid).
  double get totalProfitPercent {
    var gain = 0.0;
    var start = 0.0;
    for (final asset in _assets) {
      final profit = profitTryOf(asset);
      if (profit == null) continue;
      gain += profit;
      start += valueOf(asset) - profit;
    }
    return start <= 0 ? 0 : gain / start * 100;
  }

  /// Value of the holding at the start of [period], in its own currency.
  double? _startValue(Asset asset, ReturnPeriod period) {
    if (period == ReturnPeriod.all) return asset.cost;
    if (asset.type == AssetType.deposit) {
      final back = period == ReturnPeriod.day ? 1 : 7;
      final day = DateTime.now().subtract(Duration(days: back));
      return asset.units * depositGrowth(asset, day);
    }
    final history = _history[asset.id];
    if (history == null) return null;
    final price = priceAtStart(history, period);
    return price == null ? null : asset.units * price;
  }

  // ---- Allocation ----

  /// Current value per asset type.
  Map<AssetType, double> get valueByType => {
    for (final type in AssetType.values)
      type: _assets
          .where((asset) => asset.type == type)
          .fold(0.0, (sum, asset) => sum + valueOf(asset)),
  };

  /// Value per holding, largest first, for the allocation chart. The same
  /// holding bought twice is one slice; small ones are grouped as "Other".
  List<AllocationSlice> get allocation {
    final byHolding = <String, double>{};
    final assetOf = <String, Asset>{};
    for (final asset in _assets) {
      byHolding.update(
        asset.displayName,
        (value) => value + valueOf(asset),
        ifAbsent: () => valueOf(asset),
      );
      assetOf[asset.displayName] = asset;
    }
    final slices = [
      for (final entry in byHolding.entries)
        if (entry.value > 0)
          AllocationSlice(
            entry.key,
            entry.value,
            assetOf[entry.key]!.type,
            assetOf[entry.key],
          ),
    ]..sort((a, b) => b.valueTry.compareTo(a.valueTry));

    if (slices.length <= maxChartSlices) return slices;
    final shown = slices.take(maxChartSlices - 1).toList();
    final other = slices
        .skip(maxChartSlices - 1)
        .fold(0.0, (sum, slice) => sum + slice.valueTry);
    return [...shown, AllocationSlice('Other', other)];
  }

  // ---- Loading ----

  /// Reads saved assets when the app starts, then prices them.
  Future<void> load() async {
    _assets = await _storage.loadAssets();
    await refreshPrices();
  }

  Future<void> refreshPrices() async {
    _isLoading = true;
    notifyListeners();
    _prices.beginRefresh();
    await _updateUsdTry(force: true);
    for (final asset in _assets) {
      _unitPrice[asset.id] = await _currentUnitPrice(asset);
    }
    _lastUpdated = DateTime.now();
    _isLoading = false;
    notifyListeners();
    await _updateHistoriesAndRisk();
  }

  Future<void> addAsset(Asset asset) async {
    _assets.add(asset);
    await _storage.saveAssets(_assets);
    await _updateUsdTry();
    _unitPrice[asset.id] = await _currentUnitPrice(asset);
    notifyListeners();
    await _updateHistoriesAndRisk();
  }

  /// Fills an empty portfolio with a few example holdings, so the app can
  /// be tried (or shown) without typing anything. Purchase prices are set
  /// a little above or below today's prices, so both gains and losses show.
  Future<void> addSamplePortfolio() async {
    final now = DateTime.now();
    final base = now.microsecondsSinceEpoch;
    // type, symbol, quantity, gold unit, purchase price as a share of today's
    final templates = [
      (AssetType.bist, 'THYAO', 100.0, null, 0.90),
      (AssetType.us, 'AAPL', 10.0, null, 0.85),
      (AssetType.gold, 'GOLD', 4.0, GoldUnit.quarter, 0.80),
      (AssetType.forex, 'USD', 1500.0, null, 0.95),
      (AssetType.crypto, 'BTC', 0.02, null, 1.10),
    ];

    _assets = [..._assets];
    for (var i = 0; i < templates.length; i++) {
      final (type, symbol, quantity, goldUnit, priceShare) = templates[i];
      final draft = Asset(
        id: '${base + i}',
        type: type,
        symbol: symbol,
        quantity: quantity,
        purchasePrice: 0,
        goldUnit: goldUnit,
      );
      final unitPrice = await _currentUnitPrice(draft);
      // Price of one quantity unit: a quarter coin is ~1.6 grams of gold.
      final pricePerItem = unitPrice * (draft.units / quantity);
      _assets.add(
        Asset(
          id: draft.id,
          type: type,
          symbol: symbol,
          quantity: quantity,
          purchasePrice: pricePerItem * priceShare,
          goldUnit: goldUnit,
        ),
      );
      _unitPrice[draft.id] = unitPrice;
    }
    final deposit = Asset(
      id: '${base + templates.length}',
      type: AssetType.deposit,
      symbol: 'TRY',
      quantity: 50000,
      purchasePrice: 1,
      interestRate: 0.40,
      startDate: now.subtract(const Duration(days: 90)),
    );
    _assets.add(deposit);
    _unitPrice[deposit.id] = await _currentUnitPrice(deposit);

    await _storage.saveAssets(_assets);
    await _updateUsdTry(force: true);
    _lastUpdated = DateTime.now();
    notifyListeners();
    await _updateHistoriesAndRisk();
  }

  Future<void> deleteAsset(String id) async {
    _assets.removeWhere((asset) => asset.id == id);
    _unitPrice.remove(id);
    _history.remove(id);
    await _storage.saveAssets(_assets);
    notifyListeners();
    await _updateHistoriesAndRisk();
  }

  Future<void> _updateUsdTry({bool force = false}) async {
    if (!_assets.any((asset) => asset.isUsd)) return;
    if (_usdTry > 0 && !force) return;
    _usdTry = await _prices.fxRateTry('USD');
  }

  /// Price of one unit now, in the asset's currency. A deposit's "price"
  /// is what 1 TRY deposited has grown to with interest.
  Future<double> _currentUnitPrice(Asset asset) async => switch (asset.type) {
    AssetType.bist => await _prices.bistPriceTry(asset.symbol),
    AssetType.us => await _prices.usStockPriceUsd(asset.symbol),
    AssetType.crypto => await _prices.cryptoPriceUsd(asset.symbol),
    AssetType.gold => await _prices.goldGramPriceTry(),
    AssetType.silver => await _prices.silverGramPriceTry(),
    AssetType.forex => await _prices.fxRateTry(asset.symbol),
    AssetType.deposit => depositGrowth(asset, DateTime.now()),
  };

  /// One year of daily unit prices, in the asset's currency.
  Future<DailyPrices> _unitHistory(Asset asset) async => switch (asset.type) {
    AssetType.bist => await _prices.bistHistoryTry(asset.symbol),
    AssetType.us => await _prices.usStockHistoryUsd(asset.symbol),
    AssetType.crypto => await _prices.cryptoHistoryUsd(asset.symbol),
    AssetType.gold => await _prices.goldGramHistoryTry(),
    AssetType.silver => await _prices.silverGramHistoryTry(),
    AssetType.forex => await _prices.fxHistoryTry(asset.symbol),
    AssetType.deposit => depositHistory(asset, DateTime.now()),
  };

  /// Loads every asset's price history (for 1D / 1W gains), then
  /// measures the portfolio's risk from it.
  Future<void> _updateHistoriesAndRisk() async {
    if (_assets.isEmpty || totalValueTry <= 0) {
      _portfolioRisk = null;
      _riskProblem = null;
      _valueHistory = [];
      notifyListeners();
      return;
    }

    _isCalculatingRisk = true;
    notifyListeners();
    for (final asset in _assets) {
      try {
        _history[asset.id] = await _unitHistory(asset);
      } catch (e) {
        debugPrint('History for ${asset.displayName} failed: $e');
        _history.remove(asset.id);
      }
    }
    notifyListeners(); // 1D / 1W gains can be shown now

    try {
      _valueHistory = await _buildValueHistory();
    } catch (e) {
      debugPrint('Value history failed: $e');
      _valueHistory = [];
    }

    try {
      await _measureRisk();
    } catch (e) {
      debugPrint('Portfolio risk failed: $e');
      _portfolioRisk = null;
      _riskProblem = RiskProblem.noHistory;
    }
    _isCalculatingRisk = false;
    notifyListeners();
  }

  /// Measures the portfolio's risk from one year of daily prices:
  /// 1. each asset's daily price in TRY, on the days all assets have a price
  /// 2. daily returns of each asset
  /// 3. covariance matrix Σ and weights w (each asset's share of the value)
  /// 4. σ = √(wᵀ Σ w) × √252, mapped to the 1–7 scale
  Future<void> _measureRisk() async {
    if (_assets.any((asset) => _history[asset.id] == null)) {
      throw StateError('missing price history');
    }
    final histories = [for (final asset in _assets) await _historyTry(asset)];
    final commonDays =
        histories
            .map((history) => history.keys.toSet())
            .reduce((a, b) => a.intersection(b))
            .toList()
          ..sort();

    if (commonDays.length < 30) {
      _portfolioRisk = null;
      _riskProblem = RiskProblem.notEnoughHistory;
      return;
    }
    final returns = [
      for (final history in histories)
        dailyReturns([for (final day in commonDays) history[day]!]),
    ];
    final weights = [
      for (final asset in _assets) valueOf(asset) / totalValueTry,
    ];
    final volatility = annualVolatility(weights, covarianceMatrix(returns));
    _portfolioRisk = PortfolioRisk(
      annualVolatility: volatility,
      riskClass: riskClassForVolatility(volatility),
      days: commonDays.length,
    );
    _riskProblem = null;
  }

  /// Value of today's holdings on every day all of them have a price:
  /// the sum of units × that day's TRY price. A deposit grows with its
  /// interest instead (and is worth nothing before it was opened).
  Future<List<ValuePoint>> _buildValueHistory() async {
    if (_assets.any((asset) => _history[asset.id] == null)) return [];
    final histories = [for (final asset in _assets) await _historyTry(asset)];
    final days =
        histories
            .map((history) => history.keys.toSet())
            .reduce((a, b) => a.intersection(b))
            .toList()
          ..sort();

    return [
      for (final day in days)
        ValuePoint(
          DateTime.parse(day),
          [
            for (var i = 0; i < _assets.length; i++)
              _assets[i].type == AssetType.deposit
                  ? _depositValueOn(_assets[i], DateTime.parse(day))
                  : _assets[i].units * histories[i][day]!,
          ].fold(0.0, (sum, value) => sum + value),
        ),
    ];
  }

  double _depositValueOn(Asset asset, DateTime day) {
    final start = asset.startDate;
    if (start != null && day.isBefore(start)) return 0;
    return asset.units * depositGrowth(asset, day);
  }

  /// One year of daily prices of one asset, in TRY. Risk is measured in
  /// lira, so a dollar asset's history is combined with the USD/TRY rate.
  /// Only the price changes matter, so the unit (gram, coin) does not.
  Future<DailyPrices> _historyTry(Asset asset) async => asset.isUsd
      ? combineDaily(
          _history[asset.id]!,
          await _prices.fxHistoryTry('USD'),
          (priceUsd, usdTry) => priceUsd * usdTry,
        )
      : _history[asset.id]!;
}

/// A deposit for the risk calculation: it has no price risk, so its
/// "price" is flat (interest is steady, it does not swing). Weekdays of
/// the last year, like market prices, so it lines up with other assets.
/// Its gains come from [depositGrowth] instead.
DailyPrices depositHistory(Asset asset, DateTime now) {
  final today = DateTime.utc(now.year, now.month, now.day);
  return {
    for (var back = 365; back >= 0; back--)
      if (today.subtract(Duration(days: back)).weekday <= DateTime.friday)
        dayKey(today.subtract(Duration(days: back))): 1.0,
  };
}
