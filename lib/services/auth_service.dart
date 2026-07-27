import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../constants/auth_constants.dart';

/// Thrown when the user dismisses the Google account picker — distinct
/// from a real failure so the UI can quietly do nothing instead of
/// showing an alarming error for a deliberate cancel.
class SignInCancelledException implements Exception {}

/// Wraps Google Sign-In and Firebase Auth — the only class in the app
/// that imports either package directly.
///
/// `google_sign_in` 7.x replaced the old `GoogleSignIn().signIn()` call
/// entirely: there is now a single `GoogleSignIn.instance` that must be
/// `initialize()`d once, then `authenticate()` (identity) is separate
/// from `authorizationClient.authorizeScopes()` (the OAuth access token).
/// A lot of tutorials — even Firebase's own guide — still show the
/// removed pre-7.0 API; this implementation was verified directly
/// against the installed 7.2.0 package source.
class AuthService {
  final GoogleSignIn _googleSignIn = GoogleSignIn.instance;
  bool _initialized = false;

  Future<void> _ensureInitialized() async {
    if (_initialized) return;
    await _googleSignIn.initialize(
      clientId: AuthConstants.iosClientId,
      serverClientId: AuthConstants.serverClientId,
    );
    _initialized = true;
  }

  /// Opens the Google account picker and signs the result into Firebase.
  /// Throws [SignInCancelledException] if the user backs out.
  Future<UserCredential> signInWithGoogle() async {
    await _ensureInitialized();

    final GoogleSignInAccount account;
    try {
      account = await _googleSignIn.authenticate();
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) {
        throw SignInCancelledException();
      }
      rethrow;
    }

    final authorization = await account.authorizationClient.authorizeScopes(
      ['email', 'profile'],
    );

    final credential = GoogleAuthProvider.credential(
      idToken: account.authentication.idToken,
      accessToken: authorization.accessToken,
    );

    return FirebaseAuth.instance.signInWithCredential(credential);
  }

  Future<void> signOut() async {
    await FirebaseAuth.instance.signOut();
    await _googleSignIn.signOut();
  }
}
