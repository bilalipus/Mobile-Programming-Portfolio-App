// Small helpers to show money and percentages consistently.
//
// They follow the app's language (Intl.defaultLocale, set by
// SettingsViewModel): English 12,345.60 · Turkish 12.345,60.

import 'package:intl/intl.dart';

bool get _turkish => Intl.getCurrentLocale().startsWith('tr');

/// 12345.6 -> "12,345.60" (English) or "12.345,60" (Turkish).
String _amount(double value) =>
    NumberFormat.decimalPatternDigits(decimalDigits: 2).format(value);

/// 12345.6 -> "₺12,345.60" / "₺12.345,60"
String formatTry(double value) =>
    '${value < 0 ? '-' : ''}₺${_amount(value.abs())}';

/// 500 -> "+₺500.00", -500 -> "-₺500.00"
String formatSignedTry(double value) =>
    '${value >= 0 ? '+' : ''}${formatTry(value)}';

/// 1234.5 -> "\$1,234.50" / "\$1.234,50"
String formatUsd(double value) =>
    '${value < 0 ? '-' : ''}\$${_amount(value.abs())}';

/// Money in 'TRY' or 'USD'.
String formatMoney(double value, String currency) =>
    currency == 'USD' ? formatUsd(value) : formatTry(value);

/// Signed money in 'TRY' or 'USD': "+\$12.00", "-₺5.00".
String formatSignedMoney(double value, String currency) =>
    '${value >= 0 ? '+' : ''}${formatMoney(value, currency)}';

/// 4.5 -> "+4.50%" (English) or "+%4,50" (Turkish: % comes first).
String formatPercent(double value) {
  final sign = value >= 0 ? '+' : '-';
  final number = _amount(value.abs());
  return _turkish ? '$sign%$number' : '$sign$number%';
}

/// A share without a sign: 12.34 -> "12.3%" (English) or "%12,3" (Turkish).
String formatShareOf(double percent) {
  final number = NumberFormat.decimalPatternDigits(decimalDigits: 1).format(percent);
  return _turkish ? '%$number' : '$number%';
}

/// 2.0 -> "2", 2.5 -> "2.5" / "2,5"
String formatQuantity(double value) =>
    (NumberFormat.decimalPattern()..maximumFractionDigits = 8).format(value);

/// 9:05 pm -> "21:05"
String formatClock(DateTime time) =>
    '${time.hour.toString().padLeft(2, '0')}:'
    '${time.minute.toString().padLeft(2, '0')}';
