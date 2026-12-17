import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:riskfolio/services/fallback_price_service.dart';
import 'package:riskfolio/services/mock_price_service.dart';
import 'package:riskfolio/services/yahoo_price_service.dart';

String chartJson(double price) => jsonEncode({
  'chart': {
    'result': [
      {
        'meta': {'regularMarketPrice': price},
      },
    ],
    'error': null,
  },
});

/// A fake Yahoo that answers from a fixed price list and counts requests.
class FakeYahoo {
  FakeYahoo(this.prices);
  final Map<String, double> prices;
  final requested = <String>[];

  http.Client get client => MockClient((request) async {
    final symbol = Uri.decodeComponent(request.url.pathSegments.last);
    requested.add(symbol);
    final price = prices[symbol];
    if (price == null) return http.Response('Too Many Requests', 429);
    return http.Response(chartJson(price), 200);
  });
}

void main() {
  test('uses the right Yahoo symbols', () async {
    final yahoo = FakeYahoo({
      'THYAO.IS': 310.5,
      'SPY': 650,
      'USDTRY=X': 42,
      'EURTRY=X': 48,
    });
    final service = YahooPriceService(client: yahoo.client);

    expect(await service.bistPriceTry('thyao'), 310.5);
    expect(await service.usStockPriceUsd('SPY'), 650);
    expect(await service.fxRateTry('USD'), 42);
    expect(await service.fxRateTry('EUR'), 48);
  });

  test('gram gold in TRY = GC=F × USDTRY ÷ 31.1035', () async {
    final yahoo = FakeYahoo({'GC=F': 4000, 'USDTRY=X': 42});
    final service = YahooPriceService(client: yahoo.client);

    expect(
      await service.goldGramPriceTry(),
      closeTo(4000 * 42 / 31.1035, 0.0001),
    );
  });

  test('asks Yahoo once per symbol during one refresh', () async {
    final yahoo = FakeYahoo({'USDTRY=X': 42, 'SPY': 650, 'GC=F': 4000});
    final service = YahooPriceService(client: yahoo.client);

    await service.fxRateTry('USD');
    await service.usStockPriceUsd('SPY');
    await service.goldGramPriceTry(); // needs USDTRY=X again

    expect(yahoo.requested.where((s) => s == 'USDTRY=X'), hasLength(1));

    service.beginRefresh();
    await service.fxRateTry('USD');
    expect(yahoo.requested.where((s) => s == 'USDTRY=X'), hasLength(2));
  });

  test('a rate limit throws PriceFetchException', () async {
    final service = YahooPriceService(client: FakeYahoo({}).client);
    expect(service.usStockPriceUsd('SPY'), throwsA(isA<PriceFetchException>()));
  });

  test('bad JSON throws PriceFetchException', () {
    expect(
      () => YahooPriceService.parseChartPrice('{"chart":{"result":[]}}', 'X'),
      throwsA(isA<PriceFetchException>()),
    );
  });

  test('falls back to sample prices when Yahoo fails', () async {
    final yahoo = FakeYahoo({'SPY': 650}); // everything else is rate limited
    final service = FallbackPriceService(
      YahooPriceService(client: yahoo.client),
      MockPriceService(),
    );

    expect(await service.usStockPriceUsd('SPY'), 650);
    expect(service.usingSampleData, isFalse);

    expect(await service.bistPriceTry('THYAO'), 300); // MockPriceService
    expect(service.usingSampleData, isTrue);

    // A new refresh starts clean again.
    service.beginRefresh();
    expect(service.usingSampleData, isFalse);
  });

  test('reads daily closes and skips days without a close', () {
    final body = jsonEncode({
      'chart': {
        'result': [
          {
            'meta': {'gmtoffset': 10800}, // Istanbul, UTC+3
            'timestamp': [1765864800, 1765951200, 1766037600],
            'indicators': {
              'quote': [
                {
                  'close': [310.0, null, 315.5],
                },
              ],
            },
          },
        ],
        'error': null,
      },
    });

    final history = YahooPriceService.parseChartHistory(body, 'THYAO.IS');
    expect(history, {'2025-12-16': 310.0, '2025-12-18': 315.5});
  });

  test('history falls back to sample prices when Yahoo fails', () async {
    final service = FallbackPriceService(
      YahooPriceService(client: FakeYahoo({}).client), // always 429
      MockPriceService(),
    );

    final history = await service.usStockHistoryUsd('SPY');
    expect(history, hasLength(252));
    expect(service.usingSampleData, isTrue);
  });
}
