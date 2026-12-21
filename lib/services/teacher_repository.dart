import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/teacher.dart';

/// The only place that reads teachers. Screens call
/// `TeacherRepository.instance.fetchTeachers()` and never touch Firebase.
abstract class TeacherRepository {
  /// Tests replace this with [InMemoryTeacherRepository].
  static TeacherRepository instance = FirestoreTeacherRepository();

  Future<List<Teacher>> fetchTeachers();
}

class FirestoreTeacherRepository implements TeacherRepository {
  /// Only teachers approved by the admin (story 5.3) are shown to students.
  @override
  Future<List<Teacher>> fetchTeachers() async {
    final snapshot =
    await FirebaseFirestore.instance.collection('teachers').get();
    return [
      for (final doc in snapshot.docs)
        if (Teacher.fromMap(doc.id, doc.data()).isApproved)
          Teacher.fromMap(doc.id, doc.data()),
    ];
  }
}

/// Fake repository for tests and for building screens before Firebase works.
class InMemoryTeacherRepository implements TeacherRepository {
  InMemoryTeacherRepository(this.teachers);

  final List<Teacher> teachers;

  @override
  Future<List<Teacher>> fetchTeachers() async => teachers;
}