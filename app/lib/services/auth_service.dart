import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

/// Google sign-in through Firebase Auth (OAuth 2.0).
///
/// Google returns an ID token to the app, and Firebase exchanges it for a
/// signed-in Firebase user. Firebase keeps the user signed in between runs.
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

  /// Emits the user when they sign in and null when they sign out.
  Stream<User?> authStateChanges() => _auth.authStateChanges();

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
    await _initGoogle();
    await _google.signOut();
    await _auth.signOut();
  }
}
