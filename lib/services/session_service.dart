import 'package:firebase_auth/firebase_auth.dart';

import '../models/user_profile.dart';
import 'account_access.dart';
import 'user_repository.dart';

/// Restores the profile of the person who was previously signed in.
class SessionService {
  static Future<UserProfile?> restore() async {
    final user = await FirebaseAuth.instance.authStateChanges().first;

    if (user == null) return null;

    if (await AccountAccess.isSuspended()) {
      await FirebaseAuth.instance.signOut();
      return null;
    }

    return UserRepository.instance.load();
  }
}