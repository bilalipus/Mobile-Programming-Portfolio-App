import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:riskfolio/models/asset.dart';
import 'package:riskfolio/services/symbol_search_service.dart';

void main() {
  final yahooAnswer = jsonEncode({
    'quotes': [
      {
        'symbol': 'THYAO.IS',
        'shortname': 'TURK HAVA YOLLARI',
        'quoteType': 'EQUITY',
        'exchange': 'IST',
      },
      {
        'symbol': 'AAPL',
        'longname': 'Apple Inc.',
        'quoteType': 'EQUITY',
        'exchange': 'NMS',
      },
      {
        'symbol': 'AAPL.MX',
        'longname': 'Apple Inc.',
        'quoteType': 'EQUITY',
        'exchange': 'MEX',
      },
      {
        'symbol': 'BTC-USD',
        'shortname': 'Bitcoin USD',
        'quoteType': 'CRYPTOCURRENCY',
        'exchange': 'CCC',
      },
      {
        'symbol': 'BTC-EUR',
        'shortname': 'Bitcoin EUR',
        'quoteType': 'CRYPTOCURRENCY',
        'exchange': 'CCC',
      },
      {
        'symbol': 'AAPL260116C00200000',
        'quoteType': 'OPTION',
        'exchange': 'OPR',
      },
    ],
  });

  test('BIST results drop the .IS suffix', () {
    final results = SymbolSearchService.parseYahooSearch(
      yahooAnswer,
      AssetType.bist,
    );
    expect(results.map((r) => r.symbol), ['THYAO']);
  });

  test('US results keep only US-listed stocks and ETFs', () {
    final results = SymbolSearchService.parseYahooSearch(
      yahooAnswer,
      AssetType.us,
    );
    expect(results.map((r) => r.symbol), ['AAPL']);
    expect(results.single.name, 'Apple Inc.');
  });

  test('crypto results keep coins priced in dollars', () {
    final results = SymbolSearchService.parseYahooSearch(
      yahooAnswer,
      AssetType.crypto,
    );
    expect(results.map((r) => r.symbol), ['BTC']);
    expect(results.single.name, 'Bitcoin');
  });

  test('nothing is searched before the 3rd character', () async {
    var calls = 0;
    final service = SymbolSearchService(
      client: MockClient((_) async {
        calls++;
        return http.Response(yahooAnswer, 200);
      }),
    );
    expect(await service.search('TH', AssetType.bist), isEmpty);
    expect(calls, 0);
  });

  test('the built-in list is used when Yahoo fails', () async {
    final service = SymbolSearchService(
      client: MockClient((_) async => http.Response('', 429)),
    );
    final results = await service.search('turk', AssetType.bist);
    expect(results.map((r) => r.symbol), containsAll(['THYAO', 'TTKOM']));
  });

  test('built-in list matches tickers first, then names', () {
    final results = SymbolSearchService.searchCatalog('app', AssetType.us);
    expect(results.first.symbol, 'AAPL');
  });
}
