import 'dart:ui' show Locale;

import '../l10n/app_localizations.dart';

/// The greeting at the top of Home, from the device's clock:
///   05:00–11:59 Good morning
///   12:00–17:59 Good afternoon
///   18:00–04:59 Good evening
/// followed by the first name when we know it.
/// In English unless [strings] is given.
String greetingFor(DateTime time, String? name, [AppLocalizations? strings]) {
  final l = strings ?? lookupAppLocalizations(const Locale('en'));
  final hour = time.hour;
  final greeting = hour >= 5 && hour < 12
      ? l.greetingMorning
      : hour >= 12 && hour < 18
      ? l.greetingAfternoon
      : l.greetingEvening;
  final firstName = name?.trim().split(RegExp(r'\s+')).first ?? '';
  return firstName.isEmpty ? greeting : l.greetingWithName(greeting, firstName);
}
