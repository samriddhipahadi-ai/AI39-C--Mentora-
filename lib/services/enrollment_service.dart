import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/enrollment.dart';

class EnrollmentException implements Exception {
  EnrollmentException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// The only place that reads and writes enrolment requests.
class EnrollmentService {
  EnrollmentService({FirebaseFirestore? firestore}) : _firestore = firestore;

  final FirebaseFirestore? _firestore;

  CollectionReference<Map<String, dynamic>> get _ref =>
      (_firestore ?? FirebaseFirestore.instance).collection('enrollments');

  /// A student asks to join a class (story 6.1).
  Future<void> request({
    required String classId,
    required String classTitle,
    required String teacherId,
    required String teacherName,
    required String studentId,
    required String studentName,
    required String studentEmail,
  }) async {
    if (teacherId.isEmpty) {
      throw EnrollmentException('This class has no teacher yet.');
    }

    final doc = _ref.doc(Enrollment.idFor(classId, studentId));
    final existing = await doc.get();
    final status = existing.data()?['status'];
    if (status == Enrollment.pending) {
      throw EnrollmentException('You already requested this class.');
    }
    if (status == Enrollment.approved) {
      throw EnrollmentException('You are already enrolled in this class.');
    }

    await doc.set({
      'classId': classId,
      'classTitle': classTitle,
      'teacherId': teacherId,
      'teacherName': teacherName,
      'studentId': studentId,
      'studentName': studentName,
      'studentEmail': studentEmail,
      'status': Enrollment.pending,
      'reason': '',
      'requestedAt': FieldValue.serverTimestamp(),
    });
  }

  /// A student takes back a request that is still waiting.
  Future<void> cancel(String id) async {
    final doc = _ref.doc(id);
    final existing = await doc.get();
    if (existing.data()?['status'] != Enrollment.pending) {
      throw EnrollmentException('Only a waiting request can be cancelled.');
    }
    await doc.delete();
  }

  /// Teacher or admin decides (stories 6.2 and 6.4).
  ///
  /// Allowed changes: pending to approved or rejected, and approved to
  /// removed. Asking for the status it already has does nothing.
  Future<void> setStatus(String id, String status, {String? reason}) async {
    final doc = _ref.doc(id);
    final snapshot = await doc.get();
    final current = snapshot.data()?['status'];

    if (current == null) {
      throw EnrollmentException('This request no longer exists.');
    }
    if (current == status) return;

    final allowed = (current == Enrollment.pending &&
        (status == Enrollment.approved ||
            status == Enrollment.rejected)) ||
        (current == Enrollment.approved && status == Enrollment.removed);
    if (!allowed) {
      throw EnrollmentException('This request was already handled.');
    }

    await doc.update({
      'status': status,
      'reason': reason ?? '',
      'decidedAt': FieldValue.serverTimestamp(),
    });
  }

  Stream<List<Enrollment>> watchForStudent(String studentId) =>
      _watch(_ref.where('studentId', isEqualTo: studentId));

  Stream<List<Enrollment>> watchForTeacher(String teacherId) =>
      _watch(_ref.where('teacherId', isEqualTo: teacherId));

  Stream<List<Enrollment>> watchAll() => _watch(_ref);

  Stream<List<Enrollment>> _watch(Query<Map<String, dynamic>> query) {
    return query.snapshots().map((snapshot) {
      final list = [
        for (final doc in snapshot.docs) Enrollment.fromMap(doc.id, doc.data()),
      ];
      // Newest first. Sorted here so no Firestore index is needed.
      list.sort((a, b) => (b.requestedAt ?? DateTime.now())
          .compareTo(a.requestedAt ?? DateTime.now()));
      return list;
    });
  }
}