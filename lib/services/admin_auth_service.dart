import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AdminAuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  bool get isLoggedIn => _auth.currentUser != null;

  // Logs in, then checks that this user is in the "admins" collection
  Future<void> login(String email, String password) async {
    final cred = await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );

    final uid = cred.user!.uid;
    final doc = await _db.collection("admins").doc(uid).get();

    if (!doc.exists) {
      await _auth.signOut();
      throw Exception("This account is not an admin");
    }
  }

  Future<void> logout() async {
    await _auth.signOut();
  }

  Future<int> _count(Query<Map<String, dynamic>> query) async {
    final snapshot = await query.count().get();
    return snapshot.count ?? 0;
  }

  // Numbers for the dashboard cards
  Future<Map<String, int>> getCounts() async {
    final students = _db.collection("students");
    final teachers = _db.collection("teachers");
    final classes = _db.collection("classes");

    final results = await Future.wait([
      _count(students),
      _count(teachers.where("status", isEqualTo: "pending")),
      _count(classes.where("status", isEqualTo: "pending")),
      _count(teachers.where("status", isEqualTo: "approved")),
    ]);

    return {
      "students": results[0],
      "pendingTeachers": results[1],
      "pendingClasses": results[2],
      "approvedTeachers": results[3],
    };
  }
}