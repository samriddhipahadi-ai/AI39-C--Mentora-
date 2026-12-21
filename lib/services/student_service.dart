import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/student_model.dart';

/// Reads the real students from the `users` collection (role = student).
/// "Delete" only marks the account as removed, because the sign-in account
/// itself lives in Firebase Authentication.
class StudentService {
  final CollectionReference<Map<String, dynamic>> _ref =
  FirebaseFirestore.instance.collection('users');

  Stream<List<StudentModel>> getStudents() {
    return _ref.where('role', isEqualTo: 'student').snapshots().map((snapshot) {
      return snapshot.docs
          .where((doc) => doc.data()['status'] != 'removed')
          .map((doc) => StudentModel.fromMap({...doc.data(), 'id': doc.id}))
          .toList();
    });
  }

  Future<void> addStudent(String name, String email, String phone) async {
    await _ref.add({
      'role': 'student',
      'name': name,
      'email': email,
      'phone': phone,
      'status': 'active',
    });
  }

  Future<void> updateStatus(String id, String status) async {
    await _ref.doc(id).update({'status': status});
  }

  Future<void> deleteStudent(String id) async {
    await updateStatus(id, 'removed');
  }
}