/// Checks and messages for the sign-in and sign-up forms. Kept apart from
/// Firebase so they can be unit tested.

/// Firebase's own minimum password length.
const minPasswordLength = 6;

final _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

String? validateEmail(String? value) {
  final email = value?.trim() ?? '';
  if (email.isEmpty) return 'Enter your e-mail';
  if (!_emailPattern.hasMatch(email)) return 'Enter a valid e-mail';
  return null;
}

String? validatePassword(String? value) {
  final password = value ?? '';
  if (password.isEmpty) return 'Enter a password';
  if (password.length < minPasswordLength) {
    return 'At least $minPasswordLength characters';
  }
  return null;
}

String? validateName(String? value) =>
    (value?.trim() ?? '').isEmpty ? 'Enter your name' : null;

/// A short message for a FirebaseAuthException code.
String authErrorMessage(String code) => switch (code) {
  'invalid-email' => 'That e-mail address is not valid.',
  'user-disabled' => 'This account has been disabled.',
  // Firebase no longer says whether the e-mail or the password was wrong.
  'invalid-credential' ||
  'user-not-found' ||
  'wrong-password' => 'E-mail or password is incorrect.',
  'email-already-in-use' =>
    'An account with this e-mail already exists. Sign in instead.',
  'weak-password' => 'Choose a stronger password.',
  'too-many-requests' => 'Too many attempts. Try again in a few minutes.',
  'network-request-failed' => 'No internet connection.',
  'operation-not-allowed' =>
    'E-mail sign-in is not turned on for this app yet.',
  _ => 'Something went wrong. Please try again.',
};
