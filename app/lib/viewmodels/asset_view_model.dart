import 'package:flutter/foundation.dart';

import '../models/asset.dart';
import '../services/price_service.dart';
import '../services/storage_service.dart';

/// Holds the user's assets and calculates their current value in TRY.
class AssetViewModel extends ChangeNotifier {
  AssetViewModel(this._storage, this._prices);

  final StorageService _storage;
  final PriceService _prices;

  List<Asset> _assets = [];
  final Map<String, double> _valuesTry = {}; // asset id -> current value
  bool _isLoading = true;

  List<Asset> get assets => List.unmodifiable(_assets);
  bool get isLoading => _isLoading;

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
  }

  Future<void> addAsset(Asset asset) async {
    _assets.add(asset);
    await _storage.saveAssets(_assets);
    _valuesTry[asset.id] = await _currentValueTry(asset);
    notifyListeners();
  }

  Future<void> deleteAsset(String id) async {
    _assets.removeWhere((asset) => asset.id == id);
    _valuesTry.remove(id);
    await _storage.saveAssets(_assets);
    notifyListeners();
  }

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
