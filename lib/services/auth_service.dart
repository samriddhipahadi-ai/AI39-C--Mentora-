import 'package:firebase_auth/firebase_auth.dart';

/// Talks to Firebase Authentication. Every method returns true when it worked.
/// When it fails, [lastError] holds a short message you can show to the person.
class AuthService {
  String? lastError;

  Future<bool> createAccount({
    required String email,
    required String password,
    required String role,
  }) {
    return _run(() => FirebaseAuth.instance
        .createUserWithEmailAndPassword(email: email, password: password));
  }

  Future<bool> signIn({
    required String email,
    required String password,
  }) {
    return _run(() => FirebaseAuth.instance
        .signInWithEmailAndPassword(email: email, password: password));
  }

  Future<bool> requestPasswordReset(String contact) {
    return _run(() =>
        FirebaseAuth.instance.sendPasswordResetEmail(email: contact.trim()));
  }

  Future<bool> _run(Future<void> Function() action) async {
    lastError = null;
    try {
      await action();
      return true;
    } on FirebaseAuthException catch (e) {
      lastError = _message(e.code);
      return false;
    } catch (_) {
      lastError = 'Something went wrong. Check your internet and try again.';
      return false;
    }
  }

  String _message(String code) {
    switch (code) {
      case 'email-already-in-use':
        return 'An account with this email already exists.';
      case 'invalid-email':
        return 'Enter a valid email address.';
      case 'weak-password':
        return 'Password is too weak. Use at least 6 characters.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Email or password is wrong.';
      case 'too-many-requests':
        return 'Too many attempts. Try again in a few minutes.';
      case 'network-request-failed':
        return 'No internet connection.';
      default:
        return 'Could not complete the request ($code).';
    }
  }
}