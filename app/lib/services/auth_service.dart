import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

/// Sign-in through Firebase Auth, two ways:
/// - Google (OAuth 2.0): Google returns an ID token to the app, and
///   Firebase exchanges it for a signed-in Firebase user.
/// - E-mail and password: an account kept by Firebase.
/// Firebase keeps the user signed in between runs.
class AuthService {
  AuthService({this.iosClientId, this.serverClientId});

  /// The iOS OAuth client ID from firebase_options.dart (null on Android,
  /// where google-services.json provides the IDs).
  final String? iosClientId;

  /// The Firebase project's web client ID. On Android, Google only returns
  /// the ID token Firebase needs when this is given.
  final String? serverClientId;

  final _auth = FirebaseAuth.instance;
  final _google = GoogleSignIn.instance;
  bool _googleReady = false;

  User? get currentUser => _auth.currentUser;

  /// Emits the user when they sign in, sign out (null) or change their
  /// profile, e.g. when a new account gets its name.
  Stream<User?> userChanges() => _auth.userChanges();

  /// Signs in to an existing e-mail account. Throws FirebaseAuthException.
  Future<User?> signInWithEmail(String email, String password) async {
    final result = await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    return result.user;
  }

  /// Creates an e-mail account and signs in to it.
  Future<User?> createAccount({
    required String name,
    required String email,
    required String password,
  }) async {
    final result = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    await result.user?.updateDisplayName(name.trim());
    return result.user;
  }

  /// Changes the account's name.
  Future<void> updateName(String name) async =>
      _auth.currentUser?.updateDisplayName(name.trim());

  /// Sends a link to reset a forgotten password.
  Future<void> sendPasswordReset(String email) =>
      _auth.sendPasswordResetEmail(email: email.trim());

  Future<void> _initGoogle() async {
    if (_googleReady) return;
    final isIos = defaultTargetPlatform == TargetPlatform.iOS;
    await _google.initialize(
      clientId: isIos ? iosClientId : null,
      serverClientId: isIos ? null : serverClientId,
    );
    _googleReady = true;
  }

  /// Opens Google's account picker and signs in to Firebase.
  /// Returns null when the user closes the picker.
  Future<User?> signInWithGoogle() async {
    await _initGoogle();
    final GoogleSignInAccount account;
    try {
      account = await _google.authenticate();
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) return null;
      rethrow;
    }

    final idToken = account.authentication.idToken;
    if (idToken == null) {
      throw StateError('Google did not return an ID token.');
    }
    final credential = GoogleAuthProvider.credential(idToken: idToken);
    final result = await _auth.signInWithCredential(credential);
    return result.user;
  }

  Future<void> signOut() async {
    // Only Google accounts are also signed in to Google on the device.
    final usedGoogle =
        _auth.currentUser?.providerData.any(
          (info) => info.providerId == GoogleAuthProvider.PROVIDER_ID,
        ) ??
        false;
    if (usedGoogle) {
      await _initGoogle();
      await _google.signOut();
    }
    await _auth.signOut();
  }
}
