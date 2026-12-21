import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../services/auth_service.dart';
import 'auth_forms.dart';

/// Signed-in state for the screens.
///
/// When Firebase could not start (for example no firebase_options.dart on
/// this machine yet), [service] is null and the app runs without sign-in.
class AuthViewModel extends ChangeNotifier {
  AuthViewModel(this.service) {
    if (service == null) return;
    _user = service!.currentUser;
    _subscription = service!.userChanges().listen((user) {
      _user = user;
      notifyListeners();
    });
  }

  final AuthService? service;
  StreamSubscription<User?>? _subscription;

  User? _user;
  bool _isBusy = false;
  String? _error;
  String? _notice;

  /// False when Firebase is not set up: the app then skips sign-in.
  bool get isAvailable => service != null;
  bool get isSignedIn => _user != null;
  bool get isBusy => _isBusy;

  /// What went wrong with the last attempt, shown under the form.
  String? get error => _error;

  /// A neutral message, e.g. that a reset link was sent.
  String? get notice => _notice;

  String get displayName {
    final name = _user?.displayName;
    if (name != null && name.isNotEmpty) return name;
    return _user?.email?.split('@').first ?? 'Investor';
  }

  /// The user's name if they gave one (Google or sign-up), else null.
  String? get name {
    final value = _user?.displayName?.trim();
    return (value == null || value.isEmpty) ? null : value;
  }

  String? get email => _user?.email;
  String? get photoUrl => _user?.photoURL;

  void clearMessages() {
    if (_error == null && _notice == null) return;
    _error = null;
    _notice = null;
    notifyListeners();
  }

  Future<void> signInWithGoogle() =>
      _run(() => service!.signInWithGoogle(), what: 'Google sign-in');

  Future<void> signInWithEmail(String email, String password) =>
      _run(() => service!.signInWithEmail(email, password), what: 'Sign-in');

  Future<void> createAccount({
    required String name,
    required String email,
    required String password,
  }) => _run(
    () => service!.createAccount(name: name, email: email, password: password),
    what: 'Sign-up',
  );

  Future<void> sendPasswordReset(String email) async {
    final problem = validateEmail(email);
    if (problem != null) {
      _error = 'Enter your e-mail above, then tap "Forgot password?".';
      _notice = null;
      notifyListeners();
      return;
    }
    await _run(() => service!.sendPasswordReset(email), what: 'Reset');
    if (_error == null) {
      _notice = 'We sent a link to reset your password to ${email.trim()}.';
      notifyListeners();
    }
  }

  /// Saves a new name on the account (shown wherever the account is).
  Future<void> updateName(String name) async {
    if (!isSignedIn || name.trim().isEmpty) return;
    try {
      await service?.updateName(name);
    } catch (e) {
      debugPrint('Could not update the account name: $e');
    }
  }

  Future<void> signOut() async {
    await service?.signOut();
  }

  /// Runs one sign-in action with the busy flag and error message.
  Future<void> _run(Future<void> Function() action, {required String what}) async {
    if (service == null || _isBusy) return;
    _isBusy = true;
    _error = null;
    _notice = null;
    notifyListeners();
    try {
      await action();
    } on FirebaseAuthException catch (e) {
      debugPrint('$what failed: ${e.code}');
      _error = authErrorMessage(e.code);
    } catch (e) {
      debugPrint('$what failed: $e');
      _error = '$what failed. Please try again.';
    }
    _isBusy = false;
    notifyListeners();
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
