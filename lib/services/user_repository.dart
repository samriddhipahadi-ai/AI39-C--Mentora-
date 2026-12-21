import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/user_profile.dart';
import '../utils/teacher_publisher.dart';
import '../utils/user_profile_mapper.dart';

/// Saves and loads the signed-in user's profile (Firestore collection `users`,
/// one document per person, named after their Firebase user id).
abstract class UserRepository {
  /// main.dart switches this to Firestore. Tests keep the do-nothing version,
  /// so they never need Firebase.
  static UserRepository instance = NoopUserRepository();

  Future<void> save(UserProfile profile);

  /// The signed-in person's profile, or null if none is saved yet.
  Future<UserProfile?> load();

  Future<void> signOut();
}

class NoopUserRepository implements UserRepository {
  @override
  Future<void> save(UserProfile profile) async {}

  @override
  Future<UserProfile?> load() async => null;

  @override
  Future<void> signOut() async {}
}

class FirestoreUserRepository implements UserRepository {
  DocumentReference<Map<String, dynamic>>? _doc() {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return null;
    return FirebaseFirestore.instance.collection('users').doc(user.uid);
  }

  @override
  Future<void> save(UserProfile profile) async {
    final doc = _doc();
    if (doc == null) return;
    // merge: true keeps an older photo when the new one is too big to save.
    await doc.set(UserProfileMapper.toMap(profile), SetOptions(merge: true));

    // A teacher is also published in `teachers`, so students can find them.
    if (profile.isTeacher) {
      final teacherDoc =
      FirebaseFirestore.instance.collection('teachers').doc(doc.id);
      final data = TeacherPublisher.toMap(profile);

      // A brand new teacher waits for the admin (story 5.3).
      // An existing teacher keeps the status the admin gave.
      final existing = await teacherDoc.get();
      if (!existing.exists) {
        data['status'] = 'pending';
      }

      await teacherDoc.set(data, SetOptions(merge: true));
    }
  }

  @override
  Future<UserProfile?> load() async {
    final doc = _doc();
    if (doc == null) return null;
    final snapshot = await doc.get();
    final data = snapshot.data();
    if (data == null) return null;
    return UserProfileMapper.fromMap(data);
  }

  @override
  Future<void> signOut() => FirebaseAuth.instance.signOut();
}