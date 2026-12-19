import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/teacher_model.dart';

class TeacherService {
  final CollectionReference<Map<String, dynamic>> _ref =
  FirebaseFirestore.instance.collection("teachers");

  // Live list of all teachers
  Stream<List<TeacherModel>> getTeachers() {
    return _ref.snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        return TeacherModel.fromMap({...doc.data(), "id": doc.id});
      }).toList();
    });
  }

  Future<void> updateStatus(String id, String status, {String? reason}) async {
    await _ref.doc(id).update({
      "status": status,
      "rejectionReason": ?reason,
    });
  }
}