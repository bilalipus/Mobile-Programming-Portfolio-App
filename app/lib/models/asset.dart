/// The four asset types listed in the README.
enum AssetType {
  bist('BIST'),
  gold('Gold'),
  forex('Forex'),
  spy('SPY');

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

  /// BIST: ticker (THYAO). Forex: USD or EUR. Gold: GOLD. SPY: SPY.
  final String symbol;

  /// Shares, grams, coins or currency amount, depending on the type.
  final double quantity;

  /// Price paid per unit: in USD for SPY, in TRY for everything else.
  final double purchasePrice;

  /// Only for gold.
  final GoldUnit? goldUnit;

  /// Only for SPY: the USD/TRY rate on the day it was bought.
  final double? purchaseUsdTry;

  /// What the user paid, in TRY.
  double get costTry => type == AssetType.spy
      ? quantity * purchasePrice * (purchaseUsdTry ?? 0)
      : quantity * purchasePrice;

  String get displayName => switch (type) {
    AssetType.bist => symbol,
    AssetType.gold => '${goldUnit!.label} Gold',
    AssetType.forex => symbol,
    AssetType.spy => 'SPY',
  };

  String get quantityUnit => switch (type) {
    AssetType.bist || AssetType.spy => 'shares',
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
    type: AssetType.values.byName(json['type'] as String),
    symbol: json['symbol'] as String,
    quantity: (json['quantity'] as num).toDouble(),
    purchasePrice: (json['purchasePrice'] as num).toDouble(),
    goldUnit: json['goldUnit'] == null
        ? null
        : GoldUnit.values.byName(json['goldUnit'] as String),
    purchaseUsdTry: (json['purchaseUsdTry'] as num?)?.toDouble(),
  );
}
