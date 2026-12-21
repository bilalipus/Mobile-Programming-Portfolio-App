import 'package:flutter_test/flutter_test.dart';

import 'package:riskfolio/viewmodels/greeting.dart';

void main() {
  DateTime at(int hour, [int minute = 0]) => DateTime(2026, 12, 21, hour, minute);

  test('morning, afternoon and evening by the clock', () {
    expect(greetingFor(at(5), 'Bilal'), 'Good morning, Bilal');
    expect(greetingFor(at(11, 59), 'Bilal'), 'Good morning, Bilal');
    expect(greetingFor(at(12), 'Bilal'), 'Good afternoon, Bilal');
    expect(greetingFor(at(17, 59), 'Bilal'), 'Good afternoon, Bilal');
    expect(greetingFor(at(18), 'Bilal'), 'Good evening, Bilal');
    expect(greetingFor(at(0, 30), 'Bilal'), 'Good evening, Bilal');
    expect(greetingFor(at(4, 59), 'Bilal'), 'Good evening, Bilal');
  });

  test('uses the first name only', () {
    expect(greetingFor(at(9), 'Bilal Aytepe'), 'Good morning, Bilal');
  });

  test('no name, just the greeting', () {
    expect(greetingFor(at(9), null), 'Good morning');
    expect(greetingFor(at(9), '  '), 'Good morning');
  });
}
