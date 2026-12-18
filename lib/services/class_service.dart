import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/class_model.dart';

class ClassService {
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
      if (reason != null) "rejectionReason": reason,
    });
  }

  // For testing only. Press the button ONE time.
  Future<void> addDummyClasses() async {
    final batch = FirebaseFirestore.instance.batch();
    final samples = [
      {
        "title": "Grade 10 Maths Crash Course",
        "teacherName": "Ramesh Sharma",
        "subject": "Mathematics",
        "price": "Rs. 1500",
        "status": "pending",
      },
      {
        "title": "Physics for +2",
        "teacherName": "Sita Karki",
        "subject": "Physics",
        "price": "Rs. 2000",
        "status": "pending",
      },
      {
        "title": "Spoken English",
        "teacherName": "Anil Thapa",
        "subject": "English",
        "price": "Rs. 1200",
        "status": "approved",
      },
    ];
    for (final item in samples) {
      batch.set(_ref.doc(), item);
    }
    await batch.commit();
  }
}