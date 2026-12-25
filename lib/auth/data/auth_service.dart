import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

class AuthService {
  FirebaseAuth get _auth => FirebaseAuth.instance;

  static const Set<String> _cancelledCodes = {
    'popup-closed-by-user',
    'cancelled-popup-request',
    'web-context-canceled',
    'canceled',
    'cancelled',
    'ERROR_ABORTED_BY_USER',
  };

  static bool isCancellation(Object error) {
    if (error is FirebaseAuthException) {
      return _cancelledCodes.contains(error.code);
    }
    return false;
  }

  /// Returns a friendly error message for any auth failure.
  static String mapError(Object error) {
    if (error is FirebaseAuthException) {
      switch (error.code) {
        case 'invalid-email':
          return 'Please enter a valid email address.';
        case 'user-disabled':
          return 'This account has been disabled.';
        case 'user-not-found':
        case 'wrong-password':
        case 'invalid-credential':
        case 'INVALID_LOGIN_CREDENTIALS':
          return 'Incorrect email or password.';
        case 'email-already-in-use':
          return 'An account already exists with this email.';
        case 'weak-password':
          return 'Password must be at least 6 characters.';
        case 'operation-not-allowed':
          return 'This sign-in method is not enabled in Firebase Console.';
        case 'network-request-failed':
          return 'Network error. Check your internet connection and try again.';
        case 'too-many-requests':
          return 'Too many attempts. Please wait a moment and try again.';
        case 'unauthorized-domain':
          return 'This domain is not authorized for sign-in in Firebase Console.';
        case 'account-exists-with-different-credential':
          return 'An account already exists with this email using another sign-in method.';
        case 'popup-blocked':
          return 'Popup blocked by your browser. Please allow popups and try again.';
        case 'web-context-already-presented':
          return 'A sign-in window is already open.';
        case 'missing-email':
          return 'Please enter your email address.';
        default:
          return error.message ?? 'Authentication failed (${error.code}).';
      }
    }

    debugPrint('Unexpected auth error: $error');
    return 'Unable to complete authentication. Please try again.';
  }

  // ================= EMAIL SIGNUP =================
  Future<void> signup(String email, String password, String username) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );

    final user = credential.user;
    if (user != null) {
      try {
        await user.updateDisplayName(username);
        await user.reload();
      } catch (e) {
        debugPrint('Failed to update display name after signup: $e');
      }
    }
  }

  // ================= EMAIL LOGIN =================
  Future<void> login(String email, String password) async {
    await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
  }

  // ================= GOOGLE SIGN IN =================
  /// Returns `true` if sign-in succeeded or a web redirect was initiated,
  /// and `false` if the user cancelled the prompt.
  Future<bool> signInWithGoogle() async {
    final GoogleAuthProvider googleProvider = GoogleAuthProvider()
      ..setCustomParameters({'prompt': 'select_account'});

    try {
      if (kIsWeb) {
        try {
          await _auth.signInWithPopup(googleProvider);
        } on FirebaseAuthException catch (e) {
          if (e.code == 'popup-blocked' ||
              e.code == 'operation-not-supported-in-this-environment') {
            await _auth.signInWithRedirect(googleProvider);
          } else {
            rethrow;
          }
        }
      } else {
        await _auth.signInWithProvider(googleProvider);
      }
      return true;
    } catch (e) {
      if (isCancellation(e)) {
        return false;
      }
      rethrow;
    }
  }

  /// Surfaces any error from a previous web `signInWithRedirect` call.
  Future<String?> getRedirectError() async {
    if (!kIsWeb) return null;
    try {
      await _auth.getRedirectResult();
      return null;
    } catch (e) {
      if (isCancellation(e)) return null;
      return mapError(e);
    }
  }

  // ================= FORGOT PASSWORD =================
  Future<void> sendPasswordReset(String email) async {
    await _auth.sendPasswordResetEmail(email: email);
  }

  // ================= LOGOUT =================
  Future<void> logout() async {
    await _auth.signOut();
  }
}