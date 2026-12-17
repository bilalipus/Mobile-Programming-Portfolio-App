import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:riskfolio/models/asset.dart';
import 'package:riskfolio/services/mock_price_service.dart';
import 'package:riskfolio/services/storage_service.dart';
import 'package:riskfolio/viewmodels/asset_view_model.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => SharedPreferences.setMockInitialValues({}));

  Future<AssetViewModel> newViewModel() async {
    final vm = AssetViewModel(StorageService(), MockPriceService());
    await vm.load();
    return vm;
  }

  test('gold coins are converted to grams of pure gold', () async {
    final vm = await newViewModel();
    await vm.addAsset(
      const Asset(
        id: '1',
        type: AssetType.gold,
        symbol: 'GOLD',
        quantity: 2,
        purchasePrice: 4000,
        goldUnit: GoldUnit.quarter,
      ),
    );

    // 2 quarters × (1.75 g × 0.916) × ₺3,000 per gram
    expect(vm.totalValueTry, closeTo(2 * 1.75 * 0.916 * 3000, 0.001));
  });

  test('SPY profit includes the exchange rate change', () async {
    final vm = await newViewModel();
    await vm.addAsset(
      const Asset(
        id: '1',
        type: AssetType.spy,
        symbol: 'SPY',
        quantity: 1,
        purchasePrice: 500, // bought at $500
        purchaseUsdTry: 30, // when 1 USD was ₺30
      ),
    );

    // cost: 1 × 500 × 30 = ₺15,000; now: 1 × 600 × 34 = ₺20,400
    expect(vm.totalCostTry, 15000);
    expect(vm.totalValueTry, 20400);
    expect(vm.totalProfitTry, 5400);
  });

  test('assets are saved and loaded back', () async {
    final first = await newViewModel();
    await first.addAsset(
      const Asset(
        id: '1',
        type: AssetType.bist,
        symbol: 'THYAO',
        quantity: 10,
        purchasePrice: 280,
      ),
    );

    // A new ViewModel simulates reopening the app.
    final reopened = await newViewModel();
    expect(reopened.assets.single.symbol, 'THYAO');
    expect(reopened.totalValueTry, 10 * 300);
  });

  test('deleting an asset removes it and its value', () async {
    final vm = await newViewModel();
    await vm.addAsset(
      const Asset(
        id: '1',
        type: AssetType.forex,
        symbol: 'USD',
        quantity: 100,
        purchasePrice: 30,
      ),
    );
    await vm.deleteAsset('1');

    expect(vm.assets, isEmpty);
    expect(vm.totalValueTry, 0);

    final reopened = await newViewModel();
    expect(reopened.assets, isEmpty);
  });

  test('portfolio risk is measured after an asset is added', () async {
    final vm = await newViewModel();
    expect(vm.portfolioRisk, isNull); // nothing to measure yet

    await vm.addAsset(
      const Asset(
        id: '1',
        type: AssetType.bist,
        symbol: 'THYAO',
        quantity: 10,
        purchasePrice: 280,
      ),
    );

    final risk = vm.portfolioRisk!;
    expect(risk.days, 252); // the sample history has 252 weekdays
    // Sample BIST prices swing about 2% a day: ≈ 32% a year, class 7.
    expect(risk.annualVolatility, greaterThan(0.25));
    expect(risk.riskClass, 7);
  });

  test('allocation adds up values per asset type', () async {
    final vm = await newViewModel();
    await vm.addAsset(
      const Asset(
        id: '1',
        type: AssetType.forex,
        symbol: 'USD',
        quantity: 100,
        purchasePrice: 30,
      ),
    );
    await vm.addAsset(
      const Asset(
        id: '2',
        type: AssetType.forex,
        symbol: 'EUR',
        quantity: 100,
        purchasePrice: 35,
      ),
    );

    expect(vm.valueByType[AssetType.forex], 100 * 34 + 100 * 37);
    expect(vm.valueByType[AssetType.gold], 0);
  });
}
