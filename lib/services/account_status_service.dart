import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// Story 5.2: blocked or removed accounts cannot use the app.
class AccountStatusService {
  /// True when the signed-in user's account was blocked or removed by the admin.
  static Future<bool> isBlocked() async {
    try {
      final uid = FirebaseAuth.instance.currentUser?.uid;
      if (uid == null) return false;

      final doc =
      await FirebaseFirestore.instance.collection('users').doc(uid).get();
      final status = doc.data()?['status']?.toString().toLowerCase();
      return status == 'blocked' || status == 'removed';
    } catch (_) {
      // If the check fails, do not lock people out of the app.
      return false;
    }
  }
}