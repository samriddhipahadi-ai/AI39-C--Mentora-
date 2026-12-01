import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/account_role.dart';
import '../models/user_profile.dart';
import 'user_repository.dart';

/// Keeps the signed-in user's profile while the app is running.
/// Every screen reads it from here. Saving also goes to Firestore through
/// [UserRepository].
class ProfileStore extends ChangeNotifier {
  ProfileStore._();

  static final ProfileStore instance = ProfileStore._();

  UserProfile? _current;

  /// The signed-in user, or null when nobody is signed in.
  UserProfile? get current => _current;

  void signIn(UserProfile profile) {
    _current = profile;
    notifyListeners();
  }

  /// Saves an edited profile (name, phone, photo, ...) here and in Firestore.
  void update(UserProfile profile) {
    _current = profile;
    notifyListeners();
    unawaited(UserRepository.instance.save(profile).catchError(
          (Object e) => debugPrint('Could not save profile: $e'),
    ));
  }

  void signOut() {
    _current = null;
    notifyListeners();
    unawaited(UserRepository.instance.signOut().catchError(
          (Object e) => debugPrint('Could not sign out: $e'),
    ));
  }

  /// Fallback profile when an account has no saved profile yet.
  UserProfile demoProfile(AccountRole role, String email) {
    final handle = email.contains('@') ? email.split('@').first : '';
    final fallback = role == AccountRole.teacher ? 'Teacher' : 'Student';
    return UserProfile(
      role: role,
      name: handle.isEmpty ? fallback : handle,
      email: email,
    );
  }
}