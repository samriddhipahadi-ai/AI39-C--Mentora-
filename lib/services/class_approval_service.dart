import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/class_model.dart';

/// Used by the admin Class Approval screen (story 5.4) and by the teacher
/// when a draft class is submitted for approval.
class ClassApprovalService {
  final CollectionReference<Map<String, dynamic>> _ref =
  FirebaseFirestore.instance.collection('classes');

  /// Only submitted classes (pending, approved, rejected) show for the admin.
  Stream<List<ClassModel>> getClasses() {
    return _ref.snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        return ClassModel.fromMap({...doc.data(), 'id': doc.id});
      }).toList();
    });
  }

  /// Teacher: send a draft (or rejected) class to the admin.
  Future<void> submitForApproval(String id, String teacherName) async {
    await _ref.doc(id).update({
      'status': 'pending',
      'teacherName': teacherName,
      'rejectionReason': FieldValue.delete(),
    });
  }

  /// Admin: approve or reject.
  Future<void> updateStatus(String id, String status, {String? reason}) async {
    await _ref.doc(id).update({
      'status': status,
      'rejectionReason': ?reason,
    });
  }
}