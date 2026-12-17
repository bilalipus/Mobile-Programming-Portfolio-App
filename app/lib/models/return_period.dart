import '../services/price_service.dart';

/// The time span the Home screen shows gains for.
enum ReturnPeriod {
  day('1D'),
  week('1W'),
  all('All');

  const ReturnPeriod(this.label);
  final String label;
}

/// Price of one unit at the start of [period], read from [history]:
/// - day: the close before the latest close (so on a weekend it shows
///   Friday's move, not zero)
/// - week: the last close at least 7 days before the latest close
/// Returns null when the history is too short, and for [ReturnPeriod.all],
/// which starts at the purchase price instead.
double? priceAtStart(DailyPrices history, ReturnPeriod period) {
  final days = history.keys.toList()..sort();
  if (days.length < 2) return null;

  switch (period) {
    case ReturnPeriod.all:
      return null;
    case ReturnPeriod.day:
      return history[days[days.length - 2]];
    case ReturnPeriod.week:
      final latest = DateTime.parse(days.last);
      final limit = dayKey(latest.subtract(const Duration(days: 7)));
      String? start;
      for (final day in days) {
        if (day.compareTo(limit) > 0) break;
        start = day;
      }
      return start == null ? null : history[start];
  }
}
