import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/class_model.dart';

/// Used by the admin Class Approval screen (story 5.4).
class ClassApprovalService {
  final CollectionReference<Map<String, dynamic>> _ref =
  FirebaseFirestore.instance.collection("classes");

  Stream<List<ClassModel>> getClasses() {
    return _ref.snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        return ClassModel.fromMap({...doc.data(), "id": doc.id});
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