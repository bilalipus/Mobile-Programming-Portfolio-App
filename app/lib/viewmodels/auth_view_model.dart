import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../l10n/app_localizations.dart';
import '../services/auth_service.dart';
import 'auth_forms.dart';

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
  bool _isGuest = false;
  bool _isBusy = false;
  /// Messages are kept as "how to say it" in any language; the screen
  /// picks the language with [errorIn] / [noticeIn].
  String Function(AppLocalizations l)? _error;
  String Function(AppLocalizations l)? _notice;

  /// False when Firebase is not set up: the app then skips sign-in.
  bool get isAvailable => service != null;
  bool get isSignedIn => _user != null;

  /// Using the app without an account (data stays on this phone).
  bool get isGuest => _isGuest;
  bool get isBusy => _isBusy;

  /// What went wrong with the last attempt, shown under the form.
  String? errorIn(AppLocalizations l) => _error?.call(l);

  /// A neutral message, e.g. that a reset link was sent.
  String? noticeIn(AppLocalizations l) => _notice?.call(l);

  bool get hasError => _error != null;
  bool get hasNotice => _notice != null;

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
      _run(() => service!.signInWithGoogle(), what: _Action.google);

  Future<void> signInWithEmail(String email, String password) =>
      _run(() => service!.signInWithEmail(email, password), what: _Action.signIn);

  Future<void> createAccount({
    required String name,
    required String email,
    required String password,
  }) => _run(
    () => service!.createAccount(name: name, email: email, password: password),
    what: _Action.signUp,
  );

  Future<void> sendPasswordReset(String email) async {
    final problem = validateEmail(email);
    if (problem != null) {
      _error = (l) => l.authResetNeedsEmail;
      _notice = null;
      notifyListeners();
      return;
    }
    await _run(() => service!.sendPasswordReset(email), what: _Action.reset);
    if (_error == null) {
      _notice = (l) => l.authResetSent(email.trim());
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

  void continueAsGuest() {
    _isGuest = true;
    _error = null;
    _notice = null;
    notifyListeners();
  }

  Future<void> signOut() async {
    _isGuest = false;
    await service?.signOut();
    notifyListeners();
  }

  /// Runs one sign-in action with the busy flag and error message.
  Future<void> _run(Future<void> Function() action, {required _Action what}) async {
    if (service == null || _isBusy) return;
    _isBusy = true;
    _error = null;
    _notice = null;
    notifyListeners();
    try {
      await action();
    } on FirebaseAuthException catch (e) {
      debugPrint('${what.name} failed: ${e.code}');
      _error = (l) => authErrorMessage(e.code, l);
    } catch (e) {
      debugPrint('${what.name} failed: $e');
      _error = (l) => l.authActionFailed(what.label(l));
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

/// The sign-in actions, named in the user's language in error messages.
enum _Action {
  google,
  signIn,
  signUp,
  reset;

  String label(AppLocalizations l) => switch (this) {
    _Action.google => l.actionGoogleSignIn,
    _Action.signIn => l.actionSignIn,
    _Action.signUp => l.actionSignUp,
    _Action.reset => l.actionReset,
  };
}
