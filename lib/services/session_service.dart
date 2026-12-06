import 'package:firebase_auth/firebase_auth.dart';

import '../models/user_profile.dart';
import 'user_repository.dart';

/// Restores the profile of the person who was previously signed in.
class SessionService {
  static Future<UserProfile?> restore() async {
    final user = await FirebaseAuth.instance.authStateChanges().first;

    if (user == null) return null;

    return UserRepository.instance.load();
  }
}
