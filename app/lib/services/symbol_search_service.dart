import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../models/asset.dart';
import '../models/symbol_catalog.dart';

/// One search result, e.g. THYAO · Türk Hava Yolları.
class SymbolSuggestion {
  const SymbolSuggestion(this.symbol, this.name);

  /// Ticker as the app stores it: THYAO (no .IS), AAPL, BRK-B.
  final String symbol;
  final String name;

  @override
  bool operator ==(Object other) =>
      other is SymbolSuggestion && other.symbol == symbol;

  @override
  int get hashCode => symbol.hashCode;
}

/// Finds tickers by symbol or company name for the Add Asset form.
///
/// Asks Yahoo Finance's search endpoint first; if that fails or finds
/// nothing, searches the built-in list of well-known companies.
class SymbolSearchService {
  SymbolSearchService({
    http.Client? client,
    this.timeout = const Duration(seconds: 5),
  }) : _client = client ?? http.Client();

  final http.Client _client;
  final Duration timeout;

  /// Suggestions are shown from this many typed characters on.
  static const minQueryLength = 3;
  static const maxResults = 6;

  /// Exchanges of US-listed stocks and ETFs in Yahoo's results.
  static const _usExchanges = {
    'NMS', 'NGM', 'NCM', 'NYQ', 'ASE', 'PCX', 'BTS', 'NAS', 'NYS', //
  };

  Future<List<SymbolSuggestion>> search(String query, AssetType market) async {
    final text = query.trim();
    if (text.length < minQueryLength) return [];

    try {
      final online = await _searchYahoo(text, market);
      if (online.isNotEmpty) return online;
    } catch (e) {
      debugPrint('Symbol search on Yahoo failed, using built-in list: $e');
    }
    return searchCatalog(text, market);
  }

  Future<List<SymbolSuggestion>> _searchYahoo(
    String query,
    AssetType market,
  ) async {
    final uri = Uri.https('query1.finance.yahoo.com', '/v1/finance/search', {
      'q': query,
      'quotesCount': '15',
      'newsCount': '0',
      'listsCount': '0',
    });
    final response = await _client
        .get(uri, headers: {'User-Agent': 'Mozilla/5.0 Riskfolio'})
        .timeout(timeout);
    if (response.statusCode != 200) {
      throw Exception('HTTP ${response.statusCode}');
    }
    return parseYahooSearch(response.body, market);
  }

  /// Keeps the results that belong to [market]: BIST shares (.IS),
  /// US-listed stocks and ETFs, or coins priced in USD (-USD).
  static List<SymbolSuggestion> parseYahooSearch(
    String body,
    AssetType market,
  ) {
    final json = jsonDecode(body) as Map<String, dynamic>;
    final quotes = (json['quotes'] as List<dynamic>?) ?? [];
    final results = <SymbolSuggestion>[];

    for (final item in quotes) {
      final quote = item as Map<String, dynamic>;
      final symbol = quote['symbol'] as String?;
      final type = quote['quoteType'] as String?;
      final exchange = quote['exchange'] as String?;
      final name =
          (quote['longname'] ?? quote['shortname'] ?? symbol) as String?;
      if (symbol == null || name == null) continue;

      if (market == AssetType.crypto) {
        // Coins priced in dollars: BTC-USD -> BTC
        if (type != 'CRYPTOCURRENCY' || !symbol.endsWith('-USD')) continue;
        results.add(
          SymbolSuggestion(
            symbol.substring(0, symbol.length - 4),
            name.replaceAll(RegExp(r'\s*USD$'), ''),
          ),
        );
        continue;
      }
      if (type != 'EQUITY' && type != 'ETF') continue;

      if (market == AssetType.bist) {
        if (!symbol.endsWith('.IS')) continue;
        results.add(
          SymbolSuggestion(symbol.substring(0, symbol.length - 3), name),
        );
      } else if (market == AssetType.us) {
        if (!_usExchanges.contains(exchange)) continue;
        if (symbol.contains('.') || symbol.contains('=')) continue;
        results.add(SymbolSuggestion(symbol, name));
      }
    }
    return results.toSet().take(maxResults).toList();
  }

  /// Searches the built-in list: tickers starting with the query first,
  /// then names containing it.
  static List<SymbolSuggestion> searchCatalog(String query, AssetType market) {
    final catalog = switch (market) {
      AssetType.bist => bistCatalog,
      AssetType.us => usCatalog,
      AssetType.crypto => cryptoCatalog,
      _ => const <(String, String)>[],
    };
    final q = _fold(query);
    final bySymbol = [
      for (final (symbol, name) in catalog)
        if (_fold(symbol).startsWith(q)) SymbolSuggestion(symbol, name),
    ];
    final byName = [
      for (final (symbol, name) in catalog)
        if (!_fold(symbol).startsWith(q) && _fold(name).contains(q))
          SymbolSuggestion(symbol, name),
    ];
    return [...bySymbol, ...byName].take(maxResults).toList();
  }

  /// Lower case without Turkish letters, so "turk" finds "Türk".
  static String _fold(String text) => text
      .replaceAll('İ', 'i')
      .replaceAll('I', 'ı')
      .toLowerCase()
      .replaceAll('ı', 'i')
      .replaceAll('ğ', 'g')
      .replaceAll('ü', 'u')
      .replaceAll('ş', 's')
      .replaceAll('ö', 'o')
      .replaceAll('ç', 'c');
}
