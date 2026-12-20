import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:riskfolio/models/asset.dart';
import 'package:riskfolio/models/return_period.dart';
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

  test('US stocks are valued and gain in dollars', () async {
    final vm = await newViewModel();
    const apple = Asset(
      id: '1',
      type: AssetType.us,
      symbol: 'AAPL',
      quantity: 2,
      purchasePrice: 200, // bought at \$200
    );
    await vm.addAsset(apple);

    // Sample prices: AAPL \$230, 1 USD = ₺34.
    expect(vm.valueInCurrency(apple), 460);
    expect(vm.profitOf(apple, ReturnPeriod.all), 60); // dollars
    expect(vm.totalValueTry, 460 * 34);
    // The total converts the dollar gain at today's rate.
    expect(vm.totalProfitTry, 60 * 34);
    expect(vm.totalProfitPercent, closeTo(60 / 400 * 100, 1e-9));
  });

  test('old SPY entries still load as US stocks', () {
    final asset = Asset.fromJson({
      'id': '1',
      'type': 'spy',
      'symbol': 'SPY',
      'quantity': 1,
      'purchasePrice': 500,
      'goldUnit': null,
      'purchaseUsdTry': 30,
    });
    expect(asset.type, AssetType.us);
    expect(asset.currency, 'USD');
  });

  test('daily and weekly gains come from the price history', () async {
    final vm = await newViewModel();
    const thy = Asset(
      id: '1',
      type: AssetType.bist,
      symbol: 'THYAO',
      quantity: 10,
      purchasePrice: 280,
    );
    await vm.addAsset(thy);

    for (final period in [ReturnPeriod.day, ReturnPeriod.week]) {
      vm.selectPeriod(period);
      final profit = vm.profitOf(thy);
      expect(profit, isNotNull, reason: period.label);
      expect(vm.totalProfitTry, closeTo(profit!, 1e-9));
    }
    vm.selectPeriod(ReturnPeriod.all);
    expect(vm.totalProfitTry, 10 * (300 - 280));
  });

  test('chart groups small holdings as Other', () async {
    final vm = await newViewModel();
    for (var i = 0; i < 8; i++) {
      await vm.addAsset(
        Asset(
          id: '$i',
          type: AssetType.forex,
          symbol: ['USD', 'EUR', 'GBP', 'CHF', 'JPY', 'CAD', 'AUD', 'SAR'][i],
          quantity: 100,
          purchasePrice: 1,
        ),
      );
    }
    final slices = vm.allocation;
    expect(slices, hasLength(AssetViewModel.maxChartSlices));
    expect(slices.last.label, 'Other');
    expect(
      slices.fold(0.0, (sum, slice) => sum + slice.valueTry),
      closeTo(vm.totalValueTry, 1e-6),
    );
  });

  test('a deposit grows with daily interest and has no price risk',
      () async {
    final vm = await newViewModel();
    final deposit = Asset(
      id: '1',
      type: AssetType.deposit,
      symbol: 'TRY',
      quantity: 100000,
      purchasePrice: 1,
      interestRate: 0.45,
      startDate: DateTime.now().subtract(const Duration(days: 73)),
    );
    await vm.addAsset(deposit);

    // ₺100,000 × 45% × 73 / 365 = ₺9,000
    expect(vm.valueOf(deposit), closeTo(109000, 1e-6));
    expect(vm.profitOf(deposit, ReturnPeriod.all), closeTo(9000, 1e-6));
    // One week of interest: 100,000 × 45% × 7 / 365
    expect(
      vm.profitOf(deposit, ReturnPeriod.week),
      closeTo(100000 * 0.45 * 7 / 365, 1e-6),
    );
    expect(vm.portfolioRisk!.riskClass, 1);

    // Saved and loaded back with its rate and date.
    final reopened = await newViewModel();
    expect(reopened.assets.single.interestRate, 0.45);
    expect(reopened.valueOf(reopened.assets.single), closeTo(109000, 1e-6));
  });

  test('crypto is tracked in dollars', () async {
    final vm = await newViewModel();
    const btc = Asset(
      id: '1',
      type: AssetType.crypto,
      symbol: 'BTC',
      quantity: 0.1,
      purchasePrice: 80000,
    );
    await vm.addAsset(btc);

    // Sample prices: BTC \$90,000, 1 USD = ₺34.
    expect(vm.valueInCurrency(btc), closeTo(9000, 1e-6));
    expect(vm.profitOf(btc, ReturnPeriod.all), closeTo(1000, 1e-6));
    expect(vm.valueOf(btc), closeTo(9000 * 34, 1e-6));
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

  test('remembers when prices were last loaded', () async {
    final before = DateTime.now();
    final vm = await newViewModel();
    expect(vm.lastUpdated, isNotNull);
    expect(vm.lastUpdated!.isBefore(before), isFalse);
  });
}
