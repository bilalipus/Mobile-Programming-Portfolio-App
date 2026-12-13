import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../services/auth_service.dart';

/// Signed-in state for the screens.
///
/// When Firebase could not start (for example no firebase_options.dart on
/// this machine yet), [service] is null and the app runs without sign-in.
class AuthViewModel extends ChangeNotifier {
  AuthViewModel(this.service) {
    if (service == null) return;
    _user = service!.currentUser;
    _subscription = service!.authStateChanges().listen((user) {
      _user = user;
      notifyListeners();
    });
  }

  final AuthService? service;
  StreamSubscription<User?>? _subscription;

  User? _user;
  bool _isBusy = false;
  String? _error;

  /// False when Firebase is not set up: the app then skips sign-in.
  bool get isAvailable => service != null;
  bool get isSignedIn => _user != null;
  bool get isBusy => _isBusy;
  String? get error => _error;

  String get displayName => _user?.displayName ?? 'Investor';
  String? get email => _user?.email;
  String? get photoUrl => _user?.photoURL;

  Future<void> signInWithGoogle() async {
    if (service == null || _isBusy) return;
    _isBusy = true;
    _error = null;
    notifyListeners();
    try {
      await service!.signInWithGoogle();
    } catch (e) {
      debugPrint('Google sign-in failed: $e');
      _error = 'Sign-in failed. Please try again.';
    }
    _isBusy = false;
    notifyListeners();
  }

  Future<void> signOut() async {
    await service?.signOut();
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
