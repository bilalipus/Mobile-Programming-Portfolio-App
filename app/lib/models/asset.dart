/// The four asset types the app tracks.
enum AssetType {
  bist('BIST'),
  us('US Stock'), // any US-listed share or ETF, e.g. AAPL, SPY
  gold('Gold'),
  forex('Forex');

  const AssetType(this.label);
  final String label;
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
  });

  final String id;
  final AssetType type;

  /// BIST: ticker (THYAO). US: ticker (AAPL). Forex: USD, EUR...
  /// Gold: GOLD.
  final String symbol;

  /// Shares, grams, coins or currency amount, depending on the type.
  final double quantity;

  /// Price paid per unit, in the asset's [currency].
  final double purchasePrice;

  /// Only for gold.
  final GoldUnit? goldUnit;

  /// Older SPY entries saved the USD/TRY rate on the day they were bought.
  /// No longer asked: US stocks are tracked in dollars.
  final double? purchaseUsdTry;

  /// US stocks are priced and tracked in USD, everything else in TRY.
  bool get isUsd => type == AssetType.us;
  String get currency => isUsd ? 'USD' : 'TRY';

  /// How many price units the holding is: shares, grams of pure gold or
  /// currency units. Value = units × price of one unit.
  double get units =>
      type == AssetType.gold ? quantity * goldUnit!.gramsOfPureGold : quantity;

  /// What the user paid, in the asset's [currency].
  double get cost => quantity * purchasePrice;

  String get displayName => switch (type) {
    AssetType.bist => symbol,
    AssetType.gold => '${goldUnit!.label} Gold',
    AssetType.forex => symbol,
    AssetType.us => symbol,
  };

  String get quantityUnit => switch (type) {
    AssetType.bist || AssetType.us => 'shares',
    AssetType.gold => goldUnit == GoldUnit.gram ? 'g' : 'pcs',
    AssetType.forex => symbol,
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
  );
}
