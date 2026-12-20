// Small helpers to show money and percentages consistently.

/// 12345.6 -> "₺12,345.60"
String formatTry(double value) =>
    '${value < 0 ? '-' : ''}₺${_withSeparators(value.abs())}';

/// 500 -> "+₺500.00", -500 -> "-₺500.00"
String formatSignedTry(double value) =>
    '${value >= 0 ? '+' : ''}${formatTry(value)}';

/// 1234.5 -> "\$1,234.50"
String formatUsd(double value) =>
    '${value < 0 ? '-' : ''}\$${_withSeparators(value.abs())}';

/// Money in 'TRY' or 'USD'.
String formatMoney(double value, String currency) =>
    currency == 'USD' ? formatUsd(value) : formatTry(value);

/// Signed money in 'TRY' or 'USD': "+\$12.00", "-₺5.00".
String formatSignedMoney(double value, String currency) =>
    '${value >= 0 ? '+' : ''}${formatMoney(value, currency)}';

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

/// 9:05 pm -> "21:05"
String formatClock(DateTime time) =>
    '${time.hour.toString().padLeft(2, '0')}:'
    '${time.minute.toString().padLeft(2, '0')}';
