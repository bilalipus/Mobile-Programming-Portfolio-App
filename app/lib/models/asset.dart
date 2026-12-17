/// The kinds of assets the app tracks.
enum AssetType {
  bist('BIST'),
  us('US Stock'), // any US-listed share or ETF, e.g. AAPL, SPY
  crypto('Crypto'), // e.g. BTC, ETH, priced in USD
  gold('Gold'),
  silver('Silver'), // grams
  forex('Forex'),
  deposit('Deposit'); // TRY time deposit with a fixed yearly rate

  const AssetType(this.label);
  final String label;

  /// Priced and tracked in USD; everything else in TRY.
  bool get isUsd => this == us || this == crypto;
}


/// Gold units. Turkish gold coins are 22 karat (916/1000 pure), so each
/// coin is converted to grams of pure gold and valued with the gram price.
enum GoldUnit {
  gram('Gram', 1.0),
  quarter('Quarter', 1.75 * 0.916), // çeyrek: 1.75 g × 0.916 ≈ 1.60 g
  half('Half', 3.5 * 0.916), // yarım: 3.50 g × 0.916 ≈ 3.21 g
  full('Full', 7.0 * 0.916); // tam: 7.00 g × 0.916 ≈ 6.41 g

  const GoldUnit(this.label, this.gramsOfPureGold);
  final String label;
  final double gramsOfPureGold;
}

/// One holding the user owns, e.g. "10 THYAO bought at ₺280".
class Asset {
  const Asset({
    required this.id,
    required this.type,
    required this.symbol,
    required this.quantity,
    required this.purchasePrice,
    this.goldUnit,
    this.purchaseUsdTry,
    this.interestRate,
    this.startDate,
  });

  final String id;
  final AssetType type;

  /// BIST: ticker (THYAO). US: ticker (AAPL). Crypto: BTC, ETH...
  /// Forex: USD, EUR... Gold: GOLD. Silver: SILVER. Deposit: TRY.
  final String symbol;

  /// Shares, coins, grams, currency amount or deposited TRY.
  final double quantity;

  /// Price paid per unit, in the asset's [currency].
  final double purchasePrice;

  /// Only for gold.
  final GoldUnit? goldUnit;

  /// Older SPY entries saved the USD/TRY rate on the day they were bought.
  /// No longer asked: US stocks are tracked in dollars.
  final double? purchaseUsdTry;

  /// Only for deposits: yearly interest rate, 0.45 = 45%.
  final double? interestRate;

  /// Only for deposits: the day the money was deposited.
  final DateTime? startDate;

  /// US stocks and crypto are tracked in USD, everything else in TRY.
  bool get isUsd => type.isUsd;
  String get currency => isUsd ? 'USD' : 'TRY';

  /// How many price units the holding is: shares, grams of pure gold or
  /// currency units. Value = units × price of one unit.
  double get units =>
      type == AssetType.gold ? quantity * goldUnit!.gramsOfPureGold : quantity;

  /// What the user paid, in the asset's [currency].
  double get cost => quantity * purchasePrice;

  String get displayName => switch (type) {
    AssetType.bist || AssetType.us || AssetType.crypto => symbol,
    AssetType.gold => '${goldUnit!.label} Gold',
    AssetType.silver => 'Silver',
    AssetType.forex => symbol,
    AssetType.deposit =>
      'Deposit ${_trimNumber((interestRate ?? 0) * 100)}%',
  };

  String get quantityUnit => switch (type) {
    AssetType.bist || AssetType.us => 'shares',
    AssetType.crypto => symbol,
    AssetType.gold => goldUnit == GoldUnit.gram ? 'g' : 'pcs',
    AssetType.silver => 'g',
    AssetType.forex => symbol,
    AssetType.deposit => 'TRY',
  };

  /// Converts the asset to a map, so it can be stored as JSON text.
  Map<String, dynamic> toJson() => {
    'id': id,
    'type': type.name,
    'symbol': symbol,
    'quantity': quantity,
    'purchasePrice': purchasePrice,
    'goldUnit': goldUnit?.name,
    'purchaseUsdTry': purchaseUsdTry,
    'interestRate': interestRate,
    'startDate': startDate?.toIso8601String(),
  };

  /// Rebuilds an asset from the stored JSON map.
  factory Asset.fromJson(Map<String, dynamic> json) => Asset(
    id: json['id'] as String,
    // Before US stocks, the only US asset was saved as type 'spy'.
    type: json['type'] == 'spy'
        ? AssetType.us
        : AssetType.values.byName(json['type'] as String),
    symbol: json['symbol'] as String,
    quantity: (json['quantity'] as num).toDouble(),
    purchasePrice: (json['purchasePrice'] as num).toDouble(),
    goldUnit: json['goldUnit'] == null
        ? null
        : GoldUnit.values.byName(json['goldUnit'] as String),
    purchaseUsdTry: (json['purchaseUsdTry'] as num?)?.toDouble(),
    interestRate: (json['interestRate'] as num?)?.toDouble(),
    startDate: json['startDate'] == null
        ? null
        : DateTime.parse(json['startDate'] as String),
  );
}

/// 45.0 -> "45", 47.5 -> "47.5"
String _trimNumber(double value) => value == value.roundToDouble()
    ? value.toInt().toString()
    : value.toStringAsFixed(1);

/// Value of 1 TRY deposited at [asset.startDate], on [day]: simple yearly
/// interest, accrued daily (1 + rate × days / 365). Before the start
/// date it is 1.
double depositGrowth(Asset asset, DateTime day) {
  final start = asset.startDate ?? day;
  final days = DateTime.utc(day.year, day.month, day.day)
      .difference(DateTime.utc(start.year, start.month, start.day))
      .inDays;
  if (days <= 0) return 1;
  return 1 + (asset.interestRate ?? 0) * days / 365;
}
