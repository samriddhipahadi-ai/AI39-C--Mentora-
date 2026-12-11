import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/class_summary.dart';

/// Reads the classes of ONE teacher. Screens call
/// `TeacherClassLookup.instance.fetchFor(uid)` and never touch Firebase.
abstract class TeacherClassLookup {
  /// Tests replace this with [InMemoryTeacherClassLookup].
  static TeacherClassLookup instance = FirestoreTeacherClassLookup();

  /// Newest class first.
  Future<List<ClassSummary>> fetchFor(String teacherId);
}

class FirestoreTeacherClassLookup implements TeacherClassLookup {
  @override
  Future<List<ClassSummary>> fetchFor(String teacherId) async {
    final snapshot = await FirebaseFirestore.instance
        .collection('classes')
        .where('teacherId', isEqualTo: teacherId)
        .get();

    final list = [
      for (final doc in snapshot.docs) ClassSummary.fromMap(doc.id, doc.data()),
    ];

    // Sorted here, so Firestore does not need an extra index.
    final oldest = DateTime.fromMillisecondsSinceEpoch(0);
    list.sort((a, b) =>
        (b.createdAt ?? oldest).compareTo(a.createdAt ?? oldest));
    return list;
  }
}

/// Fake version for tests.
class InMemoryTeacherClassLookup implements TeacherClassLookup {
  InMemoryTeacherClassLookup(this.classes);

  final List<ClassSummary> classes;

  @override
  Future<List<ClassSummary>> fetchFor(String teacherId) async =>
      classes.where((c) => c.teacherId == teacherId).toList();
}