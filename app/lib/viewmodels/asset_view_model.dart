import 'package:flutter/foundation.dart';

import '../models/asset.dart';
import '../models/portfolio_risk.dart';
import '../services/price_service.dart';
import '../services/storage_service.dart';
import 'risk_math.dart';

/// Holds the user's assets and calculates their current value in TRY.
class AssetViewModel extends ChangeNotifier {
  AssetViewModel(this._storage, this._prices);

  final StorageService _storage;
  final PriceService _prices;

  List<Asset> _assets = [];
  final Map<String, double> _valuesTry = {}; // asset id -> current value
  bool _isLoading = true;

  PortfolioRisk? _portfolioRisk;
  bool _isCalculatingRisk = false;
  String? _riskError;

  List<Asset> get assets => List.unmodifiable(_assets);
  bool get isLoading => _isLoading;

  PortfolioRisk? get portfolioRisk => _portfolioRisk;
  bool get isCalculatingRisk => _isCalculatingRisk;
  String? get riskError => _riskError;

  /// True when live prices could not be loaded and sample prices are shown.
  bool get usingSamplePrices => _prices.usingSampleData;

  double valueOf(Asset asset) => _valuesTry[asset.id] ?? 0;
  double profitOf(Asset asset) => valueOf(asset) - asset.costTry;

  double get totalValueTry =>
      _assets.fold(0.0, (sum, asset) => sum + valueOf(asset));
  double get totalCostTry =>
      _assets.fold(0.0, (sum, asset) => sum + asset.costTry);
  double get totalProfitTry => totalValueTry - totalCostTry;
  double get totalProfitPercent =>
      totalCostTry == 0 ? 0 : totalProfitTry / totalCostTry * 100;

  /// Current value per asset type, for the allocation chart.
  Map<AssetType, double> get valueByType => {
    for (final type in AssetType.values)
      type: _assets
          .where((asset) => asset.type == type)
          .fold(0.0, (sum, asset) => sum + valueOf(asset)),
  };

  /// Reads saved assets when the app starts, then prices them.
  Future<void> load() async {
    _assets = await _storage.loadAssets();
    await refreshPrices();
  }

  Future<void> refreshPrices() async {
    _isLoading = true;
    notifyListeners();
    _prices.beginRefresh();
    for (final asset in _assets) {
      _valuesTry[asset.id] = await _currentValueTry(asset);
    }
    _isLoading = false;
    notifyListeners();
    await _updatePortfolioRisk();
  }

  Future<void> addAsset(Asset asset) async {
    _assets.add(asset);
    await _storage.saveAssets(_assets);
    _valuesTry[asset.id] = await _currentValueTry(asset);
    notifyListeners();
    await _updatePortfolioRisk();
  }

  Future<void> deleteAsset(String id) async {
    _assets.removeWhere((asset) => asset.id == id);
    _valuesTry.remove(id);
    await _storage.saveAssets(_assets);
    notifyListeners();
    await _updatePortfolioRisk();
  }

  /// Measures the portfolio's risk from one year of daily prices:
  /// 1. each asset's daily price in TRY, on the days all assets have a price
  /// 2. daily returns of each asset
  /// 3. covariance matrix Σ and weights w (each asset's share of the value)
  /// 4. σ = √(wᵀ Σ w) × √252, mapped to the 1–7 scale
  Future<void> _updatePortfolioRisk() async {
    if (_assets.isEmpty || totalValueTry <= 0) {
      _portfolioRisk = null;
      _riskError = null;
      notifyListeners();
      return;
    }

    _isCalculatingRisk = true;
    notifyListeners();
    try {
      final histories = [for (final asset in _assets) await _historyTry(asset)];
      final commonDays =
          histories
              .map((history) => history.keys.toSet())
              .reduce((a, b) => a.intersection(b))
              .toList()
            ..sort();

      if (commonDays.length < 30) {
        _portfolioRisk = null;
        _riskError = 'Not enough price history to measure risk.';
      } else {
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
        _riskError = null;
      }
    } catch (e) {
      debugPrint('Portfolio risk failed: $e');
      _portfolioRisk = null;
      _riskError = 'Could not load price history.';
    }
    _isCalculatingRisk = false;
    notifyListeners();
  }

  /// One year of daily prices of one asset, in TRY.
  /// Only the price changes matter, so the unit (gram, coin) does not.
  Future<DailyPrices> _historyTry(Asset asset) async => switch (asset.type) {
    AssetType.bist => await _prices.bistHistoryTry(asset.symbol),
    AssetType.gold => await _prices.goldGramHistoryTry(),
    AssetType.forex => await _prices.fxHistoryTry(asset.symbol),
    AssetType.spy => combineDaily(
      await _prices.spyHistoryUsd(),
      await _prices.fxHistoryTry('USD'),
      (spyUsd, usdTry) => spyUsd * usdTry,
    ),
  };

  /// Current value of one asset in TRY.
  Future<double> _currentValueTry(Asset asset) async => switch (asset.type) {
    AssetType.bist => asset.quantity * await _prices.bistPriceTry(asset.symbol),
    AssetType.gold =>
      asset.quantity *
          asset.goldUnit!.gramsOfPureGold *
          await _prices.goldGramPriceTry(),
    AssetType.forex => asset.quantity * await _prices.fxRateTry(asset.symbol),
    AssetType.spy =>
      asset.quantity *
          await _prices.spyPriceUsd() *
          await _prices.fxRateTry('USD'),
  };
}
