// Checks and messages for the sign-in and sign-up forms. Kept apart from
// Firebase so they can be unit tested. Messages are in English unless
// [strings] is given.

import 'dart:ui' show Locale;

import '../l10n/app_localizations.dart';

/// Firebase's own minimum password length.
const minPasswordLength = 6;

final _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

AppLocalizations _english() => lookupAppLocalizations(const Locale('en'));

String? validateEmail(String? value, [AppLocalizations? strings]) {
  final l = strings ?? _english();
  final email = value?.trim() ?? '';
  if (email.isEmpty) return l.enterEmail;
  if (!_emailPattern.hasMatch(email)) return l.enterValidEmail;
  return null;
}

String? validatePassword(String? value, [AppLocalizations? strings]) {
  final l = strings ?? _english();
  final password = value ?? '';
  if (password.isEmpty) return l.enterPassword;
  if (password.length < minPasswordLength) {
    return l.atLeastCharacters('$minPasswordLength');
  }
  return null;
}

String? validateName(String? value, [AppLocalizations? strings]) =>
    (value?.trim() ?? '').isEmpty ? (strings ?? _english()).enterName : null;

/// A short message for a FirebaseAuthException code.
String authErrorMessage(String code, [AppLocalizations? strings]) {
  final l = strings ?? _english();
  return switch (code) {
    'invalid-email' => l.authInvalidEmail,
    'user-disabled' => l.authUserDisabled,
    // Firebase no longer says whether the e-mail or the password was wrong.
    'invalid-credential' ||
    'user-not-found' ||
    'wrong-password' => l.authWrongCredentials,
    'email-already-in-use' => l.authEmailInUse,
    'weak-password' => l.authWeakPassword,
    'too-many-requests' => l.authTooManyRequests,
    'network-request-failed' => l.authNoInternet,
    'operation-not-allowed' => l.authEmailSignInOff,
    _ => l.authUnknownError,
  };
}
