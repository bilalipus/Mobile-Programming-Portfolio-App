import 'package:flutter_test/flutter_test.dart';

import 'package:riskfolio/models/return_period.dart';

void main() {
  // Mon 1 – Fri 12 Dec 2025, weekdays only.
  final history = {
    '2025-12-01': 100.0,
    '2025-12-02': 101.0,
    '2025-12-03': 102.0,
    '2025-12-04': 103.0,
    '2025-12-05': 104.0,
    '2025-12-08': 105.0,
    '2025-12-09': 106.0,
    '2025-12-10': 107.0,
    '2025-12-11': 108.0,
    '2025-12-12': 109.0,
  };

  test('1D starts at the close before the latest one', () {
    expect(priceAtStart(history, ReturnPeriod.day), 108.0);
  });

  test('1W starts at the last close a week before the latest one', () {
    // latest 12 Dec -> limit 5 Dec
    expect(priceAtStart(history, ReturnPeriod.week), 104.0);
  });

  test('a week back over a holiday uses the close before it', () {
    final withGap = Map.of(history)..remove('2025-12-05');
    expect(priceAtStart(withGap, ReturnPeriod.week), 103.0);
  });

  test('too little history gives null', () {
    expect(priceAtStart({'2025-12-12': 1.0}, ReturnPeriod.day), isNull);
    expect(
      priceAtStart({'2025-12-11': 1.0, '2025-12-12': 2.0}, ReturnPeriod.week),
      isNull,
    );
    expect(priceAtStart(history, ReturnPeriod.all), isNull);
  });
}
