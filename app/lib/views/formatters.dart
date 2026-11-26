// Small helpers to show money and percentages consistently.

/// 12345.6 -> "₺12,345.60"
String formatTry(double value) =>
    '${value < 0 ? '-' : ''}₺${_withSeparators(value.abs())}';

/// 500 -> "+₺500.00", -500 -> "-₺500.00"
String formatSignedTry(double value) =>
    '${value >= 0 ? '+' : ''}${formatTry(value)}';

/// 4.5 -> "+4.50%"
String formatPercent(double value) =>
    '${value >= 0 ? '+' : ''}${value.toStringAsFixed(2)}%';

/// 2.0 -> "2", 2.5 -> "2.5"
String formatQuantity(double value) =>
    value == value.roundToDouble() ? value.toInt().toString() : '$value';

String _withSeparators(double value) {
  final parts = value.toStringAsFixed(2).split('.');
  final whole = parts[0].replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (_) => ',',
  );
  return '$whole.${parts[1]}';
}
