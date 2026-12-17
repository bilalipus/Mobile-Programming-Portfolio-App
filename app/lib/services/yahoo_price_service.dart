import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import 'price_service.dart';

/// Thrown when Yahoo does not return a usable price
/// (rate limit, network error, unknown symbol, unexpected JSON).
class PriceFetchException implements Exception {
  PriceFetchException(this.message);
  final String message;

  @override
  String toString() => 'PriceFetchException: $message';
}

/// Real market prices from Yahoo Finance's public chart endpoint
/// (REST over HTTPS, JSON response).
///
/// Yahoo has no official API, so requests can be rate limited. Wrap this
/// service in a FallbackPriceService so the app falls back to sample prices.
class YahooPriceService implements PriceService {
  YahooPriceService({
    http.Client? client,
    this.cacheDuration = const Duration(minutes: 1),
    this.timeout = const Duration(seconds: 8),
    this.historyCacheDuration = const Duration(hours: 1),
  }) : _client = client ?? http.Client();

  /// Troy ounce in grams: Yahoo quotes gold (GC=F) in USD per ounce.
  static const gramsPerTroyOunce = 31.1035;

  static const _baseUrl = 'https://query1.finance.yahoo.com/v8/finance/chart/';

  final http.Client _client;
  final Duration cacheDuration;
  final Duration timeout;
  final Duration historyCacheDuration;

  /// Recent prices per Yahoo symbol, so one refresh asks for USDTRY=X once
  /// even when several assets need it.
  final Map<String, _CachedPrice> _cache = {};

  /// One year of daily prices per Yahoo symbol. Past prices do not change,
  /// so this cache is kept for an hour and is not cleared on refresh.
  final Map<String, _CachedHistory> _historyCache = {};

  @override
  bool get usingSampleData => false;

  /// A refresh asked for by the user should show new prices.
  @override
  void beginRefresh() => _cache.clear();

  @override
  Future<double> bistPriceTry(String symbol) =>
      _price('${symbol.toUpperCase()}.IS');

  @override
  Future<double> goldGramPriceTry() async {
    final ounceUsd = await _price('GC=F');
    final usdTry = await _price('USDTRY=X');
    return ounceUsd * usdTry / gramsPerTroyOunce;
  }

  @override
  Future<double> fxRateTry(String currency) =>
      _price('${currency.toUpperCase()}TRY=X');

  @override
  Future<double> usStockPriceUsd(String symbol) => _price(symbol.toUpperCase());

  @override
  Future<double> cryptoPriceUsd(String symbol) =>
      _price('${symbol.toUpperCase()}-USD');

  /// Silver (SI=F) is quoted in USD per troy ounce, like gold.
  @override
  Future<double> silverGramPriceTry() async {
    final ounceUsd = await _price('SI=F');
    final usdTry = await _price('USDTRY=X');
    return ounceUsd * usdTry / gramsPerTroyOunce;
  }

  @override
  Future<DailyPrices> bistHistoryTry(String symbol) =>
      _history('${symbol.toUpperCase()}.IS');

  @override
  Future<DailyPrices> goldGramHistoryTry() async => combineDaily(
    await _history('GC=F'),
    await _history('USDTRY=X'),
    (ounceUsd, usdTry) => ounceUsd * usdTry / gramsPerTroyOunce,
  );

  @override
  Future<DailyPrices> fxHistoryTry(String currency) =>
      _history('${currency.toUpperCase()}TRY=X');

  @override
  Future<DailyPrices> usStockHistoryUsd(String symbol) =>
      _history(symbol.toUpperCase());

  @override
  Future<DailyPrices> cryptoHistoryUsd(String symbol) =>
      _history('${symbol.toUpperCase()}-USD');

  @override
  Future<DailyPrices> silverGramHistoryTry() async => combineDaily(
    await _history('SI=F'),
    await _history('USDTRY=X'),
    (ounceUsd, usdTry) => ounceUsd * usdTry / gramsPerTroyOunce,
  );

  /// One year of daily closes of one Yahoo symbol, from the cache when fresh.
  Future<DailyPrices> _history(String yahooSymbol) {
    final cached = _historyCache[yahooSymbol];
    if (cached != null && cached.isFresh(historyCacheDuration)) {
      return cached.value;
    }

    final request = _get(yahooSymbol, {
      'range': '1y',
      'interval': '1d',
    }).then((body) => parseChartHistory(body, yahooSymbol));
    _historyCache[yahooSymbol] = _CachedHistory(request, DateTime.now());
    request.catchError((Object _) {
      _historyCache.remove(yahooSymbol);
      return <String, double>{};
    });
    return request;
  }

  /// Latest price of one Yahoo symbol, from the cache when it is fresh.
  Future<double> _price(String yahooSymbol) {
    final cached = _cache[yahooSymbol];
    if (cached != null && cached.isFresh(cacheDuration)) return cached.value;

    final request = _fetch(yahooSymbol);
    _cache[yahooSymbol] = _CachedPrice(request, DateTime.now());
    // A failed request must not stay in the cache.
    request.catchError((Object _) {
      _cache.remove(yahooSymbol);
      return 0.0;
    });
    return request;
  }

  Future<double> _fetch(String yahooSymbol) async => parseChartPrice(
    await _get(yahooSymbol, {'range': '1d', 'interval': '1d'}),
    yahooSymbol,
  );

  /// Calls Yahoo's chart endpoint and returns the JSON text.
  Future<String> _get(String yahooSymbol, Map<String, String> query) async {
    final uri = Uri.parse('$_baseUrl${Uri.encodeComponent(yahooSymbol)}')
        .replace(queryParameters: query);

    final http.Response response;
    try {
      response = await _client
          .get(uri, headers: {'User-Agent': 'Mozilla/5.0 Riskfolio'})
          .timeout(timeout);
    } on TimeoutException {
      throw PriceFetchException('$yahooSymbol: request timed out');
    } catch (e) {
      throw PriceFetchException('$yahooSymbol: $e');
    }

    if (response.statusCode == 429) {
      throw PriceFetchException('$yahooSymbol: rate limited (429)');
    }
    if (response.statusCode != 200) {
      throw PriceFetchException('$yahooSymbol: HTTP ${response.statusCode}');
    }
    return response.body;
  }

  /// Reads `chart.result[0].meta.regularMarketPrice` from a chart response.
  static double parseChartPrice(String body, String yahooSymbol) {
    try {
      final json = jsonDecode(body) as Map<String, dynamic>;
      final chart = json['chart'] as Map<String, dynamic>;
      final results = chart['result'] as List<dynamic>?;
      if (results == null || results.isEmpty) {
        throw PriceFetchException(
          '$yahooSymbol: no result (${chart['error']})',
        );
      }
      final meta =
          (results.first as Map<String, dynamic>)['meta']
              as Map<String, dynamic>;
      final price = meta['regularMarketPrice'] as num?;
      if (price == null || price <= 0) {
        throw PriceFetchException('$yahooSymbol: no market price');
      }
      return price.toDouble();
    } on PriceFetchException {
      rethrow;
    } catch (e) {
      throw PriceFetchException('$yahooSymbol: unexpected response ($e)');
    }
  }

  /// Reads the daily closes of a chart response:
  /// `timestamp[i]` (seconds, UTC) pairs with `indicators.quote[0].close[i]`.
  /// Days with no close (null) are skipped.
  static DailyPrices parseChartHistory(String body, String yahooSymbol) {
    try {
      final json = jsonDecode(body) as Map<String, dynamic>;
      final chart = json['chart'] as Map<String, dynamic>;
      final results = chart['result'] as List<dynamic>?;
      if (results == null || results.isEmpty) {
        throw PriceFetchException(
          '$yahooSymbol: no result (${chart['error']})',
        );
      }
      final result = results.first as Map<String, dynamic>;
      final meta = result['meta'] as Map<String, dynamic>;
      // Shift by the exchange's UTC offset so each close gets its local day.
      final offset = (meta['gmtoffset'] as num?)?.toInt() ?? 0;
      final timestamps = (result['timestamp'] as List<dynamic>?) ?? [];
      final indicators = result['indicators'] as Map<String, dynamic>;
      final quote =
          (indicators['quote'] as List<dynamic>).first as Map<String, dynamic>;
      final closes = quote['close'] as List<dynamic>;

      final prices = <String, double>{};
      for (var i = 0; i < timestamps.length && i < closes.length; i++) {
        final close = closes[i] as num?;
        if (close == null || close <= 0) continue;
        final seconds = (timestamps[i] as num).toInt() + offset;
        final day = DateTime.fromMillisecondsSinceEpoch(
          seconds * 1000,
          isUtc: true,
        );
        prices[dayKey(day)] = close.toDouble();
      }
      if (prices.length < 2) {
        throw PriceFetchException('$yahooSymbol: no price history');
      }
      return prices;
    } on PriceFetchException {
      rethrow;
    } catch (e) {
      throw PriceFetchException('$yahooSymbol: unexpected response ($e)');
    }
  }
}

class _CachedHistory {
  _CachedHistory(this.value, this.time);
  final Future<DailyPrices> value;
  final DateTime time;

  bool isFresh(Duration maxAge) => DateTime.now().difference(time) < maxAge;
}

class _CachedPrice {
  _CachedPrice(this.value, this.time);
  final Future<double> value;
  final DateTime time;

  bool isFresh(Duration maxAge) => DateTime.now().difference(time) < maxAge;
}
