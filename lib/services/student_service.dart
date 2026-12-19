import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/student_model.dart';

class StudentService {
  final CollectionReference<Map<String, dynamic>> _ref =
  FirebaseFirestore.instance.collection("students");

  Stream<List<StudentModel>> getStudents() {
    return _ref.snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        return StudentModel.fromMap({...doc.data(), "id": doc.id});
      }).toList();
    });
  }

  Future<void> addStudent(String name, String email, String phone) async {
    await _ref.add({
      "name": name,
      "email": email,
      "phone": phone,
      "status": "active",
    });
  }

  Future<void> updateStatus(String id, String status) async {
    await _ref.doc(id).update({"status": status});
  }

  Future<void> deleteStudent(String id) async {
    await _ref.doc(id).delete();
  }

  // For testing only. Press the button ONE time.
  Future<void> addDummyStudents() async {
    final batch = FirebaseFirestore.instance.batch();
    final samples = [
      {
        "name": "Aarav Gurung",
        "email": "aarav@gmail.com",
        "phone": "9800000001",
        "status": "active",
      },
      {
        "name": "Binita Shrestha",
        "email": "binita@gmail.com",
        "phone": "9800000002",
        "status": "active",
      },
      {
        "name": "Chirag Magar",
        "email": "chirag@gmail.com",
        "phone": "9800000003",
        "status": "blocked",
      },
    ];
    for (final item in samples) {
      batch.set(_ref.doc(), item);
    }
    await batch.commit();
  }
}
