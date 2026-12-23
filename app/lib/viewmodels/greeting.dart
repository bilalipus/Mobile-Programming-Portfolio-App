import 'dart:ui' show Locale;

import '../l10n/app_localizations.dart';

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
